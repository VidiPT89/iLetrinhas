import Foundation
import LearningCore

/// An optional copy of the progress in the family's own iCloud, so it follows them to another device.
/// It is off until a parent turns it on, and nothing else ever leaves the device.
struct CloudProfile: Codable, Equatable {
    var id: UUID
    var nickname: String
    var avatar: String
    var createdAt: Date
    var records: [MasteryRecord]
    var stickers: [String]
}

protocol KeyValueCloud: AnyObject {
    func data(forKey key: String) -> Data?
    func set(_ value: Data?, forKey key: String)
    var allKeys: [String] { get }
    @discardableResult func synchronize() -> Bool
}

extension NSUbiquitousKeyValueStore: KeyValueCloud {
    func set(_ value: Data?, forKey key: String) {
        if let value { set(value as Any, forKey: key) } else { removeObject(forKey: key) }
    }

    var allKeys: [String] { Array(dictionaryRepresentation.keys) }
}

struct CloudSync {
    static let prefix = "profile."
    let cloud: any KeyValueCloud

    func pull() -> [CloudProfile] {
        cloud.synchronize()
        return cloud.allKeys.filter { $0.hasPrefix(Self.prefix) }.sorted().compactMap { key in
            guard let packed = cloud.data(forKey: key),
                  let data = try? (packed as NSData).decompressed(using: .zlib) as Data else { return nil }
            return try? JSONDecoder().decode(CloudProfile.self, from: data)
        }
    }

    func push(_ profiles: [CloudProfile]) {
        let keep = Set(profiles.map { Self.prefix + $0.id.uuidString })
        for key in cloud.allKeys where key.hasPrefix(Self.prefix) && !keep.contains(key) {
            cloud.set(nil, forKey: key)
        }
        for profile in profiles {
            guard let data = try? JSONEncoder().encode(profile),
                  let packed = try? (data as NSData).compressed(using: .zlib) as Data else { continue }
            cloud.set(packed, forKey: Self.prefix + profile.id.uuidString)
        }
        cloud.synchronize()
    }

    /// Joins two copies of the same child: for each item, the one practised most recently wins.
    static func merge(_ local: CloudProfile, _ remote: CloudProfile) -> CloudProfile {
        var records = Dictionary(local.records.map { ($0.item, $0) }, uniquingKeysWith: { first, _ in first })
        for record in remote.records {
            if let mine = records[record.item], (mine.lastSeen ?? .distantPast) >= (record.lastSeen ?? .distantPast) { continue }
            records[record.item] = record
        }
        var merged = local
        merged.records = records.values.sorted { $0.item.raw < $1.item.raw }
        merged.stickers = Array(Set(local.stickers).union(remote.stickers)).sorted()
        return merged
    }
}

extension ProgressStore {
    func snapshot(of profile: ChildProfile) -> CloudProfile {
        CloudProfile(id: profile.id, nickname: profile.nickname, avatar: profile.avatar, createdAt: profile.createdAt,
                     records: profile.mastery.map(\.record).sorted { $0.item.raw < $1.item.raw },
                     stickers: profile.stickers.map(\.stickerID).sorted())
    }

    /// Brings what is in the cloud into the local database.
    func absorb(_ remote: [CloudProfile]) {
        for incoming in remote {
            let existing = profiles()
            let local: ChildProfile
            if let known = existing.first(where: { $0.id == incoming.id }) {
                local = known
            } else if existing.count < Database.maxProfiles {
                local = ChildProfile(nickname: incoming.nickname, avatar: incoming.avatar, createdAt: incoming.createdAt)
                local.id = incoming.id
                context.insert(local)
            } else {
                continue
            }
            let merged = CloudSync.merge(snapshot(of: local), incoming)
            for record in merged.records { write(record, for: local) }
            let owned = Set(local.stickers.map(\.stickerID))
            for sticker in merged.stickers where !owned.contains(sticker) {
                context.insert(StickerAward(stickerID: sticker, date: clock.now, profile: local))
            }
        }
        save()
    }
}

extension AppModel {
    /// Merges with iCloud in both directions. Does nothing unless a parent turned the option on.
    func syncWithCloud(_ cloud: any KeyValueCloud = NSUbiquitousKeyValueStore.default) {
        guard settings.iCloudSync else { return }
        let sync = CloudSync(cloud: cloud)
        store.absorb(sync.pull())
        sync.push(store.profiles().map(store.snapshot(of:)))
        reloadProgress()
    }
}

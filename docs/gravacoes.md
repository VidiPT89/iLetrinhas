# Lista de gravações

Esta lista diz o que falta gravar para substituir a voz do sistema por uma voz humana em português de Portugal.
A aplicação já funciona sem estas gravações: quando um ficheiro não existe, a frase é dita pela voz pt-PT do sistema.

## Como gravar

- Voz adulta, calma e clara, com pronúncia de Portugal. Nunca usar pronúncia do Brasil.
- Um ficheiro por linha, em `.m4a` (AAC, mono, 44,1 kHz), com o nome exato da coluna **Chave**.
- Guardar em `Resources/Audio/pt-PT/`. Por exemplo: `Resources/Audio/pt-PT/letter.sound.p.m4a`.
- Cortar o silêncio no início e no fim. Deixar o volume igual em todos os ficheiros.
- Os sons das letras são os mais importantes, porque a voz do sistema não os diz bem isolados. Devem ser curtos e sem vogal de apoio: «p» e não «pê» nem «pâ».
- Algumas chaves acabam num código de quatro caracteres (por exemplo `syllable.pao-6c9e`). O código distingue textos que só diferem nos acentos. Copiar a chave tal como está.

## Letras, ditongos e sílabas

| Chave | Texto | Como se diz |
| --- | --- | --- |
| `letter.name.a` | a | nome da letra: «á» |
| `letter.sound.a` | a | som da letra, isolado e curto, como no início de «abelha» |
| `letter.name.b` | b | nome da letra: «bê» |
| `letter.sound.b` | b | som da letra, isolado e curto, como no início de «bola» |
| `letter.name.c` | c | nome da letra: «cê» |
| `letter.sound.c` | c | som da letra, isolado e curto, como no início de «casa» |
| `letter.name.d` | d | nome da letra: «dê» |
| `letter.sound.d` | d | som da letra, isolado e curto, como no início de «dado» |
| `letter.name.e` | e | nome da letra: «é» |
| `letter.sound.e` | e | som da letra, isolado e curto, como no início de «elefante» |
| `letter.name.f` | f | nome da letra: «efe» |
| `letter.sound.f` | f | som da letra, isolado e curto, como no início de «faca» |
| `letter.name.g` | g | nome da letra: «gê» |
| `letter.sound.g` | g | som da letra, isolado e curto, como no início de «gato» |
| `letter.name.h` | h | nome da letra: «agá» |
| `letter.sound.h` | h | som da letra, isolado e curto, como no início de «hipopótamo» |
| `letter.name.i` | i | nome da letra: «i» |
| `letter.sound.i` | i | som da letra, isolado e curto, como no início de «ilha» |
| `letter.name.j` | j | nome da letra: «jota» |
| `letter.sound.j` | j | som da letra, isolado e curto, como no início de «janela» |
| `letter.name.k` | k | nome da letra: «capa» |
| `letter.sound.k` | k | som da letra, isolado e curto, como no início de «kiwi» |
| `letter.name.l` | l | nome da letra: «ele» |
| `letter.sound.l` | l | som da letra, isolado e curto, como no início de «lua» |
| `letter.name.m` | m | nome da letra: «eme» |
| `letter.sound.m` | m | som da letra, isolado e curto, como no início de «mala» |
| `letter.name.n` | n | nome da letra: «ene» |
| `letter.sound.n` | n | som da letra, isolado e curto, como no início de «navio» |
| `letter.name.o` | o | nome da letra: «ó» |
| `letter.sound.o` | o | som da letra, isolado e curto, como no início de «ovo» |
| `letter.name.p` | p | nome da letra: «pê» |
| `letter.sound.p` | p | som da letra, isolado e curto, como no início de «pato» |
| `letter.name.q` | q | nome da letra: «quê» |
| `letter.sound.q` | q | som da letra, isolado e curto, como no início de «queijo» |
| `letter.name.r` | r | nome da letra: «erre» |
| `letter.sound.r` | r | som da letra, isolado e curto, como no início de «rato» |
| `letter.name.s` | s | nome da letra: «esse» |
| `letter.sound.s` | s | som da letra, isolado e curto, como no início de «sapo» |
| `letter.name.t` | t | nome da letra: «tê» |
| `letter.sound.t` | t | som da letra, isolado e curto, como no início de «tomate» |
| `letter.name.u` | u | nome da letra: «u» |
| `letter.sound.u` | u | som da letra, isolado e curto, como no início de «uva» |
| `letter.name.v` | v | nome da letra: «vê» |
| `letter.sound.v` | v | som da letra, isolado e curto, como no início de «vaca» |
| `letter.name.w` | w | nome da letra: «dâblio» |
| `letter.sound.w` | w | som da letra, isolado e curto |
| `letter.name.x` | x | nome da letra: «xis» |
| `letter.sound.x` | x | som da letra, isolado e curto, como no início de «xadrez» |
| `letter.name.y` | y | nome da letra: «ípsilon» |
| `letter.sound.y` | y | som da letra, isolado e curto |
| `letter.name.z` | z | nome da letra: «zê» |
| `letter.sound.z` | z | som da letra, isolado e curto, como no início de «zebra» |
| `diphthong.ai` | ai | ditongo, como em «papagaio» |
| `diphthong.ei` | ei | ditongo, como em «carneiro» |
| `diphthong.oi` | oi | ditongo, como em «boi» |
| `diphthong.ui` | ui | ditongo, como em «esquilo» |
| `diphthong.au` | au | ditongo, como em «dinossauro» |
| `diphthong.eu` | eu | ditongo, como em «pneu» |
| `diphthong.ou` | ou | ditongo, como em «ouriço» |
| `diphthong.ao-ce84` | ão | ditongo, como em «cão» |
| `diphthong.ae-c452` | ãe | ditongo, como em «mãe» |
| `diphthong.oe-d720` | õe | ditongo, como em «calções» |
| `syllable.pa` | pa | sílaba, dita de uma só vez |
| `syllable.pe` | pe | sílaba, dita de uma só vez |
| `syllable.pi` | pi | sílaba, dita de uma só vez |
| `syllable.po` | po | sílaba, dita de uma só vez |
| `syllable.pu` | pu | sílaba, dita de uma só vez |
| `syllable.ta` | ta | sílaba, dita de uma só vez |
| `syllable.te` | te | sílaba, dita de uma só vez |
| `syllable.ti` | ti | sílaba, dita de uma só vez |
| `syllable.to` | to | sílaba, dita de uma só vez |
| `syllable.tu` | tu | sílaba, dita de uma só vez |
| `syllable.la` | la | sílaba, dita de uma só vez |
| `syllable.le` | le | sílaba, dita de uma só vez |
| `syllable.li` | li | sílaba, dita de uma só vez |
| `syllable.lo` | lo | sílaba, dita de uma só vez |
| `syllable.lu` | lu | sílaba, dita de uma só vez |
| `syllable.da` | da | sílaba, dita de uma só vez |
| `syllable.de` | de | sílaba, dita de uma só vez |
| `syllable.di` | di | sílaba, dita de uma só vez |
| `syllable.do` | do | sílaba, dita de uma só vez |
| `syllable.du` | du | sílaba, dita de uma só vez |
| `syllable.ma` | ma | sílaba, dita de uma só vez |
| `syllable.me` | me | sílaba, dita de uma só vez |
| `syllable.mi` | mi | sílaba, dita de uma só vez |
| `syllable.mo` | mo | sílaba, dita de uma só vez |
| `syllable.mu` | mu | sílaba, dita de uma só vez |
| `syllable.va` | va | sílaba, dita de uma só vez |
| `syllable.ve` | ve | sílaba, dita de uma só vez |
| `syllable.vi` | vi | sílaba, dita de uma só vez |
| `syllable.vo` | vo | sílaba, dita de uma só vez |
| `syllable.vu` | vu | sílaba, dita de uma só vez |
| `syllable.ca` | ca | sílaba, dita de uma só vez |
| `syllable.co` | co | sílaba, dita de uma só vez |
| `syllable.cu` | cu | sílaba, dita de uma só vez |
| `syllable.na` | na | sílaba, dita de uma só vez |
| `syllable.ne` | ne | sílaba, dita de uma só vez |
| `syllable.ni` | ni | sílaba, dita de uma só vez |
| `syllable.no` | no | sílaba, dita de uma só vez |
| `syllable.nu` | nu | sílaba, dita de uma só vez |
| `syllable.ra` | ra | sílaba, dita de uma só vez |
| `syllable.re` | re | sílaba, dita de uma só vez |
| `syllable.ri` | ri | sílaba, dita de uma só vez |
| `syllable.ro` | ro | sílaba, dita de uma só vez |
| `syllable.ru` | ru | sílaba, dita de uma só vez |
| `syllable.ba` | ba | sílaba, dita de uma só vez |
| `syllable.be` | be | sílaba, dita de uma só vez |
| `syllable.bi` | bi | sílaba, dita de uma só vez |
| `syllable.bo` | bo | sílaba, dita de uma só vez |
| `syllable.bu` | bu | sílaba, dita de uma só vez |
| `syllable.ga` | ga | sílaba, dita de uma só vez |
| `syllable.go` | go | sílaba, dita de uma só vez |
| `syllable.gu` | gu | sílaba, dita de uma só vez |
| `syllable.ja` | ja | sílaba, dita de uma só vez |
| `syllable.je` | je | sílaba, dita de uma só vez |
| `syllable.ji` | ji | sílaba, dita de uma só vez |
| `syllable.jo` | jo | sílaba, dita de uma só vez |
| `syllable.ju` | ju | sílaba, dita de uma só vez |
| `syllable.fa` | fa | sílaba, dita de uma só vez |
| `syllable.fe` | fe | sílaba, dita de uma só vez |
| `syllable.fi` | fi | sílaba, dita de uma só vez |
| `syllable.fo` | fo | sílaba, dita de uma só vez |
| `syllable.fu` | fu | sílaba, dita de uma só vez |
| `syllable.sa` | sa | sílaba, dita de uma só vez |
| `syllable.se` | se | sílaba, dita de uma só vez |
| `syllable.si` | si | sílaba, dita de uma só vez |
| `syllable.so` | so | sílaba, dita de uma só vez |
| `syllable.su` | su | sílaba, dita de uma só vez |
| `syllable.za` | za | sílaba, dita de uma só vez |
| `syllable.ze` | ze | sílaba, dita de uma só vez |
| `syllable.zi` | zi | sílaba, dita de uma só vez |
| `syllable.zo` | zo | sílaba, dita de uma só vez |
| `syllable.zu` | zu | sílaba, dita de uma só vez |
| `syllable.xa` | xa | sílaba, dita de uma só vez |
| `syllable.xe` | xe | sílaba, dita de uma só vez |
| `syllable.xi` | xi | sílaba, dita de uma só vez |
| `syllable.xo` | xo | sílaba, dita de uma só vez |
| `syllable.xu` | xu | sílaba, dita de uma só vez |
| `syllable.cao-03bd` | cão | sílaba, dita de uma só vez |
| `syllable.dro` | dro | sílaba, dita de uma só vez |
| `syllable.da-3cc3` | dá | sílaba, dita de uma só vez |
| `syllable.o` | o | sílaba, dita de uma só vez |
| `syllable.nha` | nha | sílaba, dita de uma só vez |
| `syllable.pin` | pin | sílaba, dita de uma só vez |
| `syllable.i` | i | sílaba, dita de uma só vez |
| `syllable.nho` | nho | sílaba, dita de uma só vez |
| `syllable.a` | a | sílaba, dita de uma só vez |
| `syllable.al` | al | sílaba, dita de uma só vez |
| `syllable.ce` | ce | sílaba, dita de uma só vez |
| `syllable.pan` | pan | sílaba, dita de uma só vez |
| `syllable.ao-ce84` | ão | sílaba, dita de uma só vez |
| `syllable.gre` | gre | sílaba, dita de uma só vez |
| `syllable.par` | par | sílaba, dita de uma só vez |
| `syllable.ur` | ur | sílaba, dita de uma só vez |
| `syllable.bra` | bra | sílaba, dita de uma só vez |
| `syllable.gi` | gi | sílaba, dita de uma só vez |
| `syllable.e` | e | sílaba, dita de uma só vez |
| `syllable.fan` | fan | sílaba, dita de uma só vez |
| `syllable.hi` | hi | sílaba, dita de uma só vez |
| `syllable.po-40b5` | pó | sílaba, dita de uma só vez |
| `syllable.ron` | ron | sílaba, dita de uma só vez |
| `syllable.ran` | ran | sílaba, dita de uma só vez |
| `syllable.tan` | tan | sílaba, dita de uma só vez |
| `syllable.lho` | lho | sílaba, dita de uma só vez |
| `syllable.por` | por | sílaba, dita de uma só vez |
| `syllable.lha` | lha | sílaba, dita de uma só vez |
| `syllable.car` | car | sílaba, dita de uma só vez |
| `syllable.nei` | nei | sílaba, dita de uma só vez |
| `syllable.bur` | bur | sílaba, dita de uma só vez |
| `syllable.boi` | boi | sílaba, dita de uma só vez |
| `syllable.bu-1a38` | bú | sílaba, dita de uma só vez |
| `syllable.son` | son | sílaba, dita de uma só vez |
| `syllable.es` | es | sílaba, dita de uma só vez |
| `syllable.qui` | qui | sílaba, dita de uma só vez |
| `syllable.ou` | ou | sílaba, dita de uma só vez |
| `syllable.co-58e0` | ço | sílaba, dita de uma só vez |
| `syllable.cas` | cas | sílaba, dita de uma só vez |
| `syllable.tor` | tor | sílaba, dita de uma só vez |
| `syllable.can` | can | sílaba, dita de uma só vez |
| `syllable.mor` | mor | sílaba, dita de uma só vez |
| `syllable.pre` | pre | sílaba, dita de uma só vez |
| `syllable.gui` | gui | sílaba, dita de uma só vez |
| `syllable.ca-70aa` | ça | sílaba, dita de uma só vez |
| `syllable.lon` | lon | sílaba, dita de uma só vez |
| `syllable.tra` | tra | sílaba, dita de uma só vez |
| `syllable.pas-7d84` | pás | sílaba, dita de uma só vez |
| `syllable.gai` | gai | sílaba, dita de uma só vez |
| `syllable.guim` | guim | sílaba, dita de uma só vez |
| `syllable.a-1069` | á | sílaba, dita de uma só vez |
| `syllable.vao-0c78` | vão | sílaba, dita de uma só vez |
| `syllable.cis` | cis | sílaba, dita de uma só vez |
| `syllable.fla` | fla | sílaba, dita de uma só vez |
| `syllable.min` | min | sílaba, dita de uma só vez |
| `syllable.gan` | gan | sílaba, dita de uma só vez |
| `syllable.pom` | pom | sílaba, dita de uma só vez |
| `syllable.pei` | pei | sílaba, dita de uma só vez |
| `syllable.lao-cfea` | lão | sílaba, dita de uma só vez |
| `syllable.rao-9f14` | rão | sílaba, dita de uma só vez |
| `syllable.lei` | lei | sílaba, dita de uma só vez |
| `syllable.gol` | gol | sílaba, dita de uma só vez |
| `syllable.pol` | pol | sílaba, dita de uma só vez |
| `syllable.for` | for | sílaba, dita de uma só vez |
| `syllable.gos` | gos | sílaba, dita de uma só vez |
| `syllable.gue` | gue | sílaba, dita de uma só vez |
| `syllable.os` | os | sílaba, dita de uma só vez |
| `syllable.tar` | tar | sílaba, dita de uma só vez |
| `syllable.cro` | cro | sílaba, dita de uma só vez |
| `syllable.gar` | gar | sílaba, dita de uma só vez |
| `syllable.nos` | nos | sílaba, dita de uma só vez |
| `syllable.sau` | sau | sílaba, dita de uma só vez |
| `syllable.dra` | dra | sílaba, dita de uma só vez |
| `syllable.gao-2ae1` | gão | sílaba, dita de uma só vez |
| `syllable.u` | u | sílaba, dita de uma só vez |
| `syllable.cor-9846` | cór | sílaba, dita de uma só vez |
| `syllable.col` | col | sílaba, dita de uma só vez |
| `syllable.bor` | bor | sílaba, dita de uma só vez |
| `syllable.cor` | cor | sílaba, dita de uma só vez |
| `syllable.mos` | mos | sílaba, dita de uma só vez |
| `syllable.gri` | gri | sílaba, dita de uma só vez |
| `syllable.ca-5925` | çã | sílaba, dita de uma só vez |
| `syllable.mao-d08b` | mão | sílaba, dita de uma só vez |
| `syllable.lan` | lan | sílaba, dita de uma só vez |
| `syllable.ci` | ci | sílaba, dita de uma só vez |
| `syllable.pes-6d7b` | pês | sílaba, dita de uma só vez |
| `syllable.nas-7d92` | nás | sílaba, dita de uma só vez |
| `syllable.ki` | ki | sílaba, dita de uma só vez |
| `syllable.wi` | wi | sílaba, dita de uma só vez |
| `syllable.man` | man | sílaba, dita de uma só vez |
| `syllable.mir` | mir | sílaba, dita de uma só vez |
| `syllable.zei` | zei | sílaba, dita de uma só vez |
| `syllable.nou` | nou | sílaba, dita de uma só vez |
| `syllable.bro-93a3` | bró | sílaba, dita de uma só vez |
| `syllable.los` | los | sílaba, dita de uma só vez |
| `syllable.men` | men | sílaba, dita de uma só vez |
| `syllable.rin` | rin | sílaba, dita de uma só vez |
| `syllable.ge` | ge | sílaba, dita de uma só vez |
| `syllable.er` | er | sílaba, dita de uma só vez |
| `syllable.fei` | fei | sílaba, dita de uma só vez |
| `syllable.jao-addc` | jão | sílaba, dita de uma só vez |
| `syllable.im` | im | sílaba, dita de uma só vez |
| `syllable.bo-0e53` | bó | sílaba, dita de uma só vez |
| `syllable.pao-6c9e` | pão | sílaba, dita de uma só vez |
| `syllable.quei` | quei | sílaba, dita de uma só vez |
| `syllable.tei` | tei | sílaba, dita de uma só vez |
| `syllable.mel` | mel | sílaba, dita de uma só vez |
| `syllable.sal` | sal | sílaba, dita de uma só vez |
| `syllable.ar` | ar | sílaba, dita de uma só vez |
| `syllable.roz` | roz | sílaba, dita de uma só vez |
| `syllable.ham` | ham | sílaba, dita de uma só vez |
| `syllable.bur-abbe` | búr | sílaba, dita de uma só vez |
| `syllable.guer` | guer | sílaba, dita de uma só vez |
| `syllable.san` | san | sílaba, dita de uma só vez |
| `syllable.i-24cd` | í | sílaba, dita de uma só vez |
| `syllable.che` | che | sílaba, dita de uma só vez |
| `syllable.fran` | fran | sílaba, dita de uma só vez |
| `syllable.cha` | cha | sílaba, dita de uma só vez |
| `syllable.cho` | cho | sílaba, dita de uma só vez |
| `syllable.chu` | chu | sílaba, dita de uma só vez |
| `syllable.que` | que | sílaba, dita de uma só vez |
| `syllable.dim` | dim | sílaba, dita de uma só vez |
| `syllable.sol` | sol | sílaba, dita de uma só vez |
| `syllable.tre` | tre | sílaba, dita de uma só vez |
| `syllable.vem` | vem | sílaba, dita de uma só vez |
| `syllable.tro` | tro | sílaba, dita de uma só vez |
| `syllable.rai` | rai | sílaba, dita de uma só vez |
| `syllable.ris` | ris | sílaba, dita de uma só vez |
| `syllable.on` | on | sílaba, dita de uma só vez |
| `syllable.noi` | noi | sílaba, dita de uma só vez |
| `syllable.flor` | flor | sílaba, dita de uma só vez |
| `syllable.ras` | ras | sílaba, dita de uma só vez |
| `syllable.plan` | plan | sílaba, dita de uma só vez |
| `syllable.ar-5de1` | ár | sílaba, dita de uma só vez |
| `syllable.pal` | pal | sílaba, dita de uma só vez |
| `syllable.mei` | mei | sílaba, dita de uma só vez |
| `syllable.nhei` | nhei | sílaba, dita de uma só vez |
| `syllable.tron` | tron | sílaba, dita de uma só vez |
| `syllable.mon` | mon | sílaba, dita de uma só vez |
| `syllable.vul` | vul | sílaba, dita de uma só vez |
| `syllable.ter` | ter | sílaba, dita de uma só vez |
| `syllable.pla` | pla | sílaba, dita de uma só vez |
| `syllable.con` | con | sílaba, dita de uma só vez |
| `syllable.ral` | ral | sílaba, dita de uma só vez |
| `syllable.fa-30fd` | fá | sílaba, dita de uma só vez |
| `syllable.dei` | dei | sílaba, dita de uma só vez |
| `syllable.vei` | vei | sílaba, dita de uma só vez |
| `syllable.lam-ea79` | lâm | sílaba, dita de uma só vez |
| `syllable.pra` | pra | sílaba, dita de uma só vez |
| `syllable.lher` | lher | sílaba, dita de uma só vez |
| `syllable.cha-cbe2` | chá | sílaba, dita de uma só vez |
| `syllable.fras` | fras | sílaba, dita de uma só vez |
| `syllable.ces` | ces | sílaba, dita de uma só vez |
| `syllable.vas` | vas | sílaba, dita de uma só vez |
| `syllable.sou` | sou | sílaba, dita de uma só vez |
| `syllable.bao-3c04` | bão | sílaba, dita de uma só vez |
| `syllable.pon` | pon | sílaba, dita de uma só vez |
| `syllable.bal` | bal | sílaba, dita de uma só vez |
| `syllable.sao-608d` | são | sílaba, dita de uma só vez |
| `syllable.lo-fbd1` | ló | sílaba, dita de uma só vez |
| `syllable.des` | des | sílaba, dita de uma só vez |
| `syllable.per` | per | sílaba, dita de uma só vez |
| `syllable.dor` | dor | sílaba, dita de uma só vez |
| `syllable.cam` | cam | sílaba, dita de uma só vez |
| `syllable.ei` | ei | sílaba, dita de uma só vez |
| `syllable.ves` | ves | sílaba, dita de uma só vez |
| `syllable.cal` | cal | sílaba, dita de uma só vez |
| `syllable.cas-c0bb` | ças | sílaba, dita de uma só vez |
| `syllable.coes-5733` | ções | sílaba, dita de uma só vez |
| `syllable.peu-26a6` | péu | sílaba, dita de uma só vez |
| `syllable.ne-5ced` | né | sílaba, dita de uma só vez |
| `syllable.chi` | chi | sílaba, dita de uma só vez |
| `syllable.o-f1d3` | ó | sílaba, dita de uma só vez |
| `syllable.qui-384f` | quí | sílaba, dita de uma só vez |
| `syllable.nel` | nel | sílaba, dita de uma só vez |
| `syllable.riz` | riz | sílaba, dita de uma só vez |
| `syllable.lin-7593` | lín | sílaba, dita de uma só vez |
| `syllable.gua` | gua | sílaba, dita de uma só vez |
| `syllable.den` | den | sílaba, dita de uma só vez |
| `syllable.pe-2fb7` | pé | sílaba, dita de uma só vez |
| `syllable.ce-dd9e` | cé | sílaba, dita de uma só vez |
| `syllable.bro` | bro | sílaba, dita de uma só vez |
| `syllable.cao-b8be` | ção | sílaba, dita de uma só vez |
| `syllable.pul` | pul | sílaba, dita de uma só vez |
| `syllable.moes-0758` | mões | sílaba, dita de uma só vez |
| `syllable.au` | au | sílaba, dita de uma só vez |
| `syllable.ta-2633` | tá | sílaba, dita de uma só vez |
| `syllable.am` | am | sílaba, dita de uma só vez |
| `syllable.lan-e560` | lân | sílaba, dita de uma só vez |
| `syllable.com` | com | sílaba, dita de uma só vez |
| `syllable.le-0603` | lé | sílaba, dita de uma só vez |
| `syllable.tri` | tri | sílaba, dita de uma só vez |
| `syllable.fe-2365` | fé | sílaba, dita de uma só vez |
| `syllable.he` | he | sílaba, dita de uma só vez |
| `syllable.cop-94e0` | cóp | sílaba, dita de uma só vez |
| `syllable.tao-4d02` | tão | sílaba, dita de uma só vez |
| `syllable.ov-9b5f` | óv | sílaba, dita de uma só vez |
| `syllable.das` | das | sílaba, dita de uma só vez |
| `syllable.bar` | bar | sílaba, dita de uma só vez |
| `syllable.cle` | cle | sílaba, dita de uma só vez |
| `syllable.pneu` | pneu | sílaba, dita de uma só vez |
| `syllable.ma-1640` | má | sílaba, dita de uma só vez |
| `syllable.an-1a5a` | ân | sílaba, dita de uma só vez |
| `syllable.la-139b` | lá | sílaba, dita de uma só vez |
| `syllable.pis` | pis | sílaba, dita de uma só vez |
| `syllable.cel` | cel | sílaba, dita de uma só vez |
| `syllable.vro` | vro | sílaba, dita de uma só vez |
| `syllable.der` | der | sílaba, dita de uma só vez |
| `syllable.re-23f1` | ré | sílaba, dita de uma só vez |
| `syllable.qua` | qua | sílaba, dita de uma só vez |
| `syllable.cli` | cli | sílaba, dita de uma só vez |
| `syllable.cla` | cla | sílaba, dita de uma só vez |
| `syllable.pres` | pres | sílaba, dita de uma só vez |
| `syllable.len` | len | sílaba, dita de uma só vez |
| `syllable.cir-94c8` | cír | sílaba, dita de uma só vez |
| `syllable.cros` | cros | sílaba, dita de uma só vez |
| `syllable.co-e7d0` | có | sílaba, dita de uma só vez |
| `syllable.les` | les | sílaba, dita de uma só vez |
| `syllable.pro` | pro | sílaba, dita de uma só vez |
| `syllable.fes` | fes | sílaba, dita de uma só vez |
| `syllable.sor` | sor | sílaba, dita de uma só vez |
| `syllable.io` | io | sílaba, dita de uma só vez |
| `syllable.io-7543` | iô | sílaba, dita de uma só vez |
| `syllable.bo-16d2` | bô | sílaba, dita de uma só vez |
| `syllable.drez` | drez | sílaba, dita de uma só vez |
| `syllable.ros` | ros | sílaba, dita de uma só vez |
| `syllable.sel` | sel | sílaba, dita de uma só vez |
| `syllable.tim` | tim | sílaba, dita de uma só vez |
| `syllable.hos` | hos | sílaba, dita de uma só vez |
| `syllable.tal` | tal | sílaba, dita de uma só vez |
| `syllable.ho` | ho | sílaba, dita de uma só vez |
| `syllable.tel` | tel | sílaba, dita de uma só vez |
| `syllable.ban` | ban | sílaba, dita de uma só vez |
| `syllable.seu` | seu | sílaba, dita de uma só vez |
| `syllable.bri` | bri | sílaba, dita de uma só vez |
| `syllable.cir` | cir | sílaba, dita de uma só vez |
| `syllable.ten` | ten | sílaba, dita de uma só vez |
| `syllable.fon` | fon | sílaba, dita de uma só vez |
| `syllable.prai` | prai | sílaba, dita de uma só vez |
| `syllable.ser` | ser | sílaba, dita de uma só vez |
| `syllable.be-3a81` | bé | sílaba, dita de uma só vez |
| `syllable.mem` | mem | sílaba, dita de uma só vez |
| `syllable.mae-c659` | mãe | sílaba, dita de uma só vez |
| `syllable.vo-ba97` | vó | sílaba, dita de uma só vez |
| `syllable.vo-b57e` | vô | sílaba, dita de uma só vez |
| `syllable.rui` | rui | sílaba, dita de uma só vez |
| `syllable.li-0ccf` | lí | sílaba, dita de uma só vez |
| `syllable.bom` | bom | sílaba, dita de uma só vez |
| `syllable.bei` | bei | sílaba, dita de uma só vez |
| `syllable.me-23d8` | mé | sílaba, dita de uma só vez |
| `syllable.as` | as | sílaba, dita de uma só vez |
| `syllable.nau` | nau | sílaba, dita de uma só vez |
| `syllable.iz` | iz | sílaba, dita de uma só vez |
| `syllable.cul` | cul | sílaba, dita de uma só vez |
| `syllable.en` | en | sílaba, dita de uma só vez |
| `syllable.tis` | tis | sílaba, dita de uma só vez |
| `syllable.ca-ce53` | câ | sílaba, dita de uma só vez |
| `syllable.dan` | dan | sílaba, dita de uma só vez |
| `syllable.prin` | prin | sílaba, dita de uma só vez |
| `syllable.prin-35a7` | prín | sílaba, dita de uma só vez |
| `syllable.rei` | rei | sílaba, dita de uma só vez |
| `syllable.bru` | bru | sílaba, dita de uma só vez |
| `syllable.ge-8542` | gé | sílaba, dita de uma só vez |
| `syllable.tas` | tas | sílaba, dita de uma só vez |
| `syllable.an` | an | sílaba, dita de uma só vez |
| `syllable.nin` | nin | sílaba, dita de uma só vez |
| `syllable.tam` | tam | sílaba, dita de uma só vez |
| `syllable.trom` | trom | sílaba, dita de uma só vez |
| `syllable.flau` | flau | sílaba, dita de uma só vez |
| `syllable.aus` | aus | sílaba, dita de uma só vez |
| `syllable.res` | res | sílaba, dita de uma só vez |
| `syllable.ra-1659` | rá | sílaba, dita de uma só vez |
| `syllable.pau` | pau | sílaba, dita de uma só vez |
| `syllable.te-33cb` | té | sílaba, dita de uma só vez |
| `syllable.nis` | nis | sílaba, dita de uma só vez |
| `syllable.bas` | bas | sílaba, dita de uma só vez |
| `syllable.bol` | bol | sílaba, dita de uma só vez |
| `syllable.ra-1140` | râ | sílaba, dita de uma só vez |
| `syllable.ho-cc3d` | hó | sílaba, dita de uma só vez |
| `syllable.ka` | ka | sílaba, dita de uma só vez |
| `syllable.sur` | sur | sílaba, dita de uma só vez |
| `syllable.fis` | fis | sílaba, dita de uma só vez |
| `syllable.no-30bf` | nó | sílaba, dita de uma só vez |
| `syllable.pes` | pes | sílaba, dita de uma só vez |
| `syllable.lhar` | lhar | sílaba, dita de uma só vez |
| `syllable.guar` | guar | sílaba, dita de uma só vez |
| `syllable.mar` | mar | sílaba, dita de uma só vez |
| `syllable.eu` | eu | sílaba, dita de uma só vez |
| `syllable.pren` | pren | sílaba, dita de uma só vez |
| `syllable.cai` | cai | sílaba, dita de uma só vez |
| `syllable.pas` | pas | sílaba, dita de uma só vez |
| `syllable.jor` | jor | sílaba, dita de uma só vez |
| `syllable.nal` | nal | sílaba, dita de uma só vez |
| `syllable.mo-34d6` | mó | sílaba, dita de uma só vez |
| `syllable.vel` | vel | sílaba, dita de uma só vez |
| `syllable.dis` | dis | sílaba, dita de uma só vez |
| `syllable.bus-ad71` | bús | sílaba, dita de uma só vez |
| `syllable.lhe` | lhe | sílaba, dita de uma só vez |
| `syllable.pen` | pen | sílaba, dita de uma só vez |
| `syllable.pri` | pri | sílaba, dita de uma só vez |
| `syllable.tos` | tos | sílaba, dita de uma só vez |
| `syllable.ren` | ren | sílaba, dita de uma só vez |
| `syllable.ril` | ril | sílaba, dita de uma só vez |
| `syllable.tom` | tom | sílaba, dita de uma só vez |

## Números

| Chave | Texto |
| --- | --- |
| `number.0` | zero |
| `number.1` | um |
| `number.2` | dois |
| `number.3` | três |
| `number.4` | quatro |
| `number.5` | cinco |
| `number.6` | seis |
| `number.7` | sete |
| `number.8` | oito |
| `number.9` | nove |
| `number.10` | dez |
| `number.11` | onze |
| `number.12` | doze |
| `number.13` | treze |
| `number.14` | catorze |
| `number.15` | quinze |
| `number.16` | dezasseis |
| `number.17` | dezassete |
| `number.18` | dezoito |
| `number.19` | dezanove |
| `number.20` | vinte |
| `number.21` | vinte e um |
| `number.22` | vinte e dois |
| `number.23` | vinte e três |
| `number.24` | vinte e quatro |
| `number.25` | vinte e cinco |
| `number.26` | vinte e seis |
| `number.27` | vinte e sete |
| `number.28` | vinte e oito |
| `number.29` | vinte e nove |
| `number.30` | trinta |
| `number.31` | trinta e um |
| `number.32` | trinta e dois |
| `number.33` | trinta e três |
| `number.34` | trinta e quatro |
| `number.35` | trinta e cinco |
| `number.36` | trinta e seis |
| `number.37` | trinta e sete |
| `number.38` | trinta e oito |
| `number.39` | trinta e nove |
| `number.40` | quarenta |
| `number.41` | quarenta e um |
| `number.42` | quarenta e dois |
| `number.43` | quarenta e três |
| `number.44` | quarenta e quatro |
| `number.45` | quarenta e cinco |
| `number.46` | quarenta e seis |
| `number.47` | quarenta e sete |
| `number.48` | quarenta e oito |
| `number.49` | quarenta e nove |
| `number.50` | cinquenta |
| `number.51` | cinquenta e um |
| `number.52` | cinquenta e dois |
| `number.53` | cinquenta e três |
| `number.54` | cinquenta e quatro |
| `number.55` | cinquenta e cinco |
| `number.56` | cinquenta e seis |
| `number.57` | cinquenta e sete |
| `number.58` | cinquenta e oito |
| `number.59` | cinquenta e nove |
| `number.60` | sessenta |
| `number.61` | sessenta e um |
| `number.62` | sessenta e dois |
| `number.63` | sessenta e três |
| `number.64` | sessenta e quatro |
| `number.65` | sessenta e cinco |
| `number.66` | sessenta e seis |
| `number.67` | sessenta e sete |
| `number.68` | sessenta e oito |
| `number.69` | sessenta e nove |
| `number.70` | setenta |
| `number.71` | setenta e um |
| `number.72` | setenta e dois |
| `number.73` | setenta e três |
| `number.74` | setenta e quatro |
| `number.75` | setenta e cinco |
| `number.76` | setenta e seis |
| `number.77` | setenta e sete |
| `number.78` | setenta e oito |
| `number.79` | setenta e nove |
| `number.80` | oitenta |
| `number.81` | oitenta e um |
| `number.82` | oitenta e dois |
| `number.83` | oitenta e três |
| `number.84` | oitenta e quatro |
| `number.85` | oitenta e cinco |
| `number.86` | oitenta e seis |
| `number.87` | oitenta e sete |
| `number.88` | oitenta e oito |
| `number.89` | oitenta e nove |
| `number.90` | noventa |
| `number.91` | noventa e um |
| `number.92` | noventa e dois |
| `number.93` | noventa e três |
| `number.94` | noventa e quatro |
| `number.95` | noventa e cinco |
| `number.96` | noventa e seis |
| `number.97` | noventa e sete |
| `number.98` | noventa e oito |
| `number.99` | noventa e nove |
| `number.100` | cem |

## Palavras

| Chave | Texto |
| --- | --- |
| `word.gato` | gato |
| `word.cao` | cão |
| `word.pato` | pato |
| `word.vaca` | vaca |
| `word.cavalo` | cavalo |
| `word.camelo` | camelo |
| `word.dromedario` | dromedário |
| `word.macaco` | macaco |
| `word.galo` | galo |
| `word.galinha` | galinha |
| `word.pintainho` | pintainho |
| `word.lobo` | lobo |
| `word.sapo` | sapo |
| `word.foca` | foca |
| `word.rato` | rato |
| `word.javali` | javali |
| `word.veado` | veado |
| `word.alce` | alce |
| `word.coala` | coala |
| `word.lama` | lama |
| `word.mamute` | mamute |
| `word.panda` | panda |
| `word.leao` | leão |
| `word.tigre` | tigre |
| `word.leopardo` | leopardo |
| `word.urso` | urso |
| `word.zebra` | zebra |
| `word.girafa` | girafa |
| `word.elefante` | elefante |
| `word.hipopotamo` | hipopótamo |
| `word.rinoceronte` | rinoceronte |
| `word.gorila` | gorila |
| `word.orangotango` | orangotango |
| `word.coelho` | coelho |
| `word.porco` | porco |
| `word.ovelha` | ovelha |
| `word.carneiro` | carneiro |
| `word.cabra` | cabra |
| `word.burro` | burro |
| `word.boi` | boi |
| `word.bufalo` | búfalo |
| `word.bisonte` | bisonte |
| `word.raposa` | raposa |
| `word.esquilo` | esquilo |
| `word.ourico` | ouriço |
| `word.texugo` | texugo |
| `word.castor` | castor |
| `word.canguru` | canguru |
| `word.morcego` | morcego |
| `word.preguica` | preguiça |
| `word.lontra` | lontra |
| `word.passaro` | pássaro |
| `word.papagaio` | papagaio |
| `word.pinguim` | pinguim |
| `word.coruja` | coruja |
| `word.aguia` | águia |
| `word.pavao` | pavão |
| `word.peru` | peru |
| `word.cisne` | cisne |
| `word.flamingo` | flamingo |
| `word.ganso` | ganso |
| `word.pomba` | pomba |
| `word.peixe` | peixe |
| `word.peixe-balao` | peixe-balão |
| `word.tubarao` | tubarão |
| `word.baleia` | baleia |
| `word.golfinho` | golfinho |
| `word.polvo` | polvo |
| `word.lula` | lula |
| `word.alforreca` | alforreca |
| `word.lagosta` | lagosta |
| `word.caranguejo` | caranguejo |
| `word.camarao` | camarão |
| `word.ostra` | ostra |
| `word.tartaruga` | tartaruga |
| `word.crocodilo` | crocodilo |
| `word.cobra` | cobra |
| `word.lagartixa` | lagartixa |
| `word.dinossauro` | dinossauro |
| `word.dragao` | dragão |
| `word.unicornio` | unicórnio |
| `word.caracol` | caracol |
| `word.borboleta` | borboleta |
| `word.abelha` | abelha |
| `word.joaninha` | joaninha |
| `word.escaravelho` | escaravelho |
| `word.formiga` | formiga |
| `word.aranha` | aranha |
| `word.escorpiao` | escorpião |
| `word.mosca` | mosca |
| `word.mosquito` | mosquito |
| `word.minhoca` | minhoca |
| `word.grilo` | grilo |
| `word.maca` | maçã |
| `word.pera` | pera |
| `word.banana` | banana |
| `word.uva` | uva |
| `word.laranja` | laranja |
| `word.limao` | limão |
| `word.morango` | morango |
| `word.melancia` | melancia |
| `word.melao` | melão |
| `word.cereja` | cereja |
| `word.pessego` | pêssego |
| `word.ananas` | ananás |
| `word.coco` | coco |
| `word.kiwi` | kiwi |
| `word.abacate` | abacate |
| `word.manga` | manga |
| `word.mirtilo` | mirtilo |
| `word.azeitona` | azeitona |
| `word.tomate` | tomate |
| `word.batata` | batata |
| `word.batata-doce` | batata-doce |
| `word.cenoura` | cenoura |
| `word.cebola` | cebola |
| `word.alho` | alho |
| `word.alface` | alface |
| `word.brocolos` | brócolos |
| `word.pepino` | pepino |
| `word.pimento` | pimento |
| `word.malagueta` | malagueta |
| `word.beringela` | beringela |
| `word.milho` | milho |
| `word.ervilha` | ervilha |
| `word.feijao` | feijão |
| `word.cogumelo` | cogumelo |
| `word.castanha` | castanha |
| `word.amendoim` | amendoim |
| `word.abobora` | abóbora |
| `word.pao` | pão |
| `word.baguete` | baguete |
| `word.queijo` | queijo |
| `word.ovo` | ovo |
| `word.leite` | leite |
| `word.manteiga` | manteiga |
| `word.mel` | mel |
| `word.sal` | sal |
| `word.arroz` | arroz |
| `word.esparguete` | esparguete |
| `word.salada` | salada |
| `word.hamburguer` | hambúrguer |
| `word.sanduiche` | sanduíche |
| `word.frango` | frango |
| `word.bife` | bife |
| `word.gelado` | gelado |
| `word.bolo` | bolo |
| `word.bolacha` | bolacha |
| `word.chocolate` | chocolate |
| `word.rebucado` | rebuçado |
| `word.chupa-chupa` | chupa-chupa |
| `word.queque` | queque |
| `word.panqueca` | panqueca |
| `word.tarte` | tarte |
| `word.pudim` | pudim |
| `word.pipoca` | pipoca |
| `word.sumo` | sumo |
| `word.sol` | sol |
| `word.lua` | lua |
| `word.estrela` | estrela |
| `word.nuvem` | nuvem |
| `word.chuva` | chuva |
| `word.neve` | neve |
| `word.trovoada` | trovoada |
| `word.tornado` | tornado |
| `word.raio` | raio |
| `word.arco-iris` | arco-íris |
| `word.fogo` | fogo |
| `word.gota` | gota |
| `word.gelo` | gelo |
| `word.onda` | onda |
| `word.noite` | noite |
| `word.flor` | flor |
| `word.rosa` | rosa |
| `word.tulipa` | tulipa |
| `word.girassol` | girassol |
| `word.planta` | planta |
| `word.arvore` | árvore |
| `word.palmeira` | palmeira |
| `word.pinheiro` | pinheiro |
| `word.cato` | cato |
| `word.folha` | folha |
| `word.trevo` | trevo |
| `word.tronco` | tronco |
| `word.montanha` | montanha |
| `word.vulcao` | vulcão |
| `word.pedra` | pedra |
| `word.terra` | terra |
| `word.planeta` | planeta |
| `word.cometa` | cometa |
| `word.ninho` | ninho |
| `word.pena` | pena |
| `word.concha` | concha |
| `word.coral` | coral |
| `word.casa` | casa |
| `word.cama` | cama |
| `word.sofa` | sofá |
| `word.cadeira` | cadeira |
| `word.porta` | porta |
| `word.janela` | janela |
| `word.chave` | chave |
| `word.cadeado` | cadeado |
| `word.banheira` | banheira |
| `word.chuveiro` | chuveiro |
| `word.torneira` | torneira |
| `word.sanita` | sanita |
| `word.espelho` | espelho |
| `word.vela` | vela |
| `word.lampada` | lâmpada |
| `word.panela` | panela |
| `word.prato` | prato |
| `word.copo` | copo |
| `word.colher` | colher |
| `word.faca` | faca |
| `word.chavena` | chávena |
| `word.bule` | bule |
| `word.tigela` | tigela |
| `word.frasco` | frasco |
| `word.cesto` | cesto |
| `word.vassoura` | vassoura |
| `word.sabao` | sabão |
| `word.esponja` | esponja |
| `word.balde` | balde |
| `word.escova` | escova |
| `word.escada` | escada |
| `word.tijolo` | tijolo |
| `word.televisao` | televisão |
| `word.telefone` | telefone |
| `word.relogio` | relógio |
| `word.despertador` | despertador |
| `word.campainha` | campainha |
| `word.lixo` | lixo |
| `word.ratoeira` | ratoeira |
| `word.sapato` | sapato |
| `word.bota` | bota |
| `word.luva` | luva |
| `word.vestido` | vestido |
| `word.casaco` | casaco |
| `word.camisola` | camisola |
| `word.camisa` | camisa |
| `word.calcas` | calças |
| `word.calcoes` | calções |
| `word.chapeu` | chapéu |
| `word.cartola` | cartola |
| `word.bone` | boné |
| `word.capacete` | capacete |
| `word.cachecol` | cachecol |
| `word.chinelo` | chinelo |
| `word.sandalia` | sandália |
| `word.sapatilha` | sapatilha |
| `word.meia` | meia |
| `word.coroa` | coroa |
| `word.oculos` | óculos |
| `word.laco` | laço |
| `word.quimono` | quimono |
| `word.biquini` | biquíni |
| `word.colete` | colete |
| `word.bata` | bata |
| `word.anel` | anel |
| `word.mala` | mala |
| `word.olho` | olho |
| `word.orelha` | orelha |
| `word.nariz` | nariz |
| `word.boca` | boca |
| `word.lingua` | língua |
| `word.dente` | dente |
| `word.mao` | mão |
| `word.pe` | pé |
| `word.perna` | perna |
| `word.braco` | braço |
| `word.unha` | unha |
| `word.cerebro` | cérebro |
| `word.coracao` | coração |
| `word.pulmoes` | pulmões |
| `word.osso` | osso |
| `word.carro` | carro |
| `word.jipe` | jipe |
| `word.autocarro` | autocarro |
| `word.carrinha` | carrinha |
| `word.camiao` | camião |
| `word.trator` | trator |
| `word.taxi` | táxi |
| `word.ambulancia` | ambulância |
| `word.comboio` | comboio |
| `word.eletrico` | elétrico |
| `word.metro` | metro |
| `word.teleferico` | teleférico |
| `word.aviao` | avião |
| `word.helicoptero` | helicóptero |
| `word.foguetao` | foguetão |
| `word.ovni` | óvni |
| `word.paraquedas` | paraquedas |
| `word.barco` | barco |
| `word.navio` | navio |
| `word.canoa` | canoa |
| `word.mota` | mota |
| `word.bicicleta` | bicicleta |
| `word.trotinete` | trotinete |
| `word.pneu` | pneu |
| `word.semaforo` | semáforo |
| `word.ancora` | âncora |
| `word.lapis` | lápis |
| `word.caneta` | caneta |
| `word.pincel` | pincel |
| `word.paleta` | paleta |
| `word.livro` | livro |
| `word.caderno` | caderno |
| `word.regua` | régua |
| `word.esquadro` | esquadro |
| `word.tesoura` | tesoura |
| `word.clipe` | clipe |
| `word.mochila` | mochila |
| `word.computador` | computador |
| `word.teclado` | teclado |
| `word.impressora` | impressora |
| `word.calendario` | calendário |
| `word.abaco` | ábaco |
| `word.quadrado` | quadrado |
| `word.circulo` | círculo |
| `word.triangulo` | triângulo |
| `word.lupa` | lupa |
| `word.microscopio` | microscópio |
| `word.telescopio` | telescópio |
| `word.mapa` | mapa |
| `word.professor` | professor |
| `word.professora` | professora |
| `word.bola` | bola |
| `word.boneca` | boneca |
| `word.peluche` | peluche |
| `word.balao` | balão |
| `word.dado` | dado |
| `word.ioio` | ioiô |
| `word.robo` | robô |
| `word.xadrez` | xadrez |
| `word.consola` | consola |
| `word.escorrega` | escorrega |
| `word.carrossel` | carrossel |
| `word.patim` | patim |
| `word.escola` | escola |
| `word.hospital` | hospital |
| `word.hotel` | hotel |
| `word.banco` | banco |
| `word.loja` | loja |
| `word.igreja` | igreja |
| `word.castelo` | castelo |
| `word.museu` | museu |
| `word.fabrica` | fábrica |
| `word.estadio` | estádio |
| `word.estacao` | estação |
| `word.cidade` | cidade |
| `word.circo` | circo |
| `word.tenda` | tenda |
| `word.cabana` | cabana |
| `word.torre` | torre |
| `word.ponte` | ponte |
| `word.fonte` | fonte |
| `word.parque` | parque |
| `word.praia` | praia |
| `word.ilha` | ilha |
| `word.deserto` | deserto |
| `word.bebe` | bebé |
| `word.menino` | menino |
| `word.menina` | menina |
| `word.homem` | homem |
| `word.mulher` | mulher |
| `word.mae` | mãe |
| `word.avo` | avó |
| `word.avo-2` | avô |
| `word.ruivo` | ruivo |
| `word.ruiva` | ruiva |
| `word.noiva` | noiva |
| `word.policia` | polícia |
| `word.bombeiro` | bombeiro |
| `word.medico` | médico |
| `word.cozinheiro` | cozinheiro |
| `word.astronauta` | astronauta |
| `word.piloto` | piloto |
| `word.juiz` | juiz |
| `word.pintor` | pintor |
| `word.agricultor` | agricultor |
| `word.cientista` | cientista |
| `word.mecanico` | mecânico |
| `word.detetive` | detetive |
| `word.dancarina` | dançarina |
| `word.palhaco` | palhaço |
| `word.princesa` | princesa |
| `word.principe` | príncipe |
| `word.fada` | fada |
| `word.sereia` | sereia |
| `word.bruxa` | bruxa |
| `word.genio` | génio |
| `word.fantasma` | fantasma |
| `word.anjo` | anjo |
| `word.ninja` | ninja |
| `word.piano` | piano |
| `word.guitarra` | guitarra |
| `word.violino` | violino |
| `word.banjo` | banjo |
| `word.tambor` | tambor |
| `word.trompete` | trompete |
| `word.saxofone` | saxofone |
| `word.flauta` | flauta |
| `word.acordeao` | acordeão |
| `word.maracas` | maracas |
| `word.microfone` | microfone |
| `word.auscultadores` | auscultadores |
| `word.radio` | rádio |
| `word.nota` | nota |
| `word.pauta` | pauta |
| `word.tenis` | ténis |
| `word.basquetebol` | basquetebol |
| `word.voleibol` | voleibol |
| `word.andebol` | andebol |
| `word.basebol` | basebol |
| `word.raguebi` | râguebi |
| `word.hoquei` | hóquei |
| `word.golfe` | golfe |
| `word.boxe` | boxe |
| `word.karate` | karaté |
| `word.esgrima` | esgrima |
| `word.ginastica` | ginástica |
| `word.natacao` | natação |
| `word.remo` | remo |
| `word.surfista` | surfista |
| `word.esqui` | esqui |
| `word.treno` | trenó |
| `word.pesca` | pesca |
| `word.bilhar` | bilhar |
| `word.alvo` | alvo |
| `word.baliza` | baliza |
| `word.medalha` | medalha |
| `word.taca` | taça |
| `word.guarda-chuva` | guarda-chuva |
| `word.martelo` | martelo |
| `word.serra` | serra |
| `word.machado` | machado |
| `word.picareta` | picareta |
| `word.parafuso` | parafuso |
| `word.gancho` | gancho |
| `word.iman` | íman |
| `word.lanterna` | lanterna |
| `word.pilha` | pilha |
| `word.ficha` | ficha |
| `word.moeda` | moeda |
| `word.euro` | euro |
| `word.dinheiro` | dinheiro |
| `word.cartao` | cartão |
| `word.diamante` | diamante |
| `word.prenda` | prenda |
| `word.caixa` | caixa |
| `word.envelope` | envelope |
| `word.etiqueta` | etiqueta |
| `word.pasta` | pasta |
| `word.jornal` | jornal |
| `word.telemovel` | telemóvel |
| `word.camara` | câmara |
| `word.disco` | disco |
| `word.megafone` | megafone |
| `word.sino` | sino |
| `word.bussola` | bússola |
| `word.balanca` | balança |
| `word.ampulheta` | ampulheta |
| `word.termometro` | termómetro |
| `word.penso` | penso |
| `word.comprimido` | comprimido |
| `word.estetoscopio` | estetoscópio |
| `word.biberao` | biberão |
| `word.agulha` | agulha |
| `word.alfinete` | alfinete |
| `word.linha` | linha |
| `word.novelo` | novelo |
| `word.espada` | espada |
| `word.escudo` | escudo |
| `word.arco` | arco |
| `word.corrente` | corrente |
| `word.barril` | barril |
| `word.lata` | lata |
| `word.leque` | leque |
| `word.pente` | pente |
| `word.batom` | batom |
| `word.varinha` | varinha |
| `word.boia` | boia |
| `word.satelite` | satélite |

## Frases

| Chave | Texto |
| --- | --- |
| `sentence.s001` | O pato nada. |
| `sentence.s002` | A mala pesa muito. |
| `sentence.s003` | O gato bebe leite. |
| `sentence.s004` | A Rita come sopa. |
| `sentence.s005` | O carro tem rodas. |
| `sentence.s006` | A lua dá luz. |
| `sentence.s007` | O sapo salta muito. |
| `sentence.s008` | A bola rola. |
| `sentence.s009` | O bebé toma banho. |
| `sentence.s010` | A vaca dá leite. |
| `sentence.s011` | A menina lê muito. |
| `sentence.s012` | O galo canta cedo. |
| `sentence.s013` | A uva é doce. |
| `sentence.s014` | A avó faz bolos. |
| `sentence.s015` | O cão ladra muito. |
| `sentence.s016` | O rato come queijo. |
| `sentence.s017` | O sol é amarelo. |
| `sentence.s018` | A tia toca viola. |
| `sentence.s019` | Eu como pão. |
| `sentence.s020` | O peixe nada bem. |
| `sentence.s021` | O avô usa boné. |
| `sentence.s022` | A mota faz barulho. |
| `sentence.s023` | O pai frita ovos. |
| `sentence.s024` | O urso come mel. |
| `sentence.s025` | A casa tem janelas. |
| `sentence.s026` | O macaco come banana. |
| `sentence.s027` | A Leonor vai para a escola. |
| `sentence.s028` | O autocarro chega à paragem. |
| `sentence.s029` | O elétrico sobe a rua. |
| `sentence.s030` | O comboio passa na ponte. |
| `sentence.s031` | A mãe compra laranjas no mercado. |
| `sentence.s032` | Eu adoro pastéis de nata. |
| `sentence.s033` | A avó rega as couves. |
| `sentence.s034` | O Vasco anda de bicicleta. |
| `sentence.s035` | A chuva molha a rua. |
| `sentence.s036` | O vento leva o chapéu. |
| `sentence.s037` | Eu lavo os dentes à noite. |
| `sentence.s038` | A Marta bebe sumo ao pequeno-almoço. |
| `sentence.s039` | A professora escreve no quadro. |
| `sentence.s040` | O Tomás pinta com tinta azul. |
| `sentence.s041` | O barco sai do porto cedo. |
| `sentence.s042` | O pássaro canta na árvore. |
| `sentence.s043` | Nós fazemos um castelo de areia. |
| `sentence.s044` | O caracol anda muito devagar. |
| `sentence.s045` | A Inês come bolachas ao lanche. |
| `sentence.s046` | O avô apanha maçãs no quintal. |
| `sentence.s047` | A minha cama é muito fofa. |
| `sentence.s048` | O coelho come uma cenoura. |
| `sentence.s049` | A ovelha dá lã branca. |
| `sentence.s050` | O relógio marca as horas. |
| `sentence.s051` | A minha mochila tem duas alças. |
| `sentence.s052` | O gelado derrete ao sol. |
| `sentence.s053` | As estrelas brilham no céu. |
| `sentence.s054` | O bombeiro apaga o fogo. |
| `sentence.s055` | A Marta toca tambor na festa. |
| `sentence.s056` | O Rui dorme com o peluche. |
| `sentence.s057` | A borboleta pousa na flor. |
| `sentence.s058` | O Duarte calça as galochas para saltar nas poças. |
| `sentence.s059` | O meu tio vai de metro para o trabalho. |
| `sentence.s060` | A avó assa castanhas no lume da lareira. |
| `sentence.s061` | O pescador lança a cana e espera com paciência. |
| `sentence.s062` | A lanterna ilumina o caminho quando está escuro. |
| `sentence.s063` | As crianças dançam na marcha com arcos e balões. |
| `sentence.s064` | O manjerico da avó cheira muito bem. |
| `sentence.s065` | A minhoca esconde-se debaixo da terra molhada. |
| `sentence.s066` | O cozinheiro usa um chapéu branco muito alto. |
| `sentence.s067` | A joaninha tem pintas pretas nas asas vermelhas. |
| `sentence.s068` | O carteiro deixa uma carta na nossa caixa. |
| `sentence.s069` | Hoje o Vasco fez anos e soprou as velas. |
| `sentence.s070` | A galinha chocou os ovos e nasceram cinco pintainhos. |
| `sentence.s071` | O Tomás escreve o nome com um lápis amarelo. |
| `sentence.s072` | A chave pequenina abre o portão do quintal. |
| `sentence.s073` | No outono, as folhas caem das árvores. |
| `sentence.s074` | O arco-íris aparece quando há sol e chuva. |
| `sentence.s075` | A Leonor guarda as moedas num mealheiro cor-de-rosa. |
| `sentence.s076` | A médica ouve o coração do Rui a bater. |
| `sentence.s077` | A abelha leva o pólen de flor em flor. |
| `sentence.s078` | A tartaruga esconde a cabeça dentro da carapaça. |
| `sentence.s079` | Ao domingo almoçamos todos em casa dos avós. |
| `sentence.s080` | O girassol vira a cabeça para o sol. |
| `sentence.s081` | A baleia é o maior animal do mar. |
| `sentence.s082` | A Inês leva o guarda-chuva porque vai chover. |

## Histórias

| Chave | Texto |
| --- | --- |
| `phrase.um-dia-na-praia` | Um dia na praia |
| `phrase.a-rita-vai-a-praia-9748` | A Rita vai à praia. |
| `phrase.ela-leva-o-balde-amarelo` | Ela leva o balde amarelo. |
| `phrase.a-onda-molha-o-pe-da-rita-d4fb` | A onda molha o pé da Rita. |
| `phrase.a-rita-ri-muito` | A Rita ri muito! |
| `phrase.para-onde-vai-a-rita` | Para onde vai a Rita? |
| `phrase.a-escola-9b5f` | À escola. |
| `phrase.a-praia-dc5d` | À praia. |
| `phrase.ao-mercado` | Ao mercado. |
| `phrase.o-que-leva-a-rita` | O que leva a Rita? |
| `phrase.o-balde-amarelo` | O balde amarelo. |
| `phrase.a-bola-azul` | A bola azul. |
| `phrase.o-livro-novo` | O livro novo. |
| `phrase.o-gato-farofias-9a7d` | O gato Farófias |
| `phrase.o-farofias-e-o-gato-da-avo-6fd8` | O Farófias é o gato da avó. |
| `phrase.ele-sobe-para-a-mesa` | Ele sobe para a mesa. |
| `phrase.o-gato-bebe-o-leite-todo` | O gato bebe o leite todo. |
| `phrase.depois-dorme-no-sofa-4cdf` | Depois dorme no sofá. |
| `phrase.de-quem-e-o-gato-dc79` | De quem é o gato? |
| `phrase.do-tio` | Do tio. |
| `phrase.do-rui` | Do Rui. |
| `phrase.da-avo-653f` | Da avó. |
| `phrase.onde-dorme-o-gato` | Onde dorme o gato? |
| `phrase.na-mesa` | Na mesa. |
| `phrase.no-sofa-48a0` | No sofá. |
| `phrase.na-rua` | Na rua. |
| `phrase.no-mercado` | No mercado |
| `phrase.o-tomas-vai-ao-mercado-f54a` | O Tomás vai ao mercado. |
| `phrase.a-mae-compra-peixe-e-uvas-c233` | A mãe compra peixe e uvas. |
| `phrase.o-tomas-leva-o-saco-28b6` | O Tomás leva o saco. |
| `phrase.no-fim-ele-come-uma-uva` | No fim, ele come uma uva. |
| `phrase.o-que-compra-a-mae-6119` | O que compra a mãe? |
| `phrase.peixe-e-uvas` | Peixe e uvas. |
| `phrase.bolo-e-pao-e223` | Bolo e pão. |
| `phrase.sopa-e-ovos` | Sopa e ovos. |
| `phrase.quem-leva-o-saco` | Quem leva o saco? |
| `phrase.a-avo-9dad` | A avó. |
| `phrase.o-cao-3afc` | O cão. |
| `phrase.o-tomas-9f2f` | O Tomás. |
| `phrase.a-vaca-malhada` | A vaca Malhada |
| `phrase.o-avo-ze-vive-na-aldeia-9963` | O avô Zé vive na aldeia. |
| `phrase.ele-tem-uma-vaca-a-malhada` | Ele tem uma vaca, a Malhada. |
| `phrase.a-ines-da-erva-a-vaca-6c23` | A Inês dá erva à vaca. |
| `phrase.a-vaca-diz-muuu-27a7` | A vaca diz: muuu! |
| `phrase.onde-vive-o-avo-ze-4373` | Onde vive o avô Zé? |
| `phrase.na-cidade` | Na cidade. |
| `phrase.na-aldeia` | Na aldeia. |
| `phrase.na-praia` | Na praia. |
| `phrase.o-que-da-a-ines-a-vaca-9448` | O que dá a Inês à vaca? |
| `phrase.pao-af10` | Pão. |
| `phrase.leite` | Leite. |
| `phrase.erva` | Erva. |
| `phrase.o-eletrico-amarelo-bf0b` | O elétrico amarelo |
| `phrase.o-duarte-e-a-avo-lurdes-apanham-o-eletrico-amare-b4b3` | O Duarte e a avó Lurdes apanham o elétrico amarelo. |
| `phrase.o-eletrico-sobe-a-rua-devagar-e-faz-tlim-tlim-bd6b` | O elétrico sobe a rua devagar e faz tlim, tlim! |
| `phrase.numa-janela-um-gato-ve-o-eletrico-passar-725a` | Numa janela, um gato vê o elétrico passar. |
| `phrase.o-duarte-diz-adeus-ao-gato-a-avo-ri-se-3a1d` | O Duarte diz adeus ao gato. A avó ri-se. |
| `phrase.no-cimo-da-colina-veem-o-rio-a-brilhar` | No cimo da colina, veem o rio a brilhar. |
| `phrase.de-que-cor-e-o-eletrico-3b69` | De que cor é o elétrico? |
| `phrase.verde` | Verde. |
| `phrase.amarelo` | Amarelo. |
| `phrase.azul` | Azul. |
| `phrase.a-quem-diz-adeus-o-duarte` | A quem diz adeus o Duarte? |
| `phrase.ao-gato` | Ao gato. |
| `phrase.ao-condutor` | Ao condutor. |
| `phrase.ao-cao-ce8f` | Ao cão. |
| `phrase.o-que-veem-no-cimo-da-colina` | O que veem no cimo da colina? |
| `phrase.uma-ponte` | Uma ponte. |
| `phrase.a-escola` | A escola. |
| `phrase.o-rio` | O rio. |
| `phrase.a-festa-do-bairro` | A festa do bairro |
| `phrase.hoje-ha-festa-no-bairro-a-rua-tem-arcos-e-baloes-70dd` | Hoje há festa no bairro. A rua tem arcos e balões. |
| `phrase.a-ines-leva-um-manjerico-a-avo-ace9` | A Inês leva um manjerico à avó. |
| `phrase.o-pai-assa-sardinhas-e-o-fumo-sobe-no-ar` | O pai assa sardinhas e o fumo sobe no ar. |
| `phrase.o-cao-pinhao-quer-uma-sardinha-e-abana-a-cauda-36bb` | O cão Pinhão quer uma sardinha e abana a cauda. |
| `phrase.a-noite-todos-dancam-na-rua-ate-tarde-9291` | À noite, todos dançam na rua até tarde. |
| `phrase.o-que-leva-a-ines-a-avo-dcb0` | O que leva a Inês à avó? |
| `phrase.um-balao-b827` | Um balão. |
| `phrase.um-bolo` | Um bolo. |
| `phrase.um-manjerico` | Um manjerico. |
| `phrase.quem-assa-as-sardinhas` | Quem assa as sardinhas? |
| `phrase.o-pai` | O pai. |
| `phrase.o-pinhao-592c` | O Pinhão. |
| `phrase.o-que-fazem-todos-a-noite-f346` | O que fazem todos à noite? |
| `phrase.dancam-6556` | Dançam. |
| `phrase.dormem` | Dormem. |
| `phrase.pintam` | Pintam. |
| `phrase.um-dia-de-chuva` | Um dia de chuva |
| `phrase.hoje-chove-muito-o-tomas-nao-pode-ir-ao-parque-5342` | Hoje chove muito. O Tomás não pode ir ao parque. |
| `phrase.a-mae-tem-uma-ideia-fazer-uma-tenda-na-sala-acb8` | A mãe tem uma ideia: fazer uma tenda na sala. |
| `phrase.com-duas-cadeiras-e-um-lencol-a-tenda-fica-pront-48aa` | Com duas cadeiras e um lençol, a tenda fica pronta. |
| `phrase.la-dentro-o-tomas-le-um-livro-a-luz-da-lanterna-3996` | Lá dentro, o Tomás lê um livro à luz da lanterna. |
| `phrase.a-chuva-cai-la-fora-mas-na-tenda-esta-quentinho-df17` | A chuva cai lá fora, mas na tenda está quentinho. |
| `phrase.porque-nao-vai-o-tomas-ao-parque-540b` | Porque não vai o Tomás ao parque? |
| `phrase.porque-chove-muito` | Porque chove muito. |
| `phrase.porque-esta-doente-2a36` | Porque está doente. |
| `phrase.porque-e-de-noite-0069` | Porque é de noite. |
| `phrase.onde-fazem-a-tenda` | Onde fazem a tenda? |
| `phrase.no-quintal` | No quintal. |
| `phrase.na-sala` | Na sala. |
| `phrase.o-que-faz-o-tomas-dentro-da-tenda-cf1a` | O que faz o Tomás dentro da tenda? |
| `phrase.dorme` | Dorme. |
| `phrase.le-um-livro-a486` | Lê um livro. |
| `phrase.come-sopa` | Come sopa. |
| `phrase.a-horta-da-escola` | A horta da escola |
| `phrase.a-turma-da-leonor-tem-uma-horta-na-escola` | A turma da Leonor tem uma horta na escola. |
| `phrase.cada-menino-poe-uma-semente-na-terra-e-rega-a-805a` | Cada menino põe uma semente na terra e rega-a. |
| `phrase.passam-muitos-dias-a-leonor-espera-e-espera` | Passam muitos dias. A Leonor espera e espera. |
| `phrase.um-dia-ela-puxa-uma-folha-verde-com-forca-d1ab` | Um dia, ela puxa uma folha verde com força. |
| `phrase.sai-uma-cenoura-enorme-a-turma-bate-palmas` | Sai uma cenoura enorme! A turma bate palmas. |
| `phrase.onde-fica-a-horta` | Onde fica a horta? |
| `phrase.na-escola` | Na escola. |
| `phrase.em-casa-da-avo-0f99` | Em casa da avó. |
| `phrase.o-que-poe-cada-menino-na-terra-b6b7` | O que põe cada menino na terra? |
| `phrase.uma-semente` | Uma semente. |
| `phrase.uma-pedra` | Uma pedra. |
| `phrase.uma-flor` | Uma flor. |
| `phrase.o-que-sai-da-terra` | O que sai da terra? |
| `phrase.uma-batata` | Uma batata. |
| `phrase.uma-minhoca` | Uma minhoca. |
| `phrase.uma-cenoura` | Uma cenoura. |
| `phrase.as-cerejas-da-aldeia` | As cerejas da aldeia |
| `phrase.nas-ferias-a-rita-e-o-duarte-vao-para-a-aldeia-d-0cea` | Nas férias, a Rita e o Duarte vão para a aldeia dos avós. A casa é de pedra e tem um quintal grande. |
| `phrase.no-quintal-ha-uma-cerejeira-carregada-de-cerejas-edad` | No quintal há uma cerejeira carregada de cerejas vermelhas. O avô Zé encosta a escada ao tronco. |
| `phrase.a-rita-sobe-e-enche-um-cesto-o-duarte-fica-ca-em-e631` | A Rita sobe e enche um cesto. O Duarte fica cá em baixo e come mais cerejas do que apanha. |
| `phrase.a-avo-lurdes-aparece-a-janela-quem-e-que-tem-a-b-70a6` | A avó Lurdes aparece à janela. «Quem é que tem a boca tão vermelha?», pergunta ela a rir. |
| `phrase.o-duarte-tapa-a-boca-com-as-maos-mas-as-maos-tam-ffa9` | O Duarte tapa a boca com as mãos. Mas as mãos também estão vermelhas! |
| `phrase.ao-lanche-a-avo-faz-um-bolo-de-cereja-sentam-se--220b` | Ao lanche, a avó faz um bolo de cereja. Sentam-se todos à sombra da cerejeira, e o Duarte ainda come duas fatias. |
| `phrase.o-que-ha-no-quintal-dos-avos-a4d5` | O que há no quintal dos avós? |
| `phrase.uma-laranjeira` | Uma laranjeira. |
| `phrase.uma-cerejeira` | Uma cerejeira. |
| `phrase.um-castanheiro` | Um castanheiro. |
| `phrase.quem-sobe-e-enche-o-cesto` | Quem sobe e enche o cesto? |
| `phrase.a-rita` | A Rita. |
| `phrase.o-duarte` | O Duarte. |
| `phrase.a-avo-lurdes-1778` | A avó Lurdes. |
| `phrase.o-que-faz-a-avo-ao-lanche-72ea` | O que faz a avó ao lanche? |
| `phrase.uma-sopa` | Uma sopa. |
| `phrase.um-sumo` | Um sumo. |
| `phrase.um-bolo-de-cereja` | Um bolo de cereja. |
| `phrase.o-barco-do-tio-vasco` | O barco do tio Vasco |
| `phrase.o-tio-vasco-e-pescador-e-tem-um-barco-azul-chama-3f70` | O tio Vasco é pescador e tem um barco azul chamado Gaivota. Hoje a Inês vai com ele ver o porto. |
| `phrase.de-manha-cedo-os-barcos-chegam-do-mar-vem-cheios-2204` | De manhã cedo, os barcos chegam do mar. Vêm cheios de sardinhas e carapaus a brilhar. |
| `phrase.uma-gaivota-atrevida-pousa-no-barco-num-instante-2800` | Uma gaivota atrevida pousa no barco. Num instante, rouba uma sardinha e foge a voar. |
| `phrase.volta-ca-sua-gulosa-grita-o-tio-vasco-a-ines-ri--f567` | «Volta cá, sua gulosa!», grita o tio Vasco. A Inês ri-se tanto que quase deixa cair o chapéu. |
| `phrase.o-tio-ensina-a-ines-a-dar-um-no-de-marinheiro-a--d3cb` | O tio ensina a Inês a dar um nó de marinheiro. À terceira tentativa, o nó fica perfeito. |
| `phrase.ao-almoco-comem-peixe-grelhado-com-batatas-a-gai-83e5` | Ao almoço comem peixe grelhado com batatas. A gaivota fica no telhado a olhar, à espera de mais uma sardinha. |
| `phrase.como-se-chama-o-barco-do-tio-vasco` | Como se chama o barco do tio Vasco? |
| `phrase.sardinha` | Sardinha. |
| `phrase.estrela` | Estrela. |
| `phrase.gaivota` | Gaivota. |
| `phrase.o-que-rouba-a-gaivota` | O que rouba a gaivota? |
| `phrase.uma-sardinha` | Uma sardinha. |
| `phrase.um-chapeu-60a0` | Um chapéu. |
| `phrase.o-que-ensina-o-tio-a-ines-3eaf` | O que ensina o tio à Inês? |
| `phrase.a-nadar` | A nadar. |
| `phrase.a-dar-um-no-de-marinheiro-3148` | A dar um nó de marinheiro. |
| `phrase.a-grelhar-peixe` | A grelhar peixe. |
| `phrase.o-ninho-das-cegonhas` | O ninho das cegonhas |
| `phrase.a-caminho-da-quinta-do-avo-o-tomas-ve-um-ninho-e-25b8` | A caminho da quinta do avô, o Tomás vê um ninho enorme no cimo de um poste. É um ninho de cegonhas. |
| `phrase.o-avo-encosta-a-carrinha-a-berma-para-ele-ver-me-535a` | O avô encosta a carrinha à berma para ele ver melhor. Lá em cima estão duas cegonhas brancas, de bico vermelho. |
| `phrase.de-repente-aparece-uma-cabecinha-no-meio-dos-ram-a5ae` | De repente, aparece uma cabecinha no meio dos ramos. Depois outra, e mais outra. São três crias! |
| `phrase.a-mae-cegonha-chega-com-comida-no-bico-as-crias--436c` | A mãe cegonha chega com comida no bico. As crias abrem logo o bico, todas ao mesmo tempo. |
| `phrase.parecem-o-tomas-a-hora-do-jantar-diz-o-avo-o-tom-6616` | «Parecem o Tomás à hora do jantar», diz o avô. O Tomás faz uma careta e os dois riem-se. |
| `phrase.as-cegonhas-batem-o-bico-taca-taca-taca-o-tomas--f035` | As cegonhas batem o bico: taca, taca, taca. O Tomás acena-lhes da janela e promete voltar no domingo. |
| `phrase.onde-esta-o-ninho-das-cegonhas-b827` | Onde está o ninho das cegonhas? |
| `phrase.numa-arvore-5844` | Numa árvore. |
| `phrase.no-cimo-de-um-poste` | No cimo de um poste. |
| `phrase.no-telhado-da-escola` | No telhado da escola. |
| `phrase.quantas-crias-ha-no-ninho-8ec0` | Quantas crias há no ninho? |
| `phrase.tres-945b` | Três. |
| `phrase.duas` | Duas. |
| `phrase.cinco` | Cinco. |
| `phrase.o-que-traz-a-mae-cegonha-no-bico-f019` | O que traz a mãe cegonha no bico? |
| `phrase.um-ramo` | Um ramo. |
| `phrase.comida` | Comida. |
| `phrase.o-magusto-da-escola` | O magusto da escola |
| `phrase.em-novembro-no-dia-de-sao-martinho-a-escola-do-r-c8d5` | Em novembro, no dia de São Martinho, a escola do Rui faz um magusto. Cada menino leva um saquinho de castanhas. |
| `phrase.no-recreio-o-senhor-antonio-acende-a-fogueira-as-d929` | No recreio, o senhor António acende a fogueira. As castanhas estalam no lume: pum, pum! |
| `phrase.a-professora-da-um-cartucho-de-papel-a-cada-um-a-f417` | A professora dá um cartucho de papel a cada um. As castanhas estão tão quentes que o Rui as passa de uma mão para a outra. |
| `phrase.depois-vem-a-parte-mais-divertida-com-as-cinzas--e2d8` | Depois vem a parte mais divertida. Com as cinzas frias, os amigos pintam bigodes pretos uns aos outros. |
| `phrase.a-marta-fica-com-um-bigode-enorme-ate-a-professo-5091` | A Marta fica com um bigode enorme. Até a professora fica com o nariz todo preto! |
| `phrase.ao-fim-da-tarde-o-rui-chega-a-casa-de-bigode-e-a-52b4` | Ao fim da tarde, o Rui chega a casa de bigode e a cheirar a fumo. «Foi o melhor dia de escola!», diz ele à mãe. |
| `phrase.o-que-leva-cada-menino-para-o-magusto` | O que leva cada menino para o magusto? |
| `phrase.castanhas` | Castanhas. |
| `phrase.laranjas` | Laranjas. |
| `phrase.bolachas` | Bolachas. |
| `phrase.quem-acende-a-fogueira` | Quem acende a fogueira? |
| `phrase.a-professora` | A professora. |
| `phrase.o-rui` | O Rui. |
| `phrase.o-senhor-antonio-b652` | O senhor António. |
| `phrase.com-que-pintam-os-bigodes` | Com que pintam os bigodes? |
| `phrase.com-tinta` | Com tinta. |
| `phrase.com-as-cinzas-frias` | Com as cinzas frias. |
| `phrase.com-lapis-7fc8` | Com lápis. |

## Instruções e incentivos

| Chave | Texto |
| --- | --- |
| `phrase.junta-tudo-e-conta` | Junta tudo e conta. |
| `phrase.qual-e-o-relogio-que-marca-esta-hora-f3e0` | Qual é o relógio que marca esta hora? |
| `phrase.o-ponteiro-pequeno-mostra-as-horas-o-grande-most-9347` | O ponteiro pequeno mostra as horas. O grande mostra os minutos. |
| `phrase.que-horas-sao-ccba` | Que horas são? |
| `phrase.qual-e-a-letra-pequena-3129` | Qual é a letra pequena? |
| `phrase.qual-e-a-letra-grande-b857` | Qual é a letra grande? |
| `phrase.junta-cada-letra-grande-a-sua-letra-pequena-58ac` | Junta cada letra grande à sua letra pequena. |
| `phrase.toca-numa-letra-grande-e-depois-na-pequena-igual` | Toca numa letra grande e depois na pequena igual. |
| `phrase.comeca-na-bolinha-e-segue-a-seta-4da6` | Começa na bolinha e segue a seta. |
| `phrase.quanto-dinheiro-esta-aqui-e15e` | Quanto dinheiro está aqui? |
| `phrase.comeca-pela-moeda-que-vale-mais-8bf3` | Começa pela moeda que vale mais. |
| `phrase.toca-nas-moedas-ate-chegares-ao-preco-2256` | Toca nas moedas até chegares ao preço. |
| `phrase.conta-grupo-a-grupo` | Conta grupo a grupo. |
| `phrase.qual-e-o-numero-maior-488a` | Qual é o número maior? |
| `phrase.onde-ha-menos-56ea` | Onde há menos? |
| `phrase.onde-ha-mais-b4b4` | Onde há mais? |
| `phrase.qual-e-o-numero-mais-pequeno-7edf` | Qual é o número mais pequeno? |
| `phrase.quantos-sao-bc8f` | Quantos são? |
| `phrase.conta-devagar-um-de-cada-vez` | Conta devagar, um de cada vez. |
| `phrase.poe-os-numeros-do-mais-pequeno-para-o-maior-864a` | Põe os números do mais pequeno para o maior. |
| `phrase.comeca-pelo-numero-mais-pequeno-230f` | Começa pelo número mais pequeno. |
| `phrase.junta-dois-a-dois-sobra-algum` | Junta dois a dois. Sobra algum? |
| `phrase.que-numero-falta-9fd1` | Que número falta? |
| `phrase.conta-desde-o-primeiro-numero-bedd` | Conta desde o primeiro número. |
| `phrase.que-numero-e-este-1fa4` | Que número é este? |
| `phrase.cada-barra-vale-dez-cada-cubo-vale-um` | Cada barra vale dez. Cada cubo vale um. |
| `phrase.repara-no-que-se-repete` | Repara no que se repete. |
| `phrase.o-que-vem-a-seguir` | O que vem a seguir? |
| `phrase.ouve-o-problema-e-responde` | Ouve o problema e responde. |
| `phrase.ouve-outra-vez-com-atencao-574c` | Ouve outra vez, com atenção. |
| `phrase.que-palavra-falta` | Que palavra falta? |
| `phrase.le-a-frase-com-cada-palavra-qual-faz-sentido-443e` | Lê a frase com cada palavra. Qual faz sentido? |
| `phrase.ouve-a-frase-e-poe-as-palavras-por-ordem-7fec` | Ouve a frase e põe as palavras por ordem. |
| `phrase.le-a-frase-qual-e-a-imagem-969f` | Lê a frase. Qual é a imagem? |
| `phrase.ouve-a-frase` | Ouve a frase. |
| `phrase.poe-as-palavras-por-ordem-5bc4` | Põe as palavras por ordem. |
| `phrase.que-frase-combina-com-a-imagem` | Que frase combina com a imagem? |
| `phrase.como-se-chama-esta-figura` | Como se chama esta figura? |
| `phrase.quantos-lados-tem-esta-figura` | Quantos lados tem esta figura? |
| `phrase.conta-os-lados-com-o-dedo` | Conta os lados com o dedo. |
| `phrase.lembra-te-da-historia-2c31` | Lembra-te da história. |
| `phrase.tira-e-conta-o-que-fica` | Tira e conta o que fica. |
| `phrase.junta-as-letras-como-se-le-bcaa` | Junta as letras. Como se lê? |
| `phrase.novo` | Novo |
| `phrase.ja-esta-2fb9` | Já está |
| `phrase.continuar` | Continuar |
| `phrase.ja-brincaste-muito-hoje-ate-amanha-78f3` | Já brincaste muito hoje. Até amanhã! |
| `phrase.ouvir` | Ouvir |
| `phrase.ganhaste-um-autocolante` | Ganhaste um autocolante! |
| `phrase.seguinte` | Seguinte |
| `phrase.a-tua-alcunha` | A tua alcunha |
| `phrase.escolhe-o-teu-boneco` | Escolhe o teu boneco |
| `phrase.leio-eu` | Leio eu |
| `phrase.le-para-mim-9e71` | Lê para mim |
| `phrase.por-hoje-esta-feito-ate-amanha-feb8` | Por hoje está feito. Até amanhã! |
| `phrase.comecar-0dec` | Começar |
| `phrase.caderneta` | Caderneta |
| `phrase.toca-numa-palavra-se-precisares-de-ajuda` | Toca numa palavra se precisares de ajuda. |
| `phrase.quem-vai-brincar` | Quem vai brincar? |
| `phrase.ainda-falta-um-bocadinho-para-abrires-este-passo` | Ainda falta um bocadinho para abrires este passo. |
| `phrase.par` | par |
| `phrase.impar-3fa3` | ímpar |
| `phrase.le-a-palavra-qual-e-a-imagem-d38b` | Lê a palavra. Qual é a imagem? |
| `phrase.muito-bem` | Muito bem! |
| `phrase.boa` | Boa! |
| `phrase.isso-mesmo` | Isso mesmo! |
| `phrase.fantastico-b211` | Fantástico! |
| `phrase.que-bem` | Que bem! |
| `phrase.acertaste` | Acertaste! |
| `phrase.excelente` | Excelente! |
| `phrase.bravo` | Bravo! |
| `phrase.quase-tenta-outra-vez` | Quase! Tenta outra vez. |
| `phrase.nao-faz-mal-tenta-de-novo-61bc` | Não faz mal. Tenta de novo. |
| `phrase.olha-com-atencao-e-tenta-outra-vez-d4de` | Olha com atenção e tenta outra vez. |
| `phrase.estas-quase-la-d03c` | Estás quase lá! |
| `phrase.ve-como-e-74a4` | Vê como é. |
| `phrase.olha-e-assim-8b30` | Olha, é assim. |
| `phrase.eu-mostro-te` | Eu mostro-te. |
| `phrase.ola-vamos-brincar-com-as-letras-7f51` | Olá! Vamos brincar com as letras? |
| `phrase.que-bom-ver-te-vamos-aprender` | Que bom ver-te! Vamos aprender? |
| `phrase.ola-estou-pronto-e-tu-4682` | Olá! Estou pronto. E tu? |
| `phrase.trabalhaste-muito-bem-ate-amanha-f475` | Trabalhaste muito bem. Até amanhã! |
| `phrase.que-bela-sessao-agora-vai-brincar-ate-amanha-3da4` | Que bela sessão! Agora vai brincar. Até amanhã! |

## Problemas

| Chave | Texto |
| --- | --- |
| `phrase.a-ines-tem-3-macas-o-avo-da-lhe-mais-2-quantas-m-8be5` | A Inês tem 3 maçãs. O avô dá-lhe mais 2. Quantas maçãs tem agora a Inês? |
| `phrase.o-rui-tem-5-berlindes-perde-2-no-recreio-com-qua-455a` | O Rui tem 5 berlindes. Perde 2 no recreio. Com quantos berlindes fica o Rui? |
| `phrase.no-lago-nadam-4-patos-chegam-mais-3-quantos-pato-6de0` | No lago nadam 4 patos. Chegam mais 3. Quantos patos há agora no lago? |
| `phrase.a-avo-fez-6-bolachas-o-tomas-comeu-1-quantas-bol-297c` | A avó fez 6 bolachas. O Tomás comeu 1. Quantas bolachas sobram? |
| `phrase.a-rita-tem-2-lapis-azuis-e-2-lapis-vermelhos-qua-f6d6` | A Rita tem 2 lápis azuis e 2 lápis vermelhos. Quantos lápis tem ao todo? |
| `phrase.na-arvore-estao-8-passaros-voam-3-quantos-passar-14b8` | Na árvore estão 8 pássaros. Voam 3. Quantos pássaros ficam na árvore? |
| `phrase.o-duarte-tem-4-cromos-o-primo-da-lhe-mais-4-quan-b7c1` | O Duarte tem 4 cromos. O primo dá-lhe mais 4. Quantos cromos tem agora o Duarte? |
| `phrase.num-prato-ha-7-rebucados-a-marta-come-2-quantos--6c77` | Num prato há 7 rebuçados. A Marta come 2. Quantos rebuçados ficam no prato? |
| `phrase.a-leonor-apanhou-6-conchas-de-manha-e-3-a-tarde--f1c9` | A Leonor apanhou 6 conchas de manhã e 3 à tarde. Quantas conchas apanhou ao todo? |
| `phrase.no-autocarro-vao-9-pessoas-saem-4-na-paragem-qua-f025` | No autocarro vão 9 pessoas. Saem 4 na paragem. Quantas pessoas ficam no autocarro? |
| `phrase.o-pai-comprou-5-laranjas-e-5-peras-quantas-pecas-8d8a` | O pai comprou 5 laranjas e 5 peras. Quantas peças de fruta comprou? |
| `phrase.ha-10-baloes-na-festa-rebentam-3-quantos-baloes--942b` | Há 10 balões na festa. Rebentam 3. Quantos balões sobram? |
| `phrase.a-ines-tem-8-cromos-ganha-mais-7-no-recreio-quan-40f3` | A Inês tem 8 cromos. Ganha mais 7 no recreio. Quantos cromos tem agora? |
| `phrase.no-autocarro-vao-12-passageiros-na-paragem-entra-4f7f` | No autocarro vão 12 passageiros. Na paragem entram mais 6. Quantos passageiros vão agora no autocarro? |
| `phrase.o-avo-ze-assou-15-sardinhas-a-familia-comeu-9-qu-5d53` | O avô Zé assou 15 sardinhas. A família comeu 9. Quantas sardinhas sobraram? |
| `phrase.a-pastelaria-tinha-20-pasteis-de-nata-vendeu-8-d-6c7d` | A pastelaria tinha 20 pastéis de nata. Vendeu 8 de manhã. Quantos pastéis de nata ficaram? |
| `phrase.o-tomas-tem-9-berlindes-e-o-vasco-tem-9-berlinde-9025` | O Tomás tem 9 berlindes e o Vasco tem 9 berlindes. Quantos berlindes têm os dois juntos? |
| `phrase.na-turma-ha-11-meninas-e-8-meninos-quantos-aluno-4f14` | Na turma há 11 meninas e 8 meninos. Quantos alunos há na turma? |
| `phrase.a-leonor-tinha-14-rebucados-deu-5-a-irma-com-qua-5d9f` | A Leonor tinha 14 rebuçados. Deu 5 à irmã. Com quantos rebuçados ficou? |
| `phrase.um-caderno-custa-3-euros-e-um-estojo-custa-6-eur-9284` | Um caderno custa 3 euros e um estojo custa 6 euros. Quantos euros custam os dois juntos? |
| `phrase.o-duarte-tinha-20-euros-no-mealheiro-gastou-7-eu-2eff` | O Duarte tinha 20 euros no mealheiro. Gastou 7 euros num livro. Com quantos euros ficou? |
| `phrase.a-avo-lurdes-apanhou-13-laranjas-usou-4-para-faz-752d` | A avó Lurdes apanhou 13 laranjas. Usou 4 para fazer sumo. Quantas laranjas sobraram? |
| `phrase.no-galinheiro-ha-7-galinhas-castanhas-e-6-galinh-9e6d` | No galinheiro há 7 galinhas castanhas e 6 galinhas brancas. Quantas galinhas há ao todo? |
| `phrase.no-eletrico-vao-17-pessoas-saem-8-na-paragem-seg-aaaa` | No elétrico vão 17 pessoas. Saem 8 na paragem seguinte. Quantas pessoas ficam no elétrico? |
| `phrase.a-marta-tem-30-cromos-e-a-rita-tem-40-cromos-qua-4fd3` | A Marta tem 30 cromos e a Rita tem 40 cromos. Quantos cromos têm as duas juntas? |
| `phrase.a-biblioteca-da-escola-tem-50-livros-novos-a-tur-7c07` | A biblioteca da escola tem 50 livros novos. A turma do Rui levou 20 para a sala. Quantos livros novos ficaram na biblioteca? |
| `phrase.um-rebucado-custa-20-centimos-e-uma-pastilha-cus-e037` | Um rebuçado custa 20 cêntimos e uma pastilha custa 30 cêntimos. Quantos cêntimos custam os dois juntos? |
| `phrase.o-vasco-tinha-100-centimos-comprou-um-bolo-por-6-2c23` | O Vasco tinha 100 cêntimos. Comprou um bolo por 60 cêntimos. Quantos cêntimos lhe sobraram? |
| `phrase.no-comboio-vao-45-passageiros-na-estacao-entram--1c23` | No comboio vão 45 passageiros. Na estação entram mais 10. Quantos passageiros vão agora no comboio? |
| `phrase.o-pescador-apanhou-80-sardinhas-vendeu-50-no-mer-761f` | O pescador apanhou 80 sardinhas. Vendeu 50 no mercado. Quantas sardinhas lhe sobraram? |
| `phrase.a-ines-tem-3-sacos-cada-saco-tem-5-berlindes-qua-007b` | A Inês tem 3 sacos. Cada saco tem 5 berlindes. Quantos berlindes tem a Inês ao todo? |
| `phrase.ha-4-mesas-na-sala-em-cada-mesa-sentam-se-2-meni-41f8` | Há 4 mesas na sala. Em cada mesa sentam-se 2 meninos. Quantos meninos estão sentados? |
| `phrase.a-avo-comprou-2-caixas-de-pasteis-de-nata-cada-c-a795` | A avó comprou 2 caixas de pastéis de nata. Cada caixa tem 6 pastéis. Quantos pastéis comprou a avó? |
| `phrase.um-cromo-custa-10-centimos-o-tomas-compra-7-crom-415b` | Um cromo custa 10 cêntimos. O Tomás compra 7 cromos. Quantos cêntimos paga o Tomás? |
| `phrase.um-carro-tem-4-rodas-quantas-rodas-tem-5-carros-480d` | Um carro tem 4 rodas. Quantas rodas têm 5 carros? |
| `phrase.na-horta-ha-3-filas-de-couves-cada-fila-tem-8-co-5ee6` | Na horta há 3 filas de couves. Cada fila tem 8 couves. Quantas couves há na horta? |

Total: 1422 gravações.

<div align="center">
  <a href="https://github.com/linkproxy-net/linkproxy">
    <img src="images/logo.png" alt="LinkProxy Logo" width="128" height="128" />
  </a>

  <h1>LinkProxy</h1>

  <p>
    <strong>浼佷笟绾ч珮鎬ц兘澶氬竵绉?Stratum / EthProxy 缃戠粶鍒嗘祦涓庡姞瀵嗕腑杞湇鍔?/strong>
  </p>

  <p>
    涓囧彴楂樺苟鍙?路 闆舵紡鎶ヨ浆鍙?路 姣绾ч槻鎶?路 娣锋穯鍔犲瘑涓浆 路 娣卞害纭欢鍏煎 (BTC / LTC / KAS / ETC / PRL / QTC)
  </p>

  <p align="center">
    <strong>绠€浣撲腑鏂?/strong>
    路
    <a href="README_EN.md">English</a>
    路
    <a href="https://linkproxy-net.github.io/linkproxy/">鍦ㄧ嚎鎵嬪唽 (涓枃)</a>
    路
    <a href="https://linkproxy-net.github.io/linkproxy/#/en/">Online Manual (EN)</a>
    路
    <a href="https://linkproxy-net.github.io/gpu-overclock-database/">鈿?鏄惧崱瓒呴鏁版嵁搴?/a>
  </p>

  <p>
    <a href="https://github.com/linkproxy-net/linkproxy/releases/latest"><img src="https://img.shields.io/badge/Release-v2.2.159-blue.svg?style=flat-square" alt="Version"></a>
    <a href="https://linkproxy-net.github.io/linkproxy/"><img src="https://img.shields.io/badge/Docs-%E5%AE%98%E6%96%B9%E5%9C%A8%E7%BA%BF%E6%89%8B%E5%86%8C-brightgreen.svg?style=flat-square" alt="Docs"></a>
    <img src="https://img.shields.io/badge/Protocol-Stratum%20%7C%20EthProxy-success.svg?style=flat-square" alt="Protocol">
    <img src="https://img.shields.io/badge/Platform-Linux%20%7C%20Windows-lightgrey.svg?style=flat-square" alt="Platform">
    <img src="https://img.shields.io/badge/License-MIT-orange.svg?style=flat-square" alt="License">
    <a href="README_EN.md"><img src="https://img.shields.io/badge/Language-English-blue?style=flat-square" alt="English"></a>
  </p>
</div>

---

## 馃殌 绯荤粺鏋舵瀯涓庢牳蹇冪壒鎬?
LinkProxy 閽堝 BTC銆丩TC銆並aspa銆丒TC銆丳RL銆丵TC 绛変富娴?ASIC 绠楀姏鑺墖涓?GPU/CPU 璁＄畻闆嗙兢寮€鍙戯紝娣卞害瀵归綈搴曞眰 Stratum 鍗忚浼氳瘽鐢熷懡鍛ㄦ湡涓庣‖浠剁姸鎬佹満锛屾彁渚涢珮骞跺彂缃戝叧鏈嶅姟銆佸姩鎬侀毦搴﹁嚜閫傚簲銆侀浂绠楀姏鎹熷け骞虫粦鍒嗘祦涓?Web 鍙鍖栫鐞嗐€?
<div align="center">
  <img src="images/architecture.svg" alt="LinkProxy Architecture" width="100%"/>
</div>

### 鏍稿績浼樺娍

- **涓ユ牸 1:1 Stratum 浼氳瘽绾緥**锛氭嫆缁濈矖鏆寸殑澶氱熆鏈哄鐢ㄤ笂娓歌繛鎺ワ紝褰诲簳鏉滅粷 Extranonce 纰版挒銆佽姱鐗囧瘎瀛樺櫒婧㈠嚭涓庣熆姹犳嫆缁濈巼婵€澧炪€?- **骞虫粦鍒囨睜鏃犳劅鍒嗘祦**锛氬熀浜庨€嗗悜瀵归綈鐨勬爣鍑?10ms 姝ヨ繘鍚屾鏈哄埗锛岀熆鏈哄湪鍒嗘祦鍒囨崲鏈熼棿 **0 绠楀姏鎶栧姩銆? 鑺墖閲嶅惎銆? 鍋囨**銆?- **O(1) 棰勫垽寮忛噸澶嶄唤棰濇嫤鎴?*锛氶泦鎴愭粦鍔ㄧ獥鍙ｅ幓閲嶈繃婊ゅ紩鎿庯紝鍦ㄦ湰鍦版绉掔骇鎴幏骞惰繃婊ゆ棤鏁?閲嶅浠介锛屼繚鎶ょ熆鏈哄厤閬熆姹犳媺榛戙€?- **鍏嶉厤缃姞瀵嗕腑杞毀閬?*锛氳嚜甯﹀叏鏅洃鎺х殑鍙屽悜鎺у埗淇￠亾涓庨暱杩炴帴绠＄悊寮曟搸锛屾敮鎸佸鎴风涓€閿繙绋嬬儹閲嶅惎涓庡姞瀵嗘暟鎹閬撶┛瓒娿€?- **3 鍒嗛挓浼橀泤绂荤嚎闃叉姈**锛氱熆姹犵灛鏂垨缃戠粶娉㈠姩鏃讹紝3 鍒嗛挓鍐呴噸杩炴棤缂濊縼绉荤疮绉湁鏁堜唤棰濅笌鍘嗗彶鎶樼嚎鍥撅紝鏉滅粷鍍靛案鐭挎満涓庨绻佽鎶ヨ銆?- **绔彛鍙傛暟涓€閿繁搴﹀厠闅?*锛氱鐞嗗悗鍙版敮鎸佺幇鏈夌鍙ｅ弬鏁颁竴閿繁鎷疯礉锛屾棤闇€閲嶅濉啓鐩爣鐭挎睜銆佸鐢ㄧ熆姹犱笌楂樼骇鍙傛暟锛岀绾ф淳鐢熸柊绔彛銆?- **澶у鎴峰厤鎶芥按鐧藉悕鍗?*锛氭敮鎸佺簿纭嚦瀛愯处鎴?閽卞寘鐨?O(1) 鍏嶆娊鐧藉悕鍗曞垎娴併€?
### 馃挕 涓轰粈涔堥€夋嫨 LinkProxy锛燂紙瀵规爣浼犵粺浠ｇ悊锛?
閽堝浼犵粺鐭挎満涓浆杞欢鍦ㄥ疄鏈鸿繍缁翠腑鐨勫巻鍙茬‖浼わ紝LinkProxy 杩涜浜嗗簳灞傞噸鏋勶細

| 瀵规瘮缁村害 | 浼犵粺涓浆杞欢 (minerProxy / 鏃╂湡浠ｇ悊) | LinkProxy 浼佷笟绾х綉鍏?|
| :--- | :--- | :--- |
| **浼氳瘽澶嶇敤** | 寮鸿灏嗗鍙扮熆鏈哄鐢ㄤ笂娓?Stratum 浼氳瘽锛屾槗瀵艰嚧 Extranonce 纰版挒涓庢嫆缁濈巼椋欏崌 | **涓ユ牸 1:1 Stratum 鐙珛浼氳瘽**锛屾瘡鍙扮熆鏈虹姸鎬侀殧绂伙紝绗﹀悎椤剁骇鐭挎睜瑙勮寖 |
| **鍒囨睜涓庤姱鐗囩ǔ瀹氭€?* | 鍒囨睜鏃剁矖鏆存敞鍏?`clean_jobs`锛屽紩鍙戣殏铓?S19/S21 绠楀姏鏉垮浣嶄笌淇濇姢閲嶅惎 | **10ms 姝ヨ繘骞虫粦鍚屾**锛屽榻愮‖浠剁姸鎬佹満锛?*0 绠楀姏鎶栧姩銆? 鑺墖閲嶅惎** |
| **閲嶅浠介杩囨护** | 鏈湴鏃犻鍒わ紝鍘熸牱杞彂鑷崇熆姹狅紝鏄撳鑷寸熆姹犻鎺ф媺榛戞垨鏄剧ず鏃犳晥浠介 | **O(1) 婊戝姩绐楀彛鎷︽埅 (`RecentShareTracker`)**锛屾湰鍦版绉掔骇棰勫垽鍘婚噸 |
| **缃戠粶闂柇闃叉姈** | 鐭挎睜鎴栨湰鍦扮綉缁滅绾ф柇寮€鍗冲垽瀹氱绾垮苟閲嶇疆鏁版嵁锛屾帶鍒跺彴棰戠箒鎶ヨ | **3 鍒嗛挓浼橀泤绂荤嚎闃叉姈缂撳瓨**锛屾柇绾垮钩婊戦噸杩烇紝鏃犵紳淇濈暀绱Н浠介涓庢姌绾垮浘 |
| **璺ㄥ浗鎶楀共鎵?* | 闇€棰濆瀹夎绗笁鏂瑰鏉備唬鐞嗭紝閰嶇疆绻佺悙涓旀槗琚繍钀ュ晢璇嗗埆闃绘柇 | **鍐呯疆鍏嶉厤缃弻鍚戝姞瀵嗛毀閬?*锛屽崟鏂囦欢瀹㈡埛绔嵆寮€鍗崇敤锛屾姷鎶?QoS 骞叉壈 |
| **璐圭巼鍏紑閫忔槑** | 閮ㄥ垎鑰佺墝浠ｇ悊鏆楁墸闃舵鎶芥按楂樿揪 1%~3% | **鍏ㄧ綉缁熶竴 0.2% 鏋佷綆璐圭巼**锛屼釜浜哄厤璐癸紝100% 閫忔槑鍏紑 |
| **鏂扮畻娉曚笌鏂板竵鏀寔** | 浠呮敮鎸佷紶缁熻€佸竵锛屾柊甯佹棤娉曡В鏋愬垎娴佹垨绠楀姏鎶樻崯 | 鍘熺敓娣卞害鏀寔 **PRL (Pearlhash)**銆?*QTC (Quantus)**銆?*Kaspa** 绛夊叏绯荤畻娉?|

---

## 馃摎 娣卞害鎶€鏈枃妗ｄ笌杩愮淮鎵嬪唽

| 绔犺妭 | 鏂囨。璇存槑 | 閲嶇偣鍏虫敞鍐呭 |
| :--- | :--- | :--- |
| **[01. 蹇€熶笂鎵嬫寚鍗梋(docs/01_quickstart.md)** | 瀹夎閮ㄧ讲涓庡垵濮嬪寲 | 鎺ㄨ崘纭欢瑙勬牸銆丩inux/Windows 閮ㄧ讲銆侀粯璁ょ鐞嗗嚟鎹?|
| **[02. 楂樺苟鍙戠郴缁熻皟浼榏(docs/02_linux_tuning.md)** | 涓囧彴鐭挎満楂樺苟鍙戝弬鏁版墜鍐?| 瑙ｉ櫎鍙ユ焺闄愬埗 (1048576)銆乀CP 缃戠粶鏍堣皟浼樸€丅BR 鎷ュ鎺у埗 |
| **[03. 甯佺涓庣熆姹犵煩闃礭(docs/03_coins_and_pools.md)** | 15+ 绉嶄富娴佸竵绉嶅鎺ュ疄璺?| BTC/LTC/KAS/ETC/PRL/QTC 鎺ㄨ崘绔彛涓庝富澶囧鐏炬ā寮?|
| **[04. 瀹夊叏闃叉姢涓庣敓浜у姞鍥篯(docs/04_security_defense.md)** | 闃插尽鍔犲浐涓庡姞瀵嗛毀閬?| 鍚庡彴闃茬垎鐮淬€両P 鐧藉悕鍗曘€佸姞瀵嗕腑杞毀閬撱€佸ぇ瀹㈡埛鍏嶆娊鐧藉悕鍗?|
| **[05. 鏁呴殰鎺掓煡鎵嬪唽 (FAQ)](docs/05_faq_troubleshooting.md)** | 甯歌闂鑷涓庢帓鏌?| 杩炰笉涓婃帓鏌ャ€佹嫆缁濈巼鍋忛珮鍒嗘瀽銆佺鐞嗗憳瀵嗙爜閲嶇疆 |

> 馃摉 **瀹樻柟鍦ㄧ嚎瀹屾暣鎵嬪唽**锛歔https://linkproxy-net.github.io/linkproxy/](https://linkproxy-net.github.io/linkproxy/)

---

## 馃摝 鏋侀€熷畨瑁呬笌閮ㄧ讲

### 1. Linux 涓€閿畨瑁咃紙鎺ㄨ崘锛屾敮鎸?Ubuntu / Debian / CentOS / Rocky锛?
**鍥藉唴鏈嶅姟鍣ㄥ姞閫熷畨瑁咃紙鑷姩鎺㈡祴鏈€浼樿妭鐐癸級锛?*
```bash
curl -fsSL https://ghfast.top/https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo bash
```

**娴峰鏈嶅姟鍣?/ 瀹樻柟鐩磋繛锛?*
```bash
curl -fsSL https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo bash
```

瀹夎瀹屾垚鍚庯紝鍦ㄦ祻瑙堝櫒璁块棶鍚庡彴闈㈡澘锛?* **鎺у埗鍙板叆鍙?*锛歚http://鎮ㄧ殑鏈嶅姟鍣↖P:10010/ui/`
* **鍒濆璐﹀彿**锛歚admin`
* **鍒濆瀵嗙爜**锛歚admin`
* **缁堢蹇嵎鎸囦护**锛氫换鎰忕粓绔緭鍏?`linkproxy` 鍞ゅ嚭浜や簰寮忕鐞嗚彍鍗曘€?
### 2. International English Installation (Unified Installer)

```bash
curl -fsSL https://github.com/linkproxy-net/linkproxy/releases/latest/download/install.sh | sudo ML_LANG=en bash
```

### 3. Windows 64 浣嶈繍琛?
鍓嶅線 [Releases 椤甸潰](https://github.com/linkproxy-net/linkproxy/releases/latest) 涓嬭浇 `linkproxy-windows-amd64.zip`锛?1. 瑙ｅ帇鍚庡弻鍑?[windows/start.bat](windows/start.bat) 鍗冲彲鍓嶅彴鍚姩鎺у埗鍙般€?2. 鐢熶骇鐜寤鸿鍙抽敭绠＄悊鍛樻墽琛?[windows/install-service.bat](windows/install-service.bat)锛屼竴閿敞鍐屼负鍚庡彴闈欓粯寮€鏈鸿嚜鍚湇鍔°€?
---

## 馃洜锔?浠撳簱鐢熸€佷笌瀹炵敤宸ュ叿瀵艰埅

* **杩愮淮鑴氭湰搴?(`scripts/`)**锛?  * [scripts/sysctl-tune.sh](scripts/sysctl-tune.sh) 鈥斺€?涓€閿厤缃竾鍙扮熆鏈洪珮骞跺彂 Linux 鍐呮牳缃戠粶鏍堜笌 BBR 鎷ュ鎺у埗
  * [scripts/check-ports.sh](scripts/check-ports.sh) 鈥斺€?鏈湴涓庤繙绋嬬熆姹犵鍙ｈ繛閫氭€у強寤惰繜鑷
* **绯荤粺鏈嶅姟涓庤繍缁?(`linux/`)**锛?  * [linux/linkproxy.service](linux/linkproxy.service) 鈥斺€?鏍囧噯鐢熶骇绾?Systemd 鏈嶅姟鍗曞厓
  * [linux/update.sh](linux/update.sh) 鈥斺€?鐙珛骞虫粦鐑崌绾т笌澶辫触鑷姩鍥炴粴鑴氭湰
* **Windows 鏀寔濂椾欢 (`windows/`)**锛?  * [windows/start.bat](windows/start.bat) 鈥斺€?鍓嶅彴甯︽棩蹇楀惎鍔ㄨ剼鏈?  * [windows/install-service.bat](windows/install-service.bat) 鈥斺€?璁″垝浠诲姟鍚庡彴鑷惎瀹夎宸ュ叿
  * [windows/uninstall-service.bat](windows/uninstall-service.bat) 鈥斺€?鍚庡彴鏈嶅姟涓€閿嵏杞芥竻鐞?
---

## 鈿?鐭挎満纭欢涓庝富娴佸浐浠跺叏闈㈠吋瀹归獙璇?
LinkProxy 閽堝涓绘祦纭欢绠楀姏鏉跨姸鎬佹満涓庣涓夋柟瓒呴/闄嶉鍥轰欢杩涜浜嗛珮寮哄害瀹炴満闀垮懆鏈熼獙璇侊紝鏃犺鏄湪绾垮垏姹犮€佸钩婊戝垎娴佽繕鏄綉缁滈棯鏂仮澶嶏紝鍧囩‘淇?**0 绠楀姏鏉垮浣嶃€? 鑺墖閲嶅惎銆? 涓㈠寘**锛?
| 鍒嗙被 | 鍝佺墝 / 鍥轰欢 / 鍐呮牳 | 閲嶇偣鏀寔鍨嬪彿涓庡吋瀹圭壒鎬?|
| :--- | :--- | :--- |
| **涓绘祦 ASIC 鍝佺墝** | **铓傝殎鐭挎満 (Bitmain Antminer)** | 鈥?鏀寔 S21 / S21 XP / S21 Pro / S19 / S19 Pro / S19 XP / S19j Pro / T21 / T19<br>鈥?鏀寔鑾辩壒/鐙楃嫍绯诲垪锛歀9 / L7 / L3+<br>鈥?鏀寔 ETC/ETHW 涓撲笟鏈猴細E9 / E9 Pro (8瀛楄妭 Nonce 涓ユ牸瀵归綈)<br>鈥?鏀寔 Kaspa 绯诲垪锛欿S5 / KS5 Pro / KS3锛汚lephium 绯诲垪锛欰L3 |
| | **绁為┈鐭挎満 (MicroBT Whatsminer)** | 鈥?鏀寔 M50 / M50S / M50S++ / M30S / M30S+ / M30S++ / M20S 鍏ㄧ郴姘村喎/椋庡喎鏈哄瀷<br>鈥?閽堝绁為┈搴曞眰鎻℃墜鍗忚鏃跺簭浼樺寲锛屾潨缁濇彙鎵嬭秴鏃朵笌鍋囨 |
| | **闃跨摝闅嗙熆鏈?(Canaan Avalon)** | 鈥?鏀寔 A1566 / A1466 / A1346 / A1246 绯诲垪<br>鈥?鍘熺敓閫傞厤闃跨摝闅嗕弗鏍肩殑 `mining.authorize` 涓庝笅鍙戦毦搴︽椂搴忕紪鎺?|
| | **鍐版渤鐭挎満 (IceRiver)** | 鈥?鏀寔 KS5L / KS3M / KS3 / KS2 / KS1 / KS0 Pro / KS0 (Kaspa 鍏ㄧ郴鍒?<br>鈥?鏀寔 AL0 / AL1 (Alephium 绯诲垪) 鏋侀€熷井鍧椾綆寤惰繜鍒嗘祦 |
| | **鑼夎帀 / 鑿犺悵 / 鑺姩 / 閲戣礉** | 鈥?**鑼夎帀 (Jasminer)**锛歑16-Q / X16-P / X4 鍏ㄧ郴 Etchash 鑺墖楂樺苟鍙戝吋瀹?br>鈥?**鑿犺悵 (iPollo)**锛歏1 / V1 Mini 绯诲垪<br>鈥?**鑺姩 (Innosilicon)**锛欰11 / A10 Pro / T3+ / T2T<br>鈥?**閲戣礉 (Goldshell)**锛欰L-BOX / KA-BOX / MINI-DOGE / E-XB |
| **绗笁鏂硅秴棰戜笌闆嗙兢鍥轰欢** | **Vnish Firmware** | 鈥?鍏ㄧ悆鐭垮満瑁呮満閲忔渶楂樼殑 S19/S21 绗笁鏂硅秴棰戝浐浠讹紝鏀寔鑷姩璋冮涓庢瑺鍘嬩繚鎶?br>鈥?100% 鍏煎 Vnish 鏅鸿兘璋冮涓庢俯搴︾洃鎺ч€氶亾锛屽垏姹犻浂鏂紑 |
| | **Braiins OS / Braiins OS+ (BOS)** | 鈥?鍖楃編鍙婃娲插ぇ鍨嬫満鏋勬爣鍑嗗紑婧愬浐浠讹紝瀹岀編鏀寔鏍囧噯 Stratum V1 涓庡揩閫熷搷搴?|
| | **Hiveon ASIC Firmware** | 鈥?HiveOS 鐭垮満闆嗙兢涓撶敤鍥轰欢锛岀姸鎬佹満瀹屽叏瀵归綈锛屾敮鎸佹壒閲忛泦缇や笅鍙戜笌鐑钩婊戝垎娴?|
| | **MSKminer / Mara / LuxOS** | 鈥?鍘熺敓閫傞厤 MSKminer銆丮arathon (Mara) 鍙?LuxOS 绛夊伐涓氱骇鍥轰欢鐨勯珮棰戝績璺充笌鐘舵€佸洖浼?|
| | **瀹樻柟鍘熷巶鍥轰欢** | 鈥?100% 鍏煎 Bitmain 瀹樻柟鏈€鏂板師鍘傚浐浠躲€乄hatsminer 瀹樻柟鍘熷巶鍥轰欢涓?Canaan 瀹樻柟鍥轰欢 |
| **鏄惧崱 (GPU) 涓?澶勭悊鍣?(CPU)** | **涓绘祦 GPU 绠楀姏鍐呮牳** | 鈥?**SRBMiner-MULTI**锛歅RL (Pearlhash)銆丵TC (Quantus) 鏂板竵棣栧彂鎺ㄨ崘鍐呮牳<br>鈥?**lolMiner / GMiner / T-Rex / TeamRedMiner / NBMiner / Rigel / BzMiner**锛氭敮鎸?ETC銆丷VN銆並aspa銆丄LPH銆両RON 绛夊叏绯绘樉鍗℃寲鐭垮唴鏍?|
| | **CPU 绠楀姏鍐呮牳** | 鈥?**XMRig**锛歁onero (XMR)銆乑ephyr (ZEPH)銆丵TC CPU 绠楀姏鑺傜偣 100% 鏋侀€熺洿杩?|

---

## 馃寪 鍏ㄤ富娴佺熆姹犳繁搴﹀吋瀹逛笌楠岃瘉

LinkProxy 閽堝鍥藉唴澶栭《绾х熆姹犵殑 Stratum 鍗忚鏂硅█銆乂arDiff 鍔ㄦ€侀毦搴︿笅鍙戜笌鍒囧潡鏈哄埗杩涜浜嗗叏鏂逛綅鐨勫疄鏈洪暱鍛ㄦ湡楠岃瘉锛屽叏闈繚闅?**0 婕忔姤銆? 涓㈠寘銆? 绠楀姏鎶栧姩**锛?
| 鐭挎睜鍒嗙被 | 鏀寔鐭挎睜涓庣敓鎬?| 鍏煎鐗规€т笌娣卞害浼樺寲 |
| :--- | :--- | :--- |
| **涓绘祦缁煎悎澶ф睜** | **楸兼睜 (F2Pool)**銆?*寰瘮鐗?(ViaBTC)**銆?*铓傝殎鐭挎睜 (AntPool)**銆?*甯佸畨鐭挎睜 (Binance Pool)**銆?*甯佸嵃 (Poolin)** | 鈥?**ViaBTC**锛氭繁搴﹁В鍐崇熆鏈烘巿鏉冨墠涓嬪彂闅惧害鐨勬椂搴忕珵浜夛紝鍑哄揩鍧楀垏鍧楃灛鎬佹嫆缁濆钩婊戜负 Accept<br>鈥?**F2Pool**锛?涓ユ牸鏍￠獙锛屽垏姹犳棤鎰熸绉掔骇鍚屾锛屾敮鎸?Kaspa  鍔ㄦ€侀檷鍘?br>鈥?**AntPool / Binance**锛氬畬缇庡吋瀹硅瀵熻€呮ā寮忎笌澶氱骇瀛愯处鎴峰垏鍒嗗垎娴?|
| **澶寸熆涓庢瀬閫熶笂鏂?* | **Kryptex Pool**銆?*WoolyPooly**銆?*HeroMiners**銆?*2Miners**銆?*HummerPool (铚傞笩)** | 鈥?**Kryptex**锛氬師鐢熼€傞厤澶氬尯鍩熼珮閫熸帴鍏ョ偣锛屾瀬閫熻窡杩涙渶鏂颁笂绾?PoW 甯佺<br>鈥?**澶寸熆鐭╅樀**锛氶鍙戞敮鎸?**PRL (Pearlhash)**銆?*QTC (Quantus)**銆?*Kaspa**銆?*ALPH** 绛夌儹闂ㄩ鍙戝竵<br>鈥?**灏忓竵寰紦鍐?*锛氫负楂橀鍑哄潡甯佺鎻愪緵涓撶敤蹇€熺‘璁ら€氶亾锛屾嫆缁濈巼闄嶄綆 80%+ |
| **娴峰鍙婃満鏋勪笓鍖?* | **Foundry USA**銆?*EMCD**銆?*NiceHash**銆?*MiningPoolHub**銆?*Pool-X** | 鈥?**NiceHash**锛氫弗鏍煎榻?Stratum/SSL 瑙勮寖涓?Extranonce Subscribe 鎵╁睍鍗忚<br>鈥?**璺ㄥ浗瀹圭伨**锛氭敮鎸侀珮寤惰繜璺ㄥ閾捐矾鑷€傚簲 KeepAlive 涓?BBR 鎷ュ鎺у埗 |

---

## 鉀忥笍 鏀寔甯佺涓庣畻娉?
| 鍒嗙被 | 甯佺 | 鍗忚绫诲瀷 | 绠楁硶涓庣壒鎬?| 鍏煎璁惧 |
| :--- | :--- | :--- | :--- | :--- |
| **鐑棬 PoW 鏂板竵** | **PRL (鐝嶇彔甯?** | Stratum (JSON-RPC) | Pearlhash (楂樺苟鍙戞祦寮忓垎娴侊紝绠楀姏闆惰“鍑? | RedPearl / SRBMiner 绠楀姏鑺傜偣 |
| | **QTC (Quantus)** | Stratum | Poseidon2-Goldilocks (瀹氬埗绠楁硶鍘熺敓鍏煎) | Quantus GPU / CPU 绠楀姏鑺傜偣 |
| **SHA-256 (ASIC)** | **BTC / BCH** | Stratum V1 | SHA-256 (ASIC 娣卞害浼樺寲锛岃姱鐗囩骇闆舵姈鍔? | 铓傝殎 S19/S21銆佺椹?M30/M50銆侀樋鐡﹂殕 |
| | **BSV** | Stratum V1 | SHA-256 (澶у尯鍧楁瀬閫熼€忎紶) | 鍏ㄧ郴鍒?SHA-256 鐭挎満 |
| | **FB (Fractal Bitcoin)** | Stratum V1 | SHA-256 (鍒嗗舰缃戠粶鍘熺敓閫傞厤) | 铓傝殎 S19/S21銆佺椹郴鍒?|
| | **QUAI-SHA256** | Stratum V1 | SHA-256 (Quai 鐭╅樀鍘熺敓鏀寔) | SHA-256 ASIC 鐭挎満 |
| | **XEC (eCash) / DGB** | Stratum V1 | SHA-256 (澶氶摼涓庨洩宕╁崗璁敮鎸? | 鍏ㄧ郴鍒?SHA-256 鐭挎満 |
| **Scrypt & Kaspa** | **LTC** | Stratum V1 | Scrypt (鍚?DOGE/BELLS 鑱斿悎鎸栫熆) | 铓傝殎 L7/L9銆侀噾璐濈郴鍒?|
| | **QUAI-SCRYPT** | Stratum V1 | Scrypt (Quai 鐭╅樀鍘熺敓鏀寔) | Scrypt ASIC 鐭挎満 |
| | **KAS (Kaspa)** | Stratum | kHeavyHash (瓒呬綆寤惰繜骞惰閫氶亾锛岄珮棰戝井鍧椾紭鍖? | 鍐板３ KS3/KS5銆佽殏铓?KS19 |
| | **ZEC** | Stratum | Equihash (闆剁煡璇嗚瘉鏄?PoW 浼樺寲) | 铓傝殎 Z11/Z15 |
| **Ethash / Etchash** | **ETC** | EthProxy / Stratum | Etchash (鍏ㄧ郴鍒楁樉鍗′笌涓撲笟 ASIC 鍏煎) | GPU 鏄惧崱鐭挎満銆佽寜鑾?鑿犺悵 ASIC |
| | **ETHW / OCTA** | EthProxy / Stratum | Ethash (鍏ㄧ郴鍒楁樉鍗′笌涓撲笟 ASIC 鍏煎) | GPU 鏄惧崱鐭挎満銆佷富娴?ASIC |
| **鏄惧崱 (GPU) 鐭╅樀** | **QUAI-KAWPOW / RVN** | Stratum | KawPow (鏄惧崱闆嗙兢楂樺苟鍙戝垎娴? | NVIDIA / AMD 鏄惧崱闆嗙兢 |
| | **TARI-C29** | Stratum | Cuckaroo29 (楂樻€ц兘鏄惧崱璁＄畻鏀寔) | 楂樻樉瀛?GPU 绠楀姏鑺傜偣 |
| | **IRON (Iron Fish)** | Stratum | FishHash (闅愮璁＄畻鏄惧崱浼樺寲) | 鍏ㄧ郴鍒?GPU 鐭挎満 |
| | **XEL (Xelis)** | Stratum | XelisHash (鎶?ASIC 绠楁硶娣卞害閫傞厤) | 鐜颁唬 GPU 鏄惧崱闆嗙兢 |
| | **ERG (Ergo)** | Stratum | Autolykos2 (鏄惧瓨鍙嬪ソ鍨?GPU 浼樺寲) | 鍏ㄧ郴鍒?GPU 鐭挎満 |
| | **CFX (Conflux)** | Stratum | Octopus (鏍戝浘鍏辫瘑楂樺苟鍙戦€忎紶) | 鍏ㄧ郴鍒?GPU 鐭挎満 |
| | **NEXA** | Stratum | NexaPow (楂樻墿灞?GPU 璁＄畻鏀寔) | NVIDIA / AMD 鏄惧崱闆嗙兢 |
| | **XNA / NEURAL** | Stratum | KawPow (鏄惧崱鐭╅樀楂樺苟鍙戝垎娴? | 鍏ㄧ郴鍒?GPU 鐭挎満 |
| **鍏朵粬涓撶敤 ASIC** | **ALPH (Alephium)** | Stratum | Blake3 (楂樺苟鍙戝井鍧楁瀬閫熼€氶亾) | 鍐板３ AL0/AL1銆佽殏铓?AL3 |
| | **TARI-SHA3X** | Stratum | SHA3X (ASIC 纭欢娣卞害鍏煎) | Tari ASIC 绠楀姏纭欢 |
| **澶勭悊鍣?(CPU) 鐭╅樀** | **XMR (Monero)** | Stratum | RandomX (CPU 闅愮璁＄畻瀵嗛泦鍨嬩紭鍖? | AMD EPYC / Ryzen / Intel CPU |
| | **ZEPH (Zephyr)** | Stratum | RandomX (澶氱嚎绋嬬畻鍔涘钩琛′紭鍖? | 鍏ㄧ郴鍒?CPU 绠楀姏鑺傜偣 |
| | **TARI-RX** | Stratum | RandomX (澶勭悊鍣ㄦ贩鍚堟寲鐭挎繁搴﹀吋瀹? | 鍏ㄧ郴鍒?CPU 绠楀姏鑺傜偣 |
| **缁忓吀涓绘祦浠ｅ竵** | **SC / DASH / CKB / ALEO** | Stratum | Blake2b / X11 / Eaglesong / ZKP 璇佹槑鍒嗘祦 | 铓傝殎 D7/D9/K7銆丟PU 闆嗙兢 |
| **閫氱敤鎵╁睍** | **鑷畾涔変唬甯?* | 鑷€傚簲 | 鍏煎涓绘祦 Stratum 鍙樹綋涓?JSON-RPC | 鍏ㄧ郴鍒楃熆鏈轰笌绠楀姏杞欢 |

---

## 馃洜锔?鐢熸€侀厤濂楀伐鍏?
* 馃寪 **[鏄惧崱鎸栫熆瓒呴鍙傛暟閫熸煡闈㈡澘 (GPU Overclock Database)](https://linkproxy-net.github.io/gpu-overclock-database/)**
  * **甯佺涓庡瀷鍙烽€熸煡**锛氭眹闆嗕富娴佹樉鍗′笌甯佺锛圥RL / QTC / RVN / ETC / IRON / XEL 绛夛級鏈€浣宠秴棰戦璁俱€?  * **澶氬钩鍙板弬鏁版崲绠?*锛氳嚜鍔ㄦ崲绠?Windows 灏忛鏈?(Afterburner) 鏄惧瓨鍋忕Щ閲忥紙闃叉椹卞姩鎸傝捣锛夛紝涓€閿敓鎴愬苟澶嶅埗鍐呮牳 `--cclock / --mclock / --pl` 鍚姩鍙傛暟銆?  * **闈欐€佹暟鎹淮鎶?*锛氭敮鎸佽法骞冲彴绠楀姏璋冧紭鍙傛暟蹇€熸绱笌绂荤嚎瀵煎嚭銆?
---

## 馃敀 鍟嗕笟绾ц垂鐜囨爣鍑?
* **鎵€鏈夊竵绉?*锛?.2%
* **涓汉鐢ㄦ埛**锛?%
* 鎵胯锛氬叏缃戝叕寮€閫忔槑锛岀粷鏃犱换浣曢殣钄芥殫鎵ｆ垨鎭舵€ч樁姊敹璐广€?
---

## 馃挰 浜ゆ祦涓庣ぞ鍖烘敮鎸?
* **Telegram 瀹樻柟浜ゆ祦缇?*锛歔鐐瑰嚮鍔犲叆 Telegram 缇ょ粍](https://t.me/+fKG-u6OEDexlMDIx)
* **瀹樻柟鍦ㄧ嚎鎵嬪唽**锛歔https://linkproxy-net.github.io/linkproxy/](https://linkproxy-net.github.io/linkproxy/)

* 鐐瑰嚮閾炬帴鍔犲叆缇よ亰銆愮弽鐝犲竵prl/kas/asic銆戯細https://qm.qq.com/q/RXC3uypUs0
<div align="center">
  <img width="280" alt="鍔犵兢浜岀淮鐮? src="https://github.com/user-attachments/assets/d5be5fbb-641f-467a-aeee-7ea5bd564411" />
  <p>鎵竴鎵簩缁寸爜锛屽姞鍏ョ兢鑱?/p>
</div>

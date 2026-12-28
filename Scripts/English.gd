extends RefCounted

static func build() -> Translation:
	var catalog=Translation.new()
	catalog.locale="en"
	var messages={
		"Kanoda":"In the canoe",
		"Kürek çek":"Paddle",
		"Engelin üzerinden atla":"Jump over obstacles",
		"Sağ + Boşluk":"Right + Space",
		"Kıyıya atla":"Jump ashore",
		"→ + Boşluk   Kıyıya atla":"→ + Space   Jump ashore",
		"← →   Kürek çek     Boşluk   Zıpla":"← →   Paddle     Space   Jump",
		"Sivri kazıkların üzerinden atla.":"Jump over the spikes.",
		"Kabarcıklara dikkat. Bekle ya da zıpla.":"Watch the bubbles. Wait or jump.",
		"→   Kürek çek":"→   Paddle",
		"Fener yandı. Buradan devam edeceksin.":"Beacon lit. You’ll respawn here.",
		"İskelenin ucundan kanoya atla.":"Jump from the end of the pier into the canoe.",
		"“Aaron… Işığını görebiliyoruz.”":"“Aaron… We can see your light.”",
		"Son kapı   →":"Last gate   →",
		"Mızrakları bekle ya da yukarıdan geç.":"Wait for the spears or take the high path.",
		"Çatlak taşlar batmadan sıçra.":"Jump before the cracked stones sink.",
		"Pres yükselince altından koş.":"Run under the stone press as it rises.",
		"Ahtapotun altındaki altın taşa bas.":"Step on the gold tile below the octopus.",
		"O ses… Duvarların ardından geliyor.":"That voice… It’s coming from behind the walls.",
		"Kayıt noktası   ·   Tapınağın kalbi":"Checkpoint   ·   Heart of the temple",
		"Dikenlerin ardındaki taşı etkinleştir.":"Activate the tile beyond the spikes.",
		"“Aaron… Bizi kıyıda bırakma.”":"“Aaron… Don’t leave us on the shore.”",
		"Açık Deniz   →":"Open Sea   →",
		"Sal yükselirken karşıya atla.":"Jump across as the raft rises.",
		"Güverte boş… Çanı kim çalıyor?":"The deck is empty… Who’s ringing the bell?",
		"Kayıt noktası   ·   Kayıp gemi":"Checkpoint   ·   Lost ship",
		"Kayadaki iz, sikkelerin üzerindekiyle aynı.":"The mark on the rock matches the one on the coins.",
		"Batık Tapınak   →":"Sunken Temple   →",
		"İskele feneri yandı. Buradan devam edeceksin.":"Pier beacon lit. You will respawn here.",
		"← →   Yürü      Boşluk   Zıpla":"← →   Move      Space   Jump",
		"Boşluk   Zıpla":"Space   Jump",
		"J / X   Saldır veya ahtapotun üstüne atla":"J / X   Attack or jump onto the octopus",
		"“Üç gecedir aynı sesi duyuyoruz.”":"“We’ve heard the same voice three nights in a row.”",
		"“Dün gece bana adımla seslendi.”":"“Last night it called me by name.”",
		"Kayalık Boğaz   →":"Rocky Strait   →",
		"Oyuna başla":"Start game",
		"Kontroller":"Controls",
		"Ayarlar":"Settings",
		"Çıkış":"Quit",
		"↑ ↓   Seç      Enter   Onayla":"↑ ↓   Select      Enter   Confirm",
		"Yürü":"Move",
		"Boşluk":"Space",
		"Zıpla":"Jump",
		"Yakın saldırı":"Melee attack",
		"Duraklat":"Pause",
		"Ahtapotun üstüne düşersen onu ezip sıçrarsın.":"Land on an octopus to stomp it and bounce.",
		"Her bölümde bir sikke alırsan dört fener de yanar.":"Collect a coin in each level to light all four beacons.",
		"Geri":"Back",
		"Ses":"Volume",
		"Kapalı":"Muted",
		"Dil":"Language",
		"←  →   veya ahtapotu sürükle":"←  →   or drag the octopus",
		"Pencereye dön":"Windowed mode",
		"Tam ekran":"Full screen",
		"Atla   ›":"Skip   ›",
		"Sisli Liman":"Fogbound Harbor",
		"Kayalık Boğaz":"Rocky Strait",
		"Batık Tapınak":"Sunken Temple",
		"Açık Deniz":"Open Sea",
		"Fener yandı":"Beacon lit",
		"DURAKLATILDI":"PAUSED",
		"Devam et":"Resume",
		"Bölümü yeniden başlat":"Restart level",
		"Ana Menü":"Main menu",
		"ESC · Devam et":"ESC · Resume",
		"Hareket: yön tuşları\nZıplama: Boşluk":"Move: Arrow keys\nJump: Space",
		"Boğazdan bir çan sesi geldi.\nKaybolan gemilerden biri hâlâ orada.":"A bell rang out across the strait.\nOne of the lost ships is still out there.",
		"Kayalara kazınmış bir ahtapot…\nTapınağın yolunu buldum.":"An octopus carved into the rocks…\nI found the path to the temple.",
		"Tapınağın son kapısı denizin öbür ucunda.\nİskelede bir kano bekliyor.":"The last temple gate lies across the sea.\nA canoe awaits at the pier.",
		"Son kapıyı geçtim.\nSisin içinden bir gemi çanı cevap verdi.":"I crossed the last gate.\nA ship’s bell answered from the fog.",
		"%d / 4 fener":"%d / 4 beacons",
		"Sisli kıyı":"The fogbound shore",
		"%d / 104 sikke":"%d / 104 coins",
		"Yeniden oyna":"Play again",
		"Ana menü":"Main menu"
	}
	if OS.has_feature("web"):
		messages["←   →"]="Left / Right"
		for key in messages:
			messages[key]=messages[key].replace("↑ ↓","Up / Down").replace("←  →","Left / Right").replace("← →","Left / Right").replace("   →","").replace("→","Right")
	for key in messages:
		catalog.add_message(key,messages[key])
	return catalog

# The web runtime has no OS font fallback for the arrow glyphs.
static func web_turkish() -> Translation:
	var catalog=Translation.new()
	catalog.locale="tr"
	var labels={
		"↑ ↓   Seç      Enter   Onayla":"Yukarı / Aşağı   Seç      Enter   Onayla",
		"←   →":"Sol / Sağ",
		"←  →   veya ahtapotu sürükle":"Sol / Sağ veya ahtapotu sürükle",
		"← →   Yürü      Boşluk   Zıpla":"Sol / Sağ   Yürü      Boşluk   Zıpla",
		"→ + Boşluk   Kıyıya atla":"Sağ + Boşluk   Kıyıya atla",
		"← →   Kürek çek     Boşluk   Zıpla":"Sol / Sağ   Kürek çek     Boşluk   Zıpla",
		"→   Kürek çek":"Sağ   Kürek çek"
	}
	for place in ["Kayalık Boğaz","Batık Tapınak","Açık Deniz","Son kapı"]:
		labels[place+"   →"]=place
	for key in labels:catalog.add_message(key,labels[key])
	return catalog

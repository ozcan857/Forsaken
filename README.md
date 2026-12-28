# Forsaken · Gelgit

[Tarayıcıda oyna](https://ozcan857.itch.io/forsaken) · [PFG Platform Games Jam](https://itch.io/jam/pfg-platform-games/rate/5812299) · [Kontroller](#kontroller) · [Kurulum](#kurulum-ve-çalıştırma)

## Proje hakkında

Forsaken, klavyeyle oynanan tek oyunculu bir 2B platform oyunudur. Kırk üç gün sonra limana dönen Aaron, insanların kaybolduğunu fark eder. Kumdaki ayak izlerinin hepsi denize uzanır. Bir gemi çanı duyunca izleri takip eder.

**Özcan Atiş** · Oyun İçin Programlama · Godot 4.7.2 Standard · GDScript · Türkçe / English

![Sisli Liman’da ilk iskele ve karşı kıyı](docs/oyun/01-liman.png)

## Oynanış

Her bölümde sağdaki kapıya ulaş. Sikkeleri toplayarak kıyı fenerlerini yak. Bir bölümde kaç sikke topladığın puanını belirler. O bölümün fenerini yakmak için tek sikkeyle çıkışa ulaşman yeterli. Fenerler, hangi kıyılardan sikkeyle ayrıldığını gösterir.

## Kontroller

| Tuş | Karada | Kanoda |
|---|---|---|
| Sol ve sağ ok | Yürü | Kürek çek |
| Boşluk | Zıpla | Engelin üzerinden atla |
| Sağ ok + Boşluk | Sağa sıçra | Kıyıya ulaştığında iskeleye atla |
| J veya X | Yakın saldırı | — |
| Esc | Oyunu duraklat veya sürdür | Oyunu duraklat veya sürdür |

Ahtapotun üzerine inerek zıplayabilirsin. Ölürsen son kayıt noktasından devam edersin. Duraklatma menüsünde bölümü yeniden başlatırsan puanın bölüm başındaki değerine döner. Ses ve dil tercihleri sonraki açılış için saklanır.

## Özellikler ve bölümler

104 sikke dört bölüme dağılır. İlk kez oynarken her kıyıdan bir sikkeyle ayrılmak yeterli. Daha yüksek puan için üst ve alt yolları keşfedebilirsin.

| Bölüm | Sikke | Oyuncunun karşılaştığı durum |
|---|---:|---|
| Sisli Liman | 20 | Ayak izlerini izleyerek ilk boşluğu geç ve fenerden sonra rotanı seç. |
| Kayalık Boğaz | 25 | Hareketli salı bekle, güverteye çık ve ahtapotları aş. |
| Batık Tapınak | 32 | Sütunlar batmadan ilerle. Ezici yükseldiğinde altından geç. |
| Açık Deniz | 27 | İki kano geçişinde kazıkların ve dokunaçların zamanlamasını öğren. |

## Ekran görüntüleri

| Kayalık Boğaz | Batık Tapınak |
|---|---|
| ![Kaybolan geminin güvertesi](docs/oyun/02-bogaz.png) | ![Çöken sütunların üzerinde sıçrayış](docs/oyun/03-tapinak.png) |
| Salın yükselişini izle ve gemiye çık. | Altın taşları etkinleştir, sütunlar batmadan geç. |

![Açık Deniz’de kanoyla kazıkların üzerinden atlama](docs/oyun/04-kano.png)

Açık Deniz’de iki kano rotası var. İskeleden kanoya atladığında yön tuşları küreği kontrol eder. Kabarcıklar suyun altından yaklaşan tehlikeyi haber verir.

![Açık Deniz’de son platformlar](docs/oyun/05-deniz.png)

## Kurulum ve çalıştırma

1. Depoyu `git clone https://github.com/ozcan857/Forsaken.git` ile indir veya **Code → Download ZIP** seçeneğini kullanıp arşivi aç. Godot 4.7.2 Standard proje yöneticisinde `project.godot` dosyasını içe aktar.
2. İlk kaynak taraması bittikten sonra F5 ile ana menüden başla. Bir bölümü tek başına denemek için `Scenes/Levels/Level_01.tscn` ile `Level_04.tscn` arasındaki ilgili sahneyi açıp F6 kullan.
3. Web çıktısı için aynı sürümün dışa aktarma şablonlarını kur. Web önayarını seç ve boş bir klasöre `index.html` olarak aktar. Oluşan dosyaları aynı dizinde tut. Klasörde `python3 -m http.server 8000 --bind 127.0.0.1` çalıştırıp [yerel oyunu aç](http://127.0.0.1:8000/). Ses ve klavye odağı için oyun alanına tıkla.

## Teknolojiler ve proje yapısı

Oyun Godot 4.7.2 Standard ve GDScript ile geliştirildi. HTML5 sürümü masaüstü tarayıcıda çalışır. Ses efektlerinin bir kısmı geliştirme sırasında Python ile üretildi. Oyunu açmak için Python gerekmez.

- `Scenes/Forsaken/MainMenu.tscn` menüyü ve açılışı başlatır. Üç geçiş sahnesi ve `Epilogue.tscn` aynı klasördedir.
- `Scripts/GameManager.gd` puanı, fenerleri, sahne akışını ve tercihleri tutar.
- `Scripts/player.gd` hareketi ve saldırıyı, `Mariner.gd` ile `Rowboat.gd` kano kontrollerini yönetir.
- `Scripts/TempleTraps.gd` ve `Crossing.gd` zamanlamaya dayalı engelleri yönetir. Görsel katmanlar Godot'un 2B çizim işlevleriyle hareket eder.

## Kaynaklar ve krediler

- Başlangıç projesi [Games2Play Studios 2D Platformer Starter Kit](https://godotengine.org/asset-library/asset/2201). Temel karakter kontrolü, sahne ve puan yapısı bu kitten uyarlandı. Leon Oscar Kidando adına düzenlenmiş [MIT bildirimi](LICENSE) korunmuştur. Kitin kendi kaynak listesinde [Kenney](https://kenney.nl/) ve Gdfxr yer alır.
- Özcan Atiş, Gelgit hikâyesinin yönünü, karakter seçimini, bölüm akışını ve oynanış revizyonlarını belirledi. Codex kodlama, görsel düzenleme, sahne tasarımı, test ve belgelemede kullanıldı. Aaron atlasının hazırlanmasında OpenAI görsel üretim aracı kullanıldı.
- Dört kıyı, Sisli Kıyı finali, Türkçe ve İngilizce arayüz, kano, tuzaklar ve sinematikler Forsaken çalışmasına aittir. Açılış OGV video, bölüm geçişleri ve kapanış Godot sahneleridir.
- [Ses tasarımı ve araçlar](SES_KREDILERI.md). Oyun motoru [Godot](https://godotengine.org/license/).

Kitin MIT lisansı projeye özel görsel, video ve sesleri kapsamaz. Eskizler Özcan Atiş’e aittir. Görselleştirmede Image 2.6 Sunburst, ses efektlerinde Gemini Neon kullanıldı. [Üretim araçları, dış kaynaklar ve lisanslar](KREDILER.md).

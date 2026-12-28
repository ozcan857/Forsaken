# Forsaken — kaynak ve katkı kaydı

## Tasarım

Özcan Atiş hikâye yönünü, görsel eskizleri, karakter seçimini ve oynanış revizyonlarını belirledi. ChatGPT ve Codex kodlama, oyun içi çizim, animasyon, test ve belgelemede kullanıldı. Aşağıdaki araç adları geliştiricinin üretim kaydına dayanır.

| Kaynak | Üretim ve kullanım |
|---|---|
| Aaron, liman, kıyı karoları, sikke ve kapı | Özcan Atiş’in vize raporunda Adobe Firefly, Nano Banana, Image Gen ve HUMAIN ile üretim ve Photoshop’ta düzenleme kayıtlıdır. Aaron atlası için OpenAI görsel üretimi de kullanıldı. |
| Kano, dokunaç, ahtapot, su ve tehlike görselleri | Özcan Atiş’in eskizlerinden Image 2.6 Sunburst ile görselleştirilen proje çalışmaları. Önceki tasarım denemelerinde Image Gen de kullanıldı. |
| Açılış, geçişler ve sonlar | Proje görsellerinden oluşturulan açılış Prologue.ogv olarak kodlandı. Üç geçiş ve kapanış Godot çizimlerini kullanıyor. chase_transition.ogv eski yedek akışın kaynağıdır. |
| Ses | Gemini Neon ile üretilen efektler ve final için Python sentezi. [Dosya grupları](SES_KREDILERI.md). Sürekli müzik yoktur. |
| Tipografi | Başlık Godot içinde piksel olarak çizilir. Arayüzde motorun varsayılan yazı tipi kullanılır. Star Choco dağıtım arşivine alınmadı. |
| Oyun kareleri ve kapak | Forsaken sahnelerinden alınan oyun görüntüleri ve Godot’ta oluşturulmuş kapak. |

## Dış kaynaklar ve lisanslar

- [Games2Play Studios / AdilDevStuff](https://github.com/AdilDevStuff/2D-Platformer-Starter-Kit) başlangıç kiti. Temel hareket, puan, kapı ve yeniden doğma kodu uyarlandı. [Yerel MIT bildirimi](LICENSE) Leon Oscar Kidando, 2022.
- Kitin kendi README kaydında Kenney ve Gdfxr belirtiliyor. platformPack_item008.png, CloudTexture.png ve star_07.png yerel kit kopyasıyla eşleşir. [Kenney’nin varlık sayfaları CC0 kullanır](https://kenney.nl/support). Dosya bazında eşleşmeyen kaynaklara bu lisans atanmamıştır. platformerPack_enemy.png devralınan Enemy sahnesinin temel atlasıdır.
- [Godot Engine ve üçüncü taraf bildirimleri](https://godotengine.org/license/). Godot 4.7.2 Standard, MIT.
- Kitin MIT bildirimi projeye özel çizimlere, videolara veya seslere ayrı bir açık lisans vermez. Bu dosyalar için ayrıca bir yeniden kullanım lisansı belirtilmemiştir.

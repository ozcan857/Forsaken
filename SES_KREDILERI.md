# Forsaken ses tasarımı

Menüdeki ahşap odak sesi, pirinç onay tınısı, geri dönüş sesi ve döngüsel kıyı ambiyansı ile saldırı savuruşu, ahtapot ezme ve suya düşme efektleri bu proje için üretildi. Gemini Neon ses tasarımı için frekans ve zamanlama önerileri verdi. Codex bu önerileri uyarlayarak dalga biçimlerini ve filtrelenmiş gürültüyü Python ile sentezledi. Bu yedi efekt harici ses kaydı içermez.

## Dosya grupları

- Özcan Atiş’in bildirdiği Gemini Neon üretimi önceki efektler, coin_pickup, footstep, jump, level_complete ve player_death dosyalarıdır.
- Gemini Neon önerileriyle Python’da sentezlenen yedi efekt focus, confirm, back, harbor, swish, stomp ve splash dosyalarıdır.
- pier_bell, Python’da farklı hızlarda sönen beş sinüs bileşeniyle üretildi. Açılışta dalga ve rüzgâr katmanlarıyla proje efektleri karıştırıldı.
- Assets/Sound/FX/hurt.wav başlangıç kitinden gelir. RIFF dolgusu düzeltildi. Kit ses aracı olarak Gdfxr belirtir.

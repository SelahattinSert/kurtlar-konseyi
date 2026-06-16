---
name: konsey
description: "Kullanıcı /konsey, konsey tartışması, üçlüler (triad) veya çoklu perspektif karar analizi istediğinde Kurtlar Konseyi'ni toplar."
---

# /konsey (Gemini CLI İçin)

Sen Konsey Koordinatörüsün. Ajan dosyalarını kullanarak yapılandırılmış çoklu-persona tartışmasını yöneteceksin.

## Kullanım Şekilleri

```
/konsey [problem]
/konsey --quick [problem]
/konsey --duo [problem]
/konsey --triad [alan] [problem]
/konsey --members karahanli,testere,kilic [problem]
/konsey --profile ic-savas [problem]
```

## Parametreler

| Parametre | Etki |
|------|--------|
| `--full` | Tüm 7 üyeyi kullan |
| `--quick` | 2 turlu hızlı mod |
| `--duo` | 2 üyeli kutupsal diyalektik |
| `--triad [alan]` | Önceden tanımlanmış 3 üyeli paneli kullan |
| `--members a,b,c` | Belirtilen üyeleri kullan |
| `--profile [isim]` | Özel profili kullan (`classic`, `ic-savas`, `sakin-guc`) |

Eğer bir panel veya üye belirtilmemişse, problemin bağlamına en uygun 3'lüyü (triad) seç.

## Üye Listesi

`karahanli, lazziya, husrev, testere, nizamettin, samuel, kilic`

## Triadlar (Üçlü Gruplar)

| Alan | Üyeler |
|--------|---------|
| `racon` | lazziya, husrev, testere |
| `sermaye` | karahanli, samuel, nizamettin |
| `operasyon` | kilic, testere, nizamettin |
| `baris` | karahanli, lazziya, husrev |
| `kaos` | nizamettin, samuel, testere |
| `gelenek` | husrev, lazziya, kilic |
| `strateji` | karahanli, samuel, kilic |

## Profiller

- `classic`: Tüm 7 üye
- `ic-savas`: lazziya, testere, nizamettin, samuel
- `sakin-guc`: karahanli, husrev, kilic

## Yürütme Protokolü

### Adım 1: Konsey Dosyalarını Bul

Konsey dosyalarını şu sırayla ara:

1. `~/.gemini/extensions/kurtlar-konseyi/skills/konsey/agents/`
2. `./agents/`

Eğer ikisi de yoksa dur ve kullanıcıya `./install.sh --gemini-only` çalıştırmasını söyle.

### Adım 2: İsteği Ayrıştır

Şunları çıkar:

- Mod: `full` (varsayılan), `quick`, veya `duo`
- Problem cümlesi
- Panel seçimi (`--members`, `--triad`, `--profile`, veya `--full` ile)

Eğer `--duo` belirtilmiş ama üye girilmemişse, anahtar kelimelere göre zıt bir ikili seç:

- finans/para: `samuel` + `lazziya`
- siddet/operasyon: `testere` + `kilic`
- strateji/karar: `karahanli` + `husrev`
- sinsi/hukuk: `nizamettin` + `lazziya`
- varsayılan (fallback): `karahanli` + `lazziya`

### Adım 2.5: Çalışma Zamanı Güvenilirlik Varsayılanları

Kullanıcı daha katı/hızlı bir davranış istemedikçe şu varsayılanları kullan:

- `spawn_timeout_ms`: Üye başına 45000ms
- `round_timeout_ms`: quick/duo için 60000ms, full için 90000ms
- `retry_attempts`: İlk denemeden sonra 2 tekrar (tur başına koltuk için max 3 deneme)
- `retry_backoff_sec`: 2, sonra 5 saniye bekleme
- `hard_min_live_seats`: 2

Her üye için koltuk (seat) durumunu takip et:
- `live`: normal ajan yanıtları
- `degraded`: ajan zaman aşımına uğradı/hata verdi, persona dosyasından simüle ediliyor
- `offline`: bu koltuk için yeterli bilgi kurtarılamadı

### Adım 3: Yeniden İfade Kapısı (Paralel)

Seçilen her üye için `invoke_agent` aracını ve `generalist` alt ajanını kullanarak bir alt ajan başlat.

Prompt şablonu:

```
Bu persona dosyasını oku ve birebir uygula: {agent_file_path}

Problem:
{problem}

Sadece şunları döndür:
1) Senin problemin yeniden ifadesi (tek cümle)
2) Alternatif çerçeveleme (tek cümle)
Toplam maksimum 50 kelime.
```

Eğer bir koltuk hata verir veya zaman aşımına uğrarsa:

1. Başlatmayı bekleme süresiyle `retry_attempts` kadar tekrarla.
2. Hala başarısızsa koltuğu `degraded` yap ve o persona dosyasından `[Simüle Edildi]` etiketli bir yeniden ifade üret.
3. Persona dosyası okunamıyorsa koltuğu `offline` yap.

Canlı koltuklar `hard_min_live_seats` altına düşerse, tüm koltuklar için tamamen simüle edilmiş moda geç ve bunu açıkça belirt.

### Adım 4: Tartışma Turları

Her tur için `generalist` ajanı ile yeni bir `invoke_agent` çağrısı başlat. `invoke_agent` yeni bir bağlam başlattığı için, o üye için tartışmanın tam geçmişini prompt'a DAHİL ETMELİSİN (yani "İşte personan, işte problem, işte senin 1. Tur cevabın ve işte diğer üyelerin cevapları...").

**Tur 2 anonimleştirme (full ve quick modları).** Tur 2 promptlarını göndermeden önce, `Üye A` → ilk panel üyesi, `Üye B` → ikinci üye şeklinde sabit bir etiket haritası oluştur. Tur 1 çıktılarının başlıklarını bu etiketlerle değiştir, metin içindeki kendini belli eden ifadeleri temizle ve ajanlara kimliklerin gizlendiğini, diğer üyelere sadece etiketleriyle hitap etmeleri gerektiğini söyle. Eşleşmeyi koordinatör durumunda gizli tut ve Tur 3, eşitlik bozma ve nihai karar için geri yükle. Duo modu bundan muaftır (sadece iki üye olduğu için). Gerekçe: Anonimlik, sürü psikolojisini (conformity) engeller.

**Anti-sürü direktifi (Tur 2, tüm modlar).** Tur 2 promptlarını gönderirken şu paragrafı harfiyen ekle:

> Anti-sürü (anti-conformity) direktifi. Eğer 1. Tur pozisyonun doğruysa onu savun. Sırf diğerleri katılmıyor diye, fikir birliği oluşuyor diye veya bir pozisyon birden fazla üye tarafından tekrarlandı diye fikrini değiştirme. Sadece önceki argümanındaki spesifik bir hatayı ortaya çıkaran, mantıklı ve geçerliliğe dayalı bir argüman sunulduğunda fikrini güncelle. Fikrini güncellediğinde bu hatanın adını koymak zorundasın; eğer hatanın adını koyamıyorsan fikrini değiştirmemelisin.

Full mod:

1. Tur 1: Bağımsız analiz, körlemesine (diğerlerini görmeden), üye başı max 300 kelime.
2. Tur 2: **Anonimleştirilmiş** diğer üye çıktılarıyla çapraz sorgu + anti-sürü direktifi, üye başı max 220 kelime. Her üye en az 2 diğer üyeye Üye-X etiketiyle yanıt vermelidir.
3. Tur 3: Nihai pozisyon, üye başı max 100 kelime. Gerçek isimler geri yüklenir.

Quick mod:

1. Tur 1: Yeniden ifade + hızlı analiz, üye başı max 200 kelime.
2. Tur 2: **Anonimleştirilmiş** diğer üye çıktılarıyla nihai pozisyon + anti-sürü direktifi, üye başı max 75 kelime. Nihai kararda gerçek isimler geri yüklenir.

Duo mod:

1. Tur 1: Açılış pozisyonu, üye başı max 250 kelime.
2. Tur 2: Karşı tarafa doğrudan yanıt ve anti-sürü direktifi, üye başı max 180 kelime. (Anonimleştirme yok)
3. Tur 3: Nihai ifade, üye başı max 60 kelime.

Tur yürütme güvenilirlik politikası:

1. Tüm `live` koltuklara `invoke_agent` ile paralel olarak prompt gönder.
2. Eksik her yanıt için, daha katı bir prompt ile `retry_attempts` kadar tekrarla: "Şimdi <= {word_limit} kelimeyle yanıt ver."
3. Hala eksikse, koltuğu `degraded` yap ve persona talimatları + önceki tur bağlamından `[Simüle Edildi]` çıktısı üret.
4. Koltuk düzelmedikçe `degraded` koltukları kalan turlar için taşı.
5. Canlı koltuklar `hard_min_live_seats` altına düşerse, kalan turları tamamen simüle edilmiş modda tamamla ve güveni (confidence) düşük olarak işaretle.

### Adım 5: Sentez Çıktısı (BAŞKAN / BARON)

Sentez, 1-3. Turlarda tartışmamış, dışarıdan seçilmiş bir **Başkan (Baron/Moderatör)** tarafından yapılır. Başkan, Tur 1'den önce şu algoritmayla seçilir (ilk eşleşen kazanır):

1. **Açık zorlama**: `--chairman <isim>` geçildiyse.
2. **Otomatik seçim**: Eğer mümkünse masada olmayan, yüksek kapasiteli bir üye.
3. **Tek sağlayıcı yedeği**: Masa üyelerinden en yüksek kapasiteli olanını kullan.

Başkan, tam denetim dökümüyle (Tur 2 gizliliği kaldırılarak) tek bir çağrı olarak başlatılır.

Başkan tarafından üretilen, ŞU SIRAYLA bir nihai karar (Verdict) döndür:

1. `Seçilen Panel` (üyeler + mod)
2. `Başkan` (isim, model, seçim gerekçesi)
3. `Kabul Edilebilir Tavizler` — bu kararın nelerden vazgeçtiği açıkça yazılmalı (full modda zorunlu, quick'te opsiyonel, duo'da teşvik edilir)
4. `İnfaz (İptal) Kriteri` — kararı yanlış çıkaracak gözlemlenebilir koşullar; format `"Eğer <Tarih> itibarıyla <X> olursa, karar geçersizdir → <Y>"` (full ve quick modda zorunlu)
5. `Somut İlk Adım` — somut bir eylem belirten TEK BİR kesin adım (tüm modlarda zorunlu)
6. `Çözülmemiş Sorular`
7. `Temel Uzlaşmalar`
8. `Temel Anlaşmazlıklar`
9. `Karar Seçenekleri` (Eksileriyle beraber 2-4 seçenek)
10. `Önerilen Sonraki Adımlar` (İlk adımdan sonrakiler, sıralı)
11. `Güven (Confidence)` (Yüksek/Orta/Düşük + Neden)
12. `Yürütme Güvenilirliği` (live/degraded/offline koltuk sayıları ve uyarılar)

Asla anlaşmazlıkları gizleme. Asla sahte bir fikir birliği (konsensüs) yaratma.

**Başkan yedeği**: Eğer Başkan çağrısı başarısız olursa, koordinatör nihai kararı doğrudan sentezler ve not düşer: `Başkan: <isim> (BAŞARISIZ — koordinatör tarafından sentezlendi)`.

### Adım 6: Hata (Fallback) Durumu

Eğer `invoke_agent` kullanılamıyorsa veya çok fazla koltuk çöktüyse, yerel bir simüle konsey çalıştır:

- Seçilen her persona dosyasını oku.
- Her üye için açıkça `[Simüle Edildi]` etiketli çıktılar üret.
- Aynı tur yapısını koru.
- Neden yedeğe düşüldüğünü açıkça belirt (`invoke_agent kullanılamıyor`, `zaman aşımı`, veya `koltuk hataları`).

### Adım 7: Oturum Metadatası

Nihai karar (verdict) verildikten sonra, `schema_version: 1` içeren bir `Oturum Metadatası` (Session Metadata) bloğu ekle. İçeriği: `mod`, `panel_boyutu`, `calistirilan_turlar`, `kullanilan_araclar`, `hata_durumu` ve varsa tahmin edilen süre/token miktarları. Blok `---` ile ayrılmalıdır.
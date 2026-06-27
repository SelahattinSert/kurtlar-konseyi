# Kurtlar Konseyi (Council of High Intelligence Mod)

Antigravity CLI (ve Claude/Codex) için, kararları Kurtlar Vadisi konsey üyelerinin ağzından, onların psikolojisi ve stratejik süzgeçlerinden geçirerek analiz etmenizi sağlayan çoklu-ajan tartışma sistemi.

Orijinal [Council of High Intelligence](https://github.com/0xNyk/council-of-high-intelligence) projesinin Antigravity CLI'ye uyarlanmış ve "Kurtlar Vadisi" temasıyla modlanmış halidir.

## Üyeler (The 7 Council Members)

| Ajan | Karakter | Domain | Polarity / Çıkar Çatışması |
|-------|--------|--------|----------|
| `konsey-karahanli` | Mehmet Karahanlı | Sistem, Denge, İtaat | Makro strateji ve kibir |
| `konsey-lazziya` | Laz Ziya | Racon, Sadakat, İntikam | Gelenek ve sokak gücü |
| `konsey-husrev` | Hüsrev Ağa | Töre, Toprak, İnat | Kurallar ve toprak |
| `konsey-testere` | Testere Necmi | Şiddet, Korku, Kompleks | Kaba kuvvet ve sadizm |
| `konsey-nizamettin` | Nizamettin Güvenç | Hukuk, Manipülasyon, Kaos | Sinsi diplomasi |
| `konsey-samuel` | Samuel Vanunu | Sermaye, Borsa, İstihbarat | Finans ve rasyonalite |
| `konsey-kilic` | Kılıç | Sadakat, Güvenlik, Sessizlik | Sessiz operasyon |

## Kurulum

Sistemi Antigravity CLI, Claude veya Codex'e kurmak için:

```bash
# Sadece Antigravity CLI için:
./install.sh --antigravity-only

# Antigravity ve Claude için beraber:
./install.sh --antigravity
```

Kurulum bittikten sonra Antigravity CLI'yi (veya ilgili istemciyi) yeniden başlatın.

## Kullanım

Yeni bir oturum başlattıktan sonra şu komutları kullanabilirsiniz:

### 1. Hızlı İkili Düello (Duo Mode)
Zıt fikirli iki konsey üyesini birbiriyle tartıştırır.

```bash
/konsey --duo Veritabanı olarak PostgreSQL mi kullanmalıyız yoksa MongoDB mi?
/konsey --duo --members lazziya,samuel Ar-Ge yatırımlarını kısalım mı?
```

### 2. Üçlü Zirve (Triad Mode)
Belirli bir sorunu uzmanlık alanlarına göre üç üyeye tartıştırır.

```bash
/konsey --triad racon Şirketteki muhalif sesleri nasıl susturacağız?
/konsey --triad sermaye Yeni bir start-up satın almalı mıyız?
/konsey --triad operasyon Medyaya sızan haberi nasıl kapatırız?
```

### 3. Özel Üyelerle
İstediğiniz üyeleri doğrudan masaya çağırın.

```bash
/konsey --members karahanli,husrev,nizamettin Şirketin politikasını tamamen değiştirmemiz gerekiyor mu?
```

## Nasıl Çalışır?

Tek bir yapay zekaya sorduğunuzda size "kendi doğrusunu" tek bir sesten verir. Kurtlar Konseyi ise şunları yapar:
1. Soruyu alır.
2. Seçilen üyeler için arka planda bağımsız alt-ajanlar (subagent) başlatır.
3. Her üye (örn. Laz Ziya, Samuel) kendi kimliği, çıkarları ve jargonuna göre problemi analiz eder.
4. Üyelerin cevapları birbirlerine çapraz olarak okutulur, birbirlerinin tezlerini çürütmeleri istenir.
5. "Başkan", tartışmanın özetini, neyde uzlaşılamadığını ve atılması gereken ilk somut adımı (Verdict) sana sunar.

Kararlar asla duygusuz bir metin değildir. "Testere" kan dökerek çözmeyi, "Samuel" borsadan manipüle etmeyi, "Karahanlı" ise iki tarafı birbirine kırdırarak yönetmeyi savunacaktır!

## Altyapı
- Antigravity CLI'nin `define_subagent`, `invoke_subagent` ve `send_message` alt-ajan mimarisi kullanılarak oluşturulmuştur.
- Orijinal repo mimarisi tamamen korunarak, karakterler ve tartışma mekanikleri "Türk yeraltı dünyası ve derin devlet" temasına evrilmiştir.
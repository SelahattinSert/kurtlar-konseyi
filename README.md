# Kurtlar Konseyi

![Kurtlar Konseyi](assets/header.jpeg)

Kararları Kurtlar Vadisi konsey üyelerinin ağzından, onların psikolojisi ve stratejik süzgeçlerinden geçirerek analiz etmenizi sağlayan çoklu-ajan tartışma sistemi.

Orijinal [Council of High Intelligence](https://github.com/0xNyk/council-of-high-intelligence) projesinin "Kurtlar Vadisi" temasıyla modlanmış halidir. Claude Code, Codex, Antigravity, Cursor, Copilot, Gemini CLI, OpenCode ve yetenek (skill) okuyabilen diğer yapay zekâ ajanları için tasarlandı.

## Üyeler (The 7 Council Members)

| Ajan | Karakter | Masadaki işi | Nasıl konuşur |
|-------|--------|--------|----------|
| `konsey-karahanli` | Mehmet Karahanlı | Resmin bütünü ve hüküm | Alçak sesle sorar, en son konuşur, tartışmayı bitirir |
| `konsey-lazziya` | Laz Ziya | Hak, itibar ve zamanlama | Nazik ve ağır; soruyla köşeye sıkıştırır, yürünecek vakti bekler |
| `konsey-husrev` | Hüsrev Ağa | Hafıza ve bağımsızlık: malın sahibi kim? | Kıssa anlatır, güldürürken vurur |
| `konsey-testere` | Testere Necmi | İcra: kim, neyi, ne zaman bitiriyor | Kısa, soğuk, marangoz gibi ölçülü |
| `konsey-nizamettin` | Nizamettin Güvenç | Kural, kayıt ve görünüş | Pürüzsüz ve kibar; masum sorusuna dikkat |
| `konsey-samuel` | Samuel Vanunu | Para, risk ve dış dünya | Soğuk, alaycı, rakamla konuşur |
| `konsey-kilic` | Kılıç | Emniyet, ilişkiler ve geri dönüş yolu | Az konuşur, tutmayan ayrıntıyı sorar |

## Kurulum

```bash
git clone https://github.com/SelahattinSert/kurtlar-konseyi.git
cd kurtlar-konseyi
./install.sh
```

Bu kadar. Betik konseyi ortak yetenek klasörüne (`~/.agents/skills`) kurar; bilgisayarında Claude Code veya Antigravity varsa onlara da kurar. Sonra yapay zekâ aracını yeniden başlat.

| Kullandığın araç | Komut |
|---|---|
| Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode, Windsurf, Cline, Goose, Amp, Qwen Code ve `~/.agents/skills` okuyan diğerleri | `./install.sh --universal` |
| Claude Code | `./install.sh --claude` |
| Antigravity | `./install.sh --antigravity` |
| Hepsi birden | `./install.sh --all` |
| Kendi yetenek klasörü olan başka bir ajan | `./install.sh --target ~/.kiro/skills` |
| Yalnız tek bir proje | `./install.sh --project ~/projem` |
| Dosya okuyamayan bir sohbet | `./install.sh --print > konsey.txt`, sonra metni sohbete yapıştır |

Depoyu indirmeden de kurulur; araç, bilgisayarındaki yapay zekâ ajanlarını kendi bulur:

```bash
npx skills add SelahattinSert/kurtlar-konseyi
```

Alt ajan başlatabilen araçlarda her üye ayrı bir ajandır. Başlatamayanlarda aynı model üyeleri sırayla konuşturur ve bunu açıkça yazar.

## Kullanım

Yeni bir oturumda şu komutları yaz. Aracında komut yoksa düz yaz: "konseyi topla: ...".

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
2. Seçilen üyeler için, araç destekliyorsa bağımsız alt ajanlar (subagent) başlatır.
3. Her üye (örn. Laz Ziya, Samuel) kendi kimliği, çıkarları ve jargonuna göre problemi analiz eder.
4. Üyelerin cevapları birbirlerine çapraz olarak okutulur, birbirlerinin tezlerini çürütmeleri istenir.
5. "Başkan", tartışmanın özetini, neyde uzlaşılamadığını ve atılması gereken ilk somut adımı (Verdict) sana sunar.

Kararlar asla duygusuz bir metin değildir. Testere yarım kalan işi kesip bitirmek ister, Samuel maliyeti masaya koyar, Hüsrev Ağa bir kıssayla hepsini durdurur, Karahanlı en son konuşur. Racon üslupta kalır; eline geçen hüküm sade ve uygulanabilirdir.

## Altyapı
- `SKILL.md` her ajanda çalışan ortak sürümdür. Claude Code, Codex ve Antigravity için onların kendi alt ajan araçlarını kullanan ayrı sürümler vardır.
- Üyelerin hayat hikâyesi, ilişkileri ve sesi `agents/` içindedir.
- Orijinal repo mimarisi tamamen korunarak, karakterler ve tartışma mekanikleri "Türk yeraltı dünyası ve derin devlet" temasına evrilmiştir.
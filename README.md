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

**Claude Code** (oturumun içinde):

```
/plugin install kurtlar-konseyi --marketplace SelahattinSert/kurtlar-konseyi
```

**Diğer yapay zekâ ajanları** (bilgisayarındakileri kendi bulur, Windows'ta da çalışır):

```bash
npx skills add SelahattinSert/kurtlar-konseyi
```

**Depoyu indirerek** (Linux ve macOS):

```bash
git clone https://github.com/SelahattinSert/kurtlar-konseyi.git
cd kurtlar-konseyi
./install.sh
```

Betik konseyi ortak yetenek klasörüne (`~/.agents/skills`) kurar; bilgisayarında Claude Code veya Antigravity varsa onlara da kurar. Bu yollardan yalnız birini kullan, sonra aracını yeniden başlat.

| İstediğin | Komut |
|---|---|
| Codex, Cursor, Gemini CLI, GitHub Copilot, OpenCode, Windsurf, Cline, Goose, Amp, Qwen Code ve `~/.agents/skills` okuyan diğerleri | `./install.sh --universal` |
| Claude Code | `./install.sh --claude` |
| Antigravity | `./install.sh --antigravity` |
| Kendi yetenek klasörü olan başka bir ajan | `./install.sh --target ~/.kiro/skills` |
| Yalnız tek bir proje | `./install.sh --project ~/projem` |
| Dosya okuyamayan bir sohbet | `./install.sh --print > konsey.txt`, sonra metni sohbete yapıştır |

## Kullanım

Yeni bir oturumda `/konsey` yaz. Aracında komut yoksa düz yaz: "konseyi topla: ...".

| Komut | Masada kim var | Tur |
|---|---|---|
| `/konsey Bu işe girelim mi?` | Konuya en uygun 3 üye | 3 |
| `/konsey --full Ortağın hissesini alalım mı?` | 7 üyenin hepsi | 3 |
| `/konsey --duo PostgreSQL mi, MongoDB mi?` | Zıt fikirli 2 üye | 3 |
| `/konsey --quick Bugün yayına çıkalım mı?` | 3 üye, kısa cevaplar | 2 |
| `/konsey --triad sermaye Yeni bir şirket alalım mı?` | Hazır üçlü: `racon`, `sermaye`, `operasyon`, `baris`, `kaos`, `gelenek`, `strateji` | 3 |
| `/konsey --members karahanli,husrev,nizamettin ...` | Senin seçtiklerin | 3 |
| `/konsey --full --mixed ...` | 7 üye, farklı yapay zekâ modellerinde | 3 |

`--mixed` sorunu bilgisayarındaki diğer yapay zekâ araçlarına da gönderir; hangi üyenin nereye gideceğini önce söyler. Daha çok örnek: [docs/ornek-oturumlar.md](docs/ornek-oturumlar.md).

## Nasıl Çalışır?

Tek bir yapay zekaya sorduğunuzda size "kendi doğrusunu" tek bir sesten verir. Kurtlar Konseyi ise şunları yapar:
1. Soruyu alır.
2. Seçilen üyeler için, araç destekliyorsa bağımsız alt ajanlar (subagent) başlatır.
3. Her üye (örn. Laz Ziya, Samuel) kendi kimliği, çıkarları ve jargonuna göre problemi analiz eder.
4. Üyelerin cevapları birbirlerine çapraz olarak okutulur, birbirlerinin tezlerini çürütmeleri istenir.
5. "Başkan", tartışmanın özetini, neyde uzlaşılamadığını ve atılması gereken ilk somut adımı (Verdict) sana sunar.

Kararlar asla duygusuz bir metin değildir. Testere yarım kalan işi kesip bitirmek ister, Samuel maliyeti masaya koyar, Hüsrev Ağa bir kıssayla hepsini durdurur, Karahanlı en son konuşur. Racon üslupta kalır; eline geçen hüküm sade ve uygulanabilirdir.

## Altyapı
- Alt ajan başlatabilen araçlarda her üye, hükmü yazan başkan da dahil, ayrı bir ajandır. Başlatamayanlarda aynı model üyeleri sırayla konuşturur ve bunu açıkça yazar.
- Bütün araçlar aynı yönergeyi kullanır: [skills/konsey/SKILL.md](skills/konsey/SKILL.md). Üyelerin hayat hikâyesi, ilişkileri ve sesi [skills/konsey/agents](skills/konsey/agents) içindedir.
- Belirli bir modele bağlı değildir; her araç kendi güncel modelini kullanır.
- Üyeler yalnız okur ve tartışır, dosyalarını değiştirmez.

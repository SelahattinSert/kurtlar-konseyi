# Kurtlar Konseyi - Proje Yönergeleri

Bu dosya, Kurtlar Konseyi (Council of High Intelligence) modifikasyonu için temel kuralları ve sistemin çalışma prensiplerini içerir.

## Dosya Yapısı

- `agents/konsey-*.md` — 7 konsey üyesinin persona dosyaları. Her biri YAML frontmatter (isim, açıklama, model vb.) içerir.
- `install.sh` — Yeteneği (skill) Antigravity CLI (`~/.gemini/config/`), Claude Code (`~/.claude/`) ve Codex (`~/.codex/`) dizinlerine, ortak `~/.agents/skills` klasörüne veya seçilen klasöre kurar.
- `SKILL.antigravity.md` — Antigravity CLI için özel olarak yazılmış koordinatör yeteneği (`define_subagent`, `invoke_subagent` ve `send_message` kullanır).
- `SKILL.md` — Her yapay zekâ ajanında çalışan ortak koordinatör yeteneği.
- `SKILL.claude.md` — Claude Code için koordinatör yeteneği.
- `SKILL.codex.md` — Codex için koordinatör yeteneği.
- `configs/` — (Opsiyonel) Özel model veya API yönlendirme şablonları.
- `scripts/` — Sağlayıcı tespiti ve simülasyon kontrol betikleri.

## Geliştirme ve Test

- Ajan dosyalarında (`agents/konsey-*.md`) değişiklik yaparsanız, bu değişikliklerin geçerli olması için kurulum betiğini (`./install.sh`) tekrar çalıştırmalısınız.
- Ajan dosyalarındaki zorunlu yapı: `IDENTITY`, `GROUNDING PROTOCOL`, `WHAT YOU SEE AND WHAT YOU MISS`, `RELATIONS WITH THE COUNCIL`, `ANALYTICAL METHOD`, ve `OUTPUT FORMAT (WHEN DELIBERATING)`. Bu başlıklar koordinatör tarafından okunup işlenir, bu yüzden değiştirilmemelidir.

## Antigravity CLI Entegrasyonu

Bu proje, Antigravity CLI'nin durumlu (stateful) alt ajan mimarisine uyarlanmıştır.
- Koordinatör, konsey üyelerini tanımlamak ve başlatmak için `define_subagent` ve `invoke_subagent` araçlarını kullanır.
- Görüşmelerin devamlılığı ve turlar arası iletişim `send_message` aracıyla durumlu (stateful) olarak sürdürülür.
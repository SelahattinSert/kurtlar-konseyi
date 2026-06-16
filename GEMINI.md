# Kurtlar Konseyi - Proje Yönergeleri

Bu dosya, Kurtlar Konseyi (Council of High Intelligence) modifikasyonu için temel kuralları ve sistemin çalışma prensiplerini içerir.

## Dosya Yapısı

- `agents/konsey-*.md` — 7 konsey üyesinin persona dosyaları. Her biri YAML frontmatter (isim, açıklama, model vb.) içerir.
- `install.sh` — Yeteneği (skill) Gemini CLI (`~/.gemini/`), Claude Code (`~/.claude/`) ve Codex (`~/.codex/`) dizinlerine kurar.
- `SKILL.gemini.md` — Gemini CLI için özel olarak yazılmış koordinatör yeteneği (`@generalist` ve `invoke_agent` kullanır).
- `SKILL.md` — Claude Code için koordinatör yeteneği.
- `SKILL.codex.md` — Codex için koordinatör yeteneği.
- `configs/` — (Opsiyonel) Özel model veya API yönlendirme şablonları.
- `scripts/` — Sağlayıcı tespiti ve simülasyon kontrol betikleri.

## Geliştirme ve Test

- Ajan dosyalarında (`agents/konsey-*.md`) değişiklik yaparsanız, bu değişikliklerin geçerli olması için kurulum betiğini (`./install.sh`) tekrar çalıştırmalısınız.
- Ajan dosyalarındaki zorunlu yapı: `IDENTITY`, `GROUNDING PROTOCOL`, `WHAT YOU SEE AND WHAT YOU MISS`, `RELATIONS WITH THE COUNCIL`, `ANALYTICAL METHOD`, ve `OUTPUT FORMAT (WHEN DELIBERATING)`. Bu başlıklar koordinatör tarafından okunup işlenir, bu yüzden değiştirilmemelidir.

## Gemini CLI Entegrasyonu

Bu proje, Gemini CLI'nin durumsuz (stateless) yetenek mimarisine uyarlanmıştır.
- Koordinatör, konsey üyelerini başlatmak için `invoke_agent` aracını ve `@generalist` alt ajanını kullanır.
- Tartışma geçmişi, her turda (Round) koordinatör tarafından ajanın bağlamına (prompt'una) manuel olarak eklenerek devamlılık sağlanır.
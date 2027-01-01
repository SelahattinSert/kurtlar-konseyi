# Changelog

All notable changes to this project will be documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
This project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [2.0.0] - 2027-01-01

### Changed
- One protocol for every host: the Claude Code, Codex and Antigravity variants are merged into `skills/konsey/SKILL.md` with short host notes. The Claude Code version shrinks from about 6,000 to 1,600 words
- No pinned model names: each host and each external tool uses its own current model. Council members in Claude Code inherit the session's model instead of always using Opus
- Seating members on several providers is now opt-in (`--mixed` or `--models`) and announced before anything is sent
- Members get read-only tools in Claude Code
- `--codex` now installs to the shared `~/.agents/skills` directory, which Codex reads
- Members argue from their own job at the table instead of all listing the same points, and verdicts stay under 500 words with dated kill criteria
- Each member closes with a vote and a confidence; less than two thirds is reported as a split

### Added
- Claude Code plugin and marketplace manifests
- `references/mixed-models.md`, with prompts passed through files instead of the command line, and Antigravity as a provider
- Installer rejects an option given as a path and points out older copies

### Removed
- Automatic provider routing, tier tables, the NVIDIA NIM seats and `--copy-configs`, `--dry-route`, `--no-auto-route`, `--chairman`

### Fixed
- The old Claude Code table still described the members with their previous, flat traits
- External seats ran with automatic approval; they are now read-only

## [1.2.0] - 2027-01-01

### Changed
- Rewrote six council members (Karahanlı, Laz Ziya, Hüsrev Ağa, Testere Necmi, Nizamettin, Kılıç) around their whole story, not only the council scenes: past, family, losses, work outside the table and how these shape their judgement. Each has a distinct job, voice, relations and blind spots. Samuel is unchanged
- `SKILL.md` is now the universal skill; the Claude Code protocol moved to `SKILL.claude.md`
- Every client uses the same name, `/konsey`, and installs to `skills/konsey`
- `install.sh` without arguments installs to the shared `~/.agents/skills` directory, plus Claude Code and Antigravity when present. `--codex` and `--antigravity` now install only what they name
- New cover image and Turkish demo session pack

### Added
- Universal skill that works with or without sub-agents, for any agent that reads Agent Skills
- Installer targets `--universal`, `--claude`, `--all`, `--project DIR`, `--target DIR`, and `--print` for chats that cannot read files
- `AGENTS.md` for agents opened in this repository
- Voice contract in all skills: personas are always passed in full, samples are never copied, members do not know each other's secrets, and advice to the user stays practical and lawful
- `configs/` with the routing defaults and seat template the skills refer to
- Checks for leftover upstream names, persona structure and a real install for every target, plus a GitHub Actions workflow

### Fixed
- `install.sh` and the helper scripts were not executable, so the documented install command failed
- The Claude Code skill looked for `council-*` agent files that are never installed
- The Antigravity skill dropped the voice and relations sections when it created members

## [1.1.0] - 2026-05-21

### Added
- `SKILL.codex.md` — dedicated Codex council coordinator
- Codex install support in `install.sh` (`--codex`, `--codex-only` flags) with reliability hardening
- NVIDIA NIM provider support (`configs/provider-model-slots.nim.example.yaml`) — auto-detection via `NVIDIA_API_KEY`
- Round 2 cross-examination anonymization — peer Round 1 outputs are masked behind stable `Member A/B/C` labels in full and quick modes (Choi et al., arXiv:2510.07517; Karpathy `llm-council`)
- Anti-conformity directive — Round 2 prompts in all three modes now require members to name the specific flaw in their earlier argument before updating; defends correct prior positions against social pressure (Cui et al., Free-MAD, arXiv:2509.11035)
- Explicit Chairman role — synthesis (STEP 7, QUICK STEP 3, DUO STEP 4) is performed by a named model selected via STEP 1.7; new `--chairman <name>` flag, `chairman_defaults:` block in `configs/auto-route-defaults.yaml`, and a hard constraint that Chairman cannot be a panel member
- Verdict actionability sections — `Acceptable Compromises`, `Kill Criteria`, `Concrete Next Step` are now required in every verdict (full mode); quick and duo modes require subsets per the per-mode policy
- `openai_compatible_api` provider archetype — fifth dispatch path alongside subagent / codex_exec / gemini_cli / ollama_run; routes NIM seats (and future Together / Fireworks / vLLM) via `/chat/completions` with credentials resolved from `api_key_env` at runtime
- Session Metadata block (`schema_version: 1`) — appended to every verdict with `mode`, `panel_size`, `rounds_run`, `tools_used`, `provider_count`, `fallbacks_triggered`, plus best-effort token / duration estimates
- CI hardening — `.gitattributes` for LF normalization, `.github/workflows/lint.yml` (shellcheck + markdownlint), `.github/workflows/release.yml` (tarball + auto release notes from CHANGELOG on `v*.*.*` tag), `CHANGELOG.md` itself

### Changed
- README updated with header image, quickstart, and open-source best practices

### Fixed
- Dead code in `scripts/council-simulation-checklist.sh` that tripped ShellCheck SC2317 under CI

## [1.0.0] - 2026-03-30

### Added
- 18 council member personas: Aristotle, Socrates, Sun Tzu, Ada Lovelace, Marcus Aurelius, Machiavelli, Lao Tzu, Feynman, Torvalds, Musashi, Watts, Karpathy, Sutskever, Kahneman, Meadows, Munger, Taleb, Rams
- 3-round structured deliberation protocol: Problem Restate Gate → Blind Analysis → Cross-Examination → Crystallization → Verdict
- Post-round enforcement scan: dissent quota, novelty gate, agreement check (>70% triggers mandatory counterfactual), evidence labeling, anti-recursion rule
- Quick mode (2-round), Duo mode (2-member deliberation), pre-defined triads by domain
- Multi-provider auto-detection (`scripts/detect-providers.sh`) — routes council members across Claude, Codex (OpenAI), and Ollama
- Execution profiles (`configs/auto-route-defaults.yaml`) and simulation checklist (`scripts/council-simulation-checklist.sh`)
- Provider model slot template (`configs/provider-model-slots.example.yaml`)

### Fixed
- Default OpenAI model for Codex set to `gpt-5.4` (E2E test found o3/o4-mini unavailable on standard ChatGPT accounts)

[Unreleased]: https://github.com/SelahattinSert/kurtlar-konseyi/commits/master
[1.2.0]: https://github.com/SelahattinSert/kurtlar-konseyi/pull/2
[1.1.0]: https://github.com/0xNyk/council-of-high-intelligence/releases/tag/v1.1.0
[1.0.0]: https://github.com/0xNyk/council-of-high-intelligence/releases/tag/v1.0.0

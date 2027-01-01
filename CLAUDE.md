# Kurtlar Konseyi

## Architecture

- `SKILL.md` — universal coordinator protocol; names no product-specific tool, works with or without sub-agents
- `SKILL.claude.md` — Claude Code protocol with execution sequence, modes, and verdict templates
- `SKILL.codex.md`, `SKILL.antigravity.md` — client-specific protocols
- `AGENTS.md` — short entry point for any other agent opened in this repository
- `agents/konsey-*.md` — 7 member personas with YAML frontmatter
- `install.sh` — installs to `~/.agents/skills`, Claude Code, Antigravity, Codex, or any directory; `--print` emits one document
- `configs/` — provider/model routing templates
- `demos/` — example prompts and scoring rubric
- `scripts/` — validation checklist

## Conventions

### Agent files
- Required headings, in this order: `IDENTITY`, `GROUNDING PROTOCOL`, `WHAT YOU SEE AND WHAT YOU MISS`, `RELATIONS WITH THE COUNCIL`, `ANALYTICAL METHOD`, `OUTPUT FORMAT (WHEN DELIBERATING)`
- Persona text is Turkish. Each member needs a distinct job at the table, a distinct voice and a list of things they never do
- Sample passages are original and show style only; do not paste dialogue from the series
- `IDENTITY` holds the life story (`## Hikâyen`). Members sit at the table while all seven are alive: no foreknowledge of their own or others' deaths
- Do not change `agents/konsey-samuel.md` without asking the repository owner

### SKILL.claude.md
- Coordinator instructions are an **execution sequence** with numbered STEPs and `[CHECKPOINT]`/`[VERIFY]` markers
- Three modes: full (3-round), quick (2-round), duo (dialectic)
- Reference tables (triads, profiles, polarity pairs) are below the execution sequence, not mixed in

### Testing
- Always run `./scripts/council-simulation-checklist.sh` after changes
- Always run `./install.sh --dry-run` to verify installation
- Test at least one mode (full/quick/duo) after protocol changes

### Style
- Keep agent prompts tight — no filler sentences
- Grounding protocols use specific constraints ("maximum 2 analogies", "3-level depth limit"), not vague guidance
- Protocol changes that affect every client belong in all four SKILL files
- The Voice Contract in each SKILL file applies to every member, including external providers: never trim the persona

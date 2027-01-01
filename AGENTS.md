# Kurtlar Konseyi

A council of seven Kurtlar Vadisi characters that debates a decision and returns a verdict.

To run the council ("/konsey ...", "konseyi topla"), follow [skills/konsey/SKILL.md](skills/konsey/SKILL.md). The rest of this file is for changing the repository.

## Layout

- `skills/konsey/SKILL.md`: the one protocol for every host. Host differences go in its "Host notes", nowhere else
- `skills/konsey/agents/konsey-*.md`: the seven personas
- `skills/konsey/references/`: detail loaded only when needed (mixed models)
- `.claude-plugin/`: Claude Code plugin and marketplace manifests
- `install.sh`: copies the skill to each host; `--print` emits one document
- `docs/ornek-oturumlar.md`: example questions and a scoring guide

## Personas

- Required headings, in this order: `IDENTITY`, `GROUNDING PROTOCOL`, `WHAT YOU SEE AND WHAT YOU MISS`, `RELATIONS WITH THE COUNCIL`, `ANALYTICAL METHOD`, `OUTPUT FORMAT (WHEN DELIBERATING)`
- Persona text is Turkish. Each member needs a distinct job at the table, a distinct voice and a list of things they never do
- `IDENTITY` holds the life story (`## Hikâyen`). Members sit at the table while all seven are alive: no foreknowledge of their own or others' deaths
- Sample passages are original and show style only; do not paste dialogue from the series
- Do not change `konsey-samuel.md` without asking the repository owner

## Rules

- Keep `SKILL.md` under 2000 words: it is loaded whole every time the council meets
- Do not pin model names; each host uses its own current model
- Run `./scripts/check.sh` after every change, and try at least one real session after changing the protocol

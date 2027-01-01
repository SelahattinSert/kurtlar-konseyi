# Mixed models

Read this only for `--mixed` or `--models`. Seating members on different models makes their agreement stronger evidence, but it is slower, and the question is sent to every provider involved.

1. Run `scripts/detect-providers.sh` from the skill folder. It prints JSON with the command-line AI tools found here. Found does not mean signed in.
2. With `--models`, use the seat file ([example](seats.example.yaml)). Otherwise spread the members evenly over the host and the tools found, and keep opposed members apart: karahanli/lazziya, samuel/lazziya, nizamettin/testere, karahanli/husrev, kilic/testere.
3. Tell the user which provider each seat goes to **before** sending anything. If the problem contains private files, secrets or personal data, ask first.
4. Leave the model out unless the user or the seat file names one: each tool then uses its own current default.

## Calling a seat

Write the full prompt (persona, Voice Contract, problem, round) to a temporary file with your file-writing tool, never by pasting it into a shell command. Call from an empty temporary directory, read-only, with a 180-second limit:

| Provider | Command |
|---|---|
| Codex | `codex exec --skip-git-repo-check --ephemeral -s read-only - < prompt.txt` |
| Claude Code | `claude -p --tools "" < prompt.txt` |
| Antigravity | `agy --mode plan --print="$(cat prompt.txt)"` |
| Gemini CLI | `gemini --approval-mode plan -p "" < prompt.txt` |
| Ollama | `ollama run MODEL < prompt.txt` (a model from `ollama list`) |

These calls keep no memory: send the persona and the transcript again every round. Delete the temporary files at the end.

If a call fails, times out or returns nothing, run that seat on the host, say so, and do not use that provider again in this session. Record `provider_count` and the fallbacks in the session metadata. Prefer a Chairman from a provider that has no seat.

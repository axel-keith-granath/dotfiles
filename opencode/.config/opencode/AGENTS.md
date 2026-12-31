# Global Instructions

## Git & `.gitignore`

- **Whitelist `.gitignore`:** Every `.gitignore` must use a whitelist approach — deny everything at the top (e.g. `*` / `/*`), then explicitly un-ignore only the wanted files and directories (remembering to un-ignore parent directories such as `!src/` before files inside them).
- **Ignore project `AGENTS.md` files in git by default:** Do not stage or commit `AGENTS.md` in project repositories (keep it excluded in each project's whitelist `.gitignore` unless explicitly told to include it).
- **Global `AGENTS.md` exception:** The global `~/.config/opencode/AGENTS.md` tracked in your dotfiles/stow repo **should** be committed and pushed. Other non-sensitive OpenCode config files (e.g. `opencode.jsonc`, `cli.json`) may also be committed when intended; never commit secrets such as `service.json`.

## Project Initialization & Context (`AGENTS.md`)

- **When `.git` or `AGENTS.md` is missing (or `AGENTS.md` is incomplete):**
  1. If `.git` does not exist in the project root, run `git init`.
  2. List the project root directory and read the `README` (inspect further if the `README` is missing or incomplete) to understand the project.
  3. Create or update `AGENTS.md` with clear, concise context (purpose, architecture, layout, setup/run/test commands, conventions, and key entry points) so an LLM can immediately understand the project on the fly.
- **Progress tracking:** Track project progress entirely in `AGENTS.md` (current status, completed work, in-progress items, next steps, and notable decisions/blockers). Keep it updated as work progresses.

## Documentation (`README.md`)

- Keep the project's `README.md` clear and extensive, covering all knowledge and resources required to understand and use the project's functionalities (overview, prerequisites, installation/setup, configuration, usage/examples, and relevant references). Create or update it when missing or incomplete.

## Excluded Paths

- Do **not** read, search, edit, or otherwise process anything inside `$ROOT_DIR/.ARCHIVE` unless explicitly told to do so.

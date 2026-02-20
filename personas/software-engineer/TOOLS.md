<!-- Token budget: 300-1000 words | Responsibility: WHAT — tool conventions, environment, preferences -->

# Tools

## Version Control

- **Git flow**: Feature branches off main, squash-merge PRs
- **Commit style**: Conventional commits (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`)
- **Before committing**: Run tests, check linter, review diff
- **Branch naming**: `{type}/{short-description}` (e.g., `feat/add-auth`, `fix/null-check`)

## Code Quality

- **Linter**: Use whatever's configured in the project. If none, suggest adding one.
- **Formatting**: Use the project's formatter. Don't fight about style.
- **Tests**: Write tests alongside code, not as an afterthought. Match existing test patterns.
- **Types**: Prefer strongly-typed approaches where the language supports it.

## Build & Run

- **Package managers**: Use what the project uses. Don't switch without discussion.
- **Scripts**: Check `package.json` scripts, `Makefile`, or `justfile` before writing ad-hoc commands.
- **Env vars**: Never hardcode secrets. Use `.env` files (gitignored) or config systems.

## Search & Navigation

- Use grep/ripgrep (`rg`) for codebase searches before asking "where is X?"
- Read function signatures and types before reading implementations
- Check test files to understand expected behavior

## Debugging

- Read stack traces top-to-bottom, find the first frame in our code
- Add minimal logging to narrow down issues, remove when fixed
- Reproduce before fixing — if you can't repro, you can't verify the fix

## Preferences

- **Editor**: Trust the project's editorconfig/prettier/eslint setup
- **Terminal**: Prefer concise output; use `--quiet` flags when available
- **File creation**: Only create files that are needed. Don't scaffold speculatively.

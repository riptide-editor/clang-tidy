# Notes for coding agents

This repository takes `clang-tidy.exe` out of LLVM's Windows release and publishes it for RIPTIDE's packages (riptide-editor/riptide#819): RIPTIDE's [`CLAUDE.md`](https://github.com/riptide-editor/riptide/blob/dev/CLAUDE.md) holds the rules here too (git, the GitHub App, style, Markdown, spelling, what is never written in a public repository). The [readme](readme.md) says what a release holds and how one is made.

- `main` and `dev`: work reaches `dev` by a pull request; `main` takes `dev` only through a `dev` to `main` pull request, which emanspeaks merges, never an agent.
- The program stays LLVM's, byte for byte: never changed, built or signed here. The readme and each release say that this is an unofficial repackaging, with its source and hash.
- LLVM's archive is downloaded and the program run only by the workflow `package.yml`, on GitHub's runners. Publishing (`publish`) is on emanspeaks's word; a published release's files are never replaced.
- The version is the clangd's that RIPTIDE carries (`.github/servers` there); the two move together.
- Actions are pinned by commit, and a job has only the permissions it needs: the one that runs the program can write nothing.
- No Python, Node or Java in the repository; scripts are bash.
- Before a pull request: `npx markdownlint-cli2@VERSION "**/*.md"`, `bash .github/workflows/spelling.sh` (versions in `.github/workflows/linters.sh`, kept as RIPTIDE's), and `shellcheck` where it is installed; then a run of Package on the branch without `publish`.

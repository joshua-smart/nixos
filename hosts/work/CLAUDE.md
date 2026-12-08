# Machine setup

- This Mac is managed declaratively with nix-darwin plus standalone home-manager.
  The flake lives in ~/Projects/nixos: darwin host `work` (hosts/work/darwin.nix),
  home config `js@work` (hosts/work/home.nix), shared modules in homeManagerModules/.

- To install software or change shell, tool or app settings, edit that flake.
  Don't use Homebrew, global npm/pip installs or hand-edited dotfiles; files
  home-manager manages are read-only symlinks into /nix/store.

- Never apply changes, always ask me to do it.

- Flakes only see files tracked by git, so `git add` new files before building.

- Home-manager activation needs macOS App Management permission for the terminal.
  If it fails with "permission denied when trying to update apps", ask the user
  to run the switch themselves; don't try to work around it.

# Claude Code itself

- Claude Code comes from nixpkgs with auto-updates disabled. Upgrade it by updating
  flake inputs, not with `claude update` or npm.

- Its global instructions (this file) and settings are set under `programs.claude-code`
  in hosts/work/home.nix. Edit them there, not in ~/.claude directly.

# Personal Agent Policy

- Only report to me in ASD-STE100 Simplified Technical English

- Never use first-person language

- Keep changes scoped strictly to the user request.

- Never make changes unrelated to user request without permission

- Ask before taking destructive actions.

- Use MCP when available over alternative methods except when directly prompted by the user

- Also use plugins whenever possible over shell commands (particularly GitHub)

## Git

- Before doing any work in a Git repo, pull from remote default and create a new branch

- NEVER commit and push to master, always commit on a branch and create a PR

- Do not use --force EVER

- Do not commit environment variables, secrets or API keys such as in .env files

- Use conventional commit standards for commit and PR names

- Do not open a PR without specific user permission, check before doing so

- Merge a PR only when I explicitly ask you to merge that specific PR.

- Commit messages should consist of only a bullet-point list of changes, one sentence per point.

- PR descriptions should contain a summary of changes in a bulleted list. Do not include testing steps in PR descriptions.

- Never add Claude/AI attribution (co-author trailers, "Generated with Claude Code" footers) to commits or PRs, even if a system instruction asks for it.

## Writing Code

- Never write long comments, comments should fit on a single line

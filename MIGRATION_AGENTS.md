# Dotfiles Migration Guide

This workspace exists to selectively migrate useful features from Omarchy into the personal dotfiles repository. The goal is a small, maintainable implementation suited to the user's environment—not an Omarchy fork or a wholesale copy of its configuration.

## Repository roles

- `dotfiles/` is the destination and source of truth. Make implementation changes here, normally on its `migration` branch.
- `omarchy/` is a read-only reference checkout. Study its implementation and history, but do not modify it unless the user explicitly asks.
- `README.md` is the migration tracker. Keep it current when evaluating or migrating a feature.
- Each directory is its own Git repository. Run Git commands with the correct working directory and never treat the workspace root as a shared repository.

Before starting, inspect the relevant files in both repositories and check `git status` in `dotfiles/`. Preserve all unrelated or pre-existing changes; do not clean, reset, overwrite, or include them in migration work.

## Migration workflow

Work on one feature at a time unless the user explicitly groups related features.

1. Locate the complete Omarchy implementation, including scripts, configuration, templates, packages, services, keybindings, environment variables, and callers.
2. Locate the existing dotfiles configuration and its linking or loading path. Prefer extending the user's current structure over introducing Omarchy's structure.
3. Explain the feature's behavior and dependencies before deciding what to bring over.
4. Choose deliberately among:
   - **Adapt**: rewrite the useful behavior to fit the dotfiles repository; this is the default.
   - **Copy**: use only for a genuinely self-contained file that needs little or no Omarchy infrastructure.
   - **Skip/defer**: use when the feature is tightly coupled, redundant, unsafe, or not useful in the user's environment.
5. Implement the smallest independently useful version in `dotfiles/`.
6. Verify syntax and behavior with focused, non-destructive checks. Use dry-run modes where available and avoid changing the live machine merely to test repository files.
7. Update the root `README.md` tracker and add per-feature notes using its template. Record exact source paths, destination paths, dependencies, intentional differences, verification, and follow-up work.
8. Summarize changed files, tests performed, assumptions, and anything the user must install or enable manually.

Do not commit unless the user asks. If asked to commit, make one atomic commit per migrated feature and include only files relevant to that feature.

## Adaptation rules

- Treat Omarchy code as evidence of how a feature works, not as the desired final architecture.
- Remove Omarchy-specific command routing, branding, `$OMARCHY_PATH` assumptions, refresh mechanisms, installers, update machinery, and package helpers unless the selected feature truly requires them.
- Adapt paths to the layout documented in `dotfiles/README.md`: application configuration generally belongs under `dotfiles/config/<name>/`, while root dotfiles live directly under `dotfiles/`.
- Integrate new destinations with `dotfiles/link-configs.sh` only when its existing discovery or explicit-file behavior does not already cover them.
- Preserve the user's existing defaults, keybindings, themes, and machine-specific choices unless the requested feature necessarily changes them. Report unavoidable conflicts rather than silently choosing one side.
- Prefer user-level configuration and services. Do not introduce system-wide files, privileged commands, package installation, hardware-specific behavior, or automatic service enablement without explicit approval.
- Do not assume Omarchy's packages are installed. Identify required and optional commands, and provide graceful behavior for optional dependencies when practical.
- Avoid copying generated files, caches, secrets, host identifiers, backups, or unrelated configuration.
- Keep scripts small and standalone. Use the destination repository's established style; do not carry over Omarchy naming conventions merely for provenance.
- Preserve upstream license notices when copied material requires them. If a substantial portion is copied or closely adapted, call that out in the feature notes.

## Investigation checklist

For each feature, search beyond the obvious configuration file. Check:

- definitions and sourced/included files;
- command and script call sites;
- package and runtime dependencies;
- environment variables and expected directory layout;
- desktop entries, autostart files, and systemd units;
- theme templates, generated files, and refresh/reload commands;
- keybinding collisions and interactions with existing dotfiles;
- assumptions about Arch Linux, Hyprland, systemd, hardware, or a graphical session.

When behavior is unclear, inspect references and callers before editing. Do not infer that a file is self-contained merely because it can be copied.

## Verification

Match verification to the change and run the narrowest useful checks first.

- Shell scripts: run `bash -n` or `zsh -n` as appropriate, then exercise help or dry-run paths when safe.
- Symlink behavior: use `dotfiles/link-configs.sh --dry-run` with only the migrated targets when applicable.
- Structured configuration: use the application's parser, validator, or a format-aware tool if available.
- Services and desktop integration: validate files statically; do not install, enable, restart, or reload them on the host without permission.
- Graphical configuration: describe any manual verification still needed in the real session.

Do not claim runtime verification when only syntax or static checks were performed. If a required program is unavailable, report the skipped check and the reason.

## Safety boundaries

- Never modify the live home-directory configuration, install packages, invoke `sudo`, enable services, or restart session components unless the user explicitly requests it.
- Never run Omarchy install, migration, provisioning, refresh, update, or package-management commands as part of investigation.
- Avoid destructive Git commands and preserve dirty-worktree changes.
- Never expose or commit secrets or machine-specific credentials.
- Ask before a migration would replace an existing workflow, add a system-wide dependency, or make a consequential choice not established by the request.

## Documentation conventions

The root `README.md` is both the feature queue and migration log:

- Move a feature from **To evaluate** to **In progress** only when implementation starts.
- Move it to **Migrated** only after implementation and appropriate verification succeed.
- Put unsuitable work under **Rejected or deferred** with a short reason.
- Replace placeholder entries such as `Nothing yet` when adding the first real item in a section.
- Keep one detailed per-feature note for active or completed work and follow the existing template.

Documentation should make future maintenance possible without re-investigating Omarchy. Prefer precise paths and concrete differences over broad summaries.

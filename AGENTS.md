# Repository ownership

This checkout is **snapbot-live**. Before editing or committing, verify:

```powershell
git remote get-url origin
git branch --show-current
```

The remote must be `QingXu51820/snapbot-live`.

## Owned here

- `src/SnapAutoplayLauncher/`: Windows Forms control panel, plan editor,
  card-name indexes, wishlist UI, process launching, and launcher settings.
- `src/SnapDirectBridge/`: BepInEx bridge, Unity inspection, stable UI paths,
  mission/reward controls, card shop IDs and pin controls.
- Windows build scripts, packaging, and documentation specific to the live
  client.

## Never commit here

- `snapbot/`: Python engine, training, models, strategies, orchestration, or
  browser/IPC adapters owned by **snapbot-research**.
- `tests/` or `configs/` belonging to the research repository.
- Model checkpoints, training data, game catalog snapshots, personal match
  records, or `runs/` artifacts.

Bridge commands and launcher UI are owned here. Python code that consumes or
produces bridge commands belongs in **snapbot-research**.

## Cross-repository changes

When a feature changes both bridge/UI and Python behavior, make two commits in
the correct checkouts and cross-reference them. Do not modify or copy research
source here as a shortcut.

Before every commit:

```powershell
git diff --cached --name-only |
  Select-String '^snapbot/|^tests/|^configs/|^models/|^runs/'
```

Any match means the commit is probably in the wrong repository. Also verify the
remote immediately before pushing and never use `git push --force` to correct
ownership mistakes.

# Backlog

The not-yet-implemented work, one file per GitHub issue. `scripts/create-issues.sh`
turns these into issues (in file-name order) with labels and `depends on #N` links.

Front matter:

```md
---
title: feat(bar): workspace dots
labels: ready
depends: theme, svc-hyprland
---
```

- `labels`: `ready` when fully specified; `needs-alex` when it waits on an open
  question (the issue's Notes say which).
- `depends`: keys of earlier files (file name without the `NN-` prefix and `.md`).

Once the issues exist on GitHub, **GitHub is the source of truth**: edit issues
there, not here. To add new work later, add a file with the next number and run the
script again; existing titles are skipped.

Unblocking a `needs-alex` issue: answer the question (and record the decision in
`satsuma-design.md`, removing it from §6), then swap the label to `ready`.

# Demo recordings

The terminal recordings in the project README. They are scripted with
[VHS](https://github.com/charmbracelet/vhs), so they are regenerated, never edited by hand.

| Recording | Shows |
|---|---|
| [`01-setup.gif`](01-setup.gif) | Install, `doctor`, `init`, and a first full review of a service with no threat model. |
| [`02-pull-request.gif`](02-pull-request.gif) | A pull request that adds a route without its tenant check: amber, `explain`, then green once the fix and its bound test are in. |
| [`03-features.gif`](03-features.gif) | `impact`, `coverage` and `controls`. |

## Regenerate

```bash
docs/demo/record.sh                    # all three
docs/demo/record.sh 02-pull-request    # one
```

**You need:** `vhs` with `ttyd` and `ffmpeg`, git, and Python 3.10 or later with `pip` and `venv`.

`record.sh` builds a wheel from this checkout and installs it, so the recordings show the code in the
repository, not the last release. `setup-demo.sh` builds two throwaway git repositories from
[`examples/exports-api`](../../examples/exports-api) and
[`integration/fixtures`](../../integration/fixtures). Everything is created under `DEMO_DIR`
(default `/tmp/tsumikai-demo`). That path appears on screen in `tsumikai doctor`, so choose one you are
happy to publish.

Each tape writes a GIF here and an MP4 to `docs/demo/out/`, which git ignores.

## Change a recording

Edit the `.tape` file and run `record.sh`. If the demo change produces a different threat ID,
`record.sh` stops before recording. Take the new ID from `tsumikai check --json` and put it in
`02-pull-request.tape`.

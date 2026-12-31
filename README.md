# Zocker — Layered Image Build System

An educational **C/Linux** project exploring OverlayFS layers, chained build
caches, image manifests, namespaces and `chroot`.

Operating Systems · Sharif University of Technology · Winter 1404

[Architecture and implementation status](docs/architecture-and-status.md) ·
[Build and usage guide](docs/build-and-usage.md) ·
[Project report](docs/Zocker_Project_Report.pdf)

## What is included

- A reproducible checkout of the team C source through a pinned Git submodule.
- Single-stage `Zockerfile` interpretation with `FROM` or `BASEDIR`, `WORKDIR`,
  `RUN`, file-based `COPY`/`ADD`, `ARG` and `CMD`.
- OverlayFS-backed layers, chained cache keys and manifest-based image history.
- Image listing, removal and unused-layer pruning.
- A root Makefile and Linux compilation workflow.

**Implementation boundary:** the pinned source does not implement Docker-style
multi-stage builds (`FROM ... AS ...`, `COPY --from=...`), and `exec` is a stub.
Earlier README examples overstated these capabilities. The
[status guide](docs/architecture-and-status.md) records the source evidence and
other syntax limits. Zocker is a course prototype, not a Docker-compatible
production container runtime.

## Get the pinned source and compile

On Linux with GCC and Make:

```bash
git clone --recurse-submodules https://github.com/sarahghazavi/Zocker-Build-System-Winter-1404.git
cd Zocker-Build-System-Winter-1404
make
```

For an existing checkout, run `git submodule update --init --recursive` first.
The executable is `build/zocker`. Compilation does not invoke `sudo` or grant
file capabilities. `make clean` removes the generated executable.

The `zocker/` submodule points to the
[team source at `55f6a3f`](https://github.com/ArashGhavami/zocker/tree/55f6a3f095c1c94f8aac20e9bd20303b53a00993).
Do not use `git submodule update --remote` when reproducing this version.
GitHub may display **Makefile** as this wrapper repository's main language
because the C files are inside that submodule.

## Runtime example

Runtime work needs a Linux environment with OverlayFS and namespace support,
root privileges, `/tmp/zocker`, and a prepared Linux base filesystem or a
compatible Docker storage layout. Use a disposable Linux VM for experiments.

After building `example-image` using the prerequisites and recipe in the
[usage guide](docs/build-and-usage.md):

```bash
sudo ./build/zocker run --name example-run --base-image zimg:example-image
sudo ./build/zocker history example-image
sudo ./build/zocker images
```

The `--base-image zimg:...` argument selects a built image. A positional image
name after `run` is interpreted as a shell command by this version's parser.

## Verification

The existing [Linux build workflow](.github/workflows/build.yml) checks out the
pinned submodule and runs `make`. It verifies **compilation only**; a green run
is not an OverlayFS, cache-correctness or runtime-isolation test. See the
[verification notes](docs/build-and-usage.md#verification-and-evidence).

## Documentation and ownership

- [Course project description](docs/Project_Description.pdf)
- [Original project report](docs/Zocker_Project_Report.pdf), preserved unchanged
- [Current architecture and implementation status](docs/architecture-and-status.md)
- [Setup, CLI examples and verification](docs/build-and-usage.md)

Contributors: **Sara Ghazavi**, **Zahra Ghasabi**, **Arash Ghavami** and
**Seyed Moein Hosseini**.

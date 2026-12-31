# Architecture and implementation status

[Back to README](../README.md)

This describes the pinned team source revision
[`55f6a3f`](https://github.com/ArashGhavami/zocker/tree/55f6a3f095c1c94f8aac20e9bd20303b53a00993),
not every feature requested by the course or described in earlier prose.
The original [report](Zocker_Project_Report.pdf) and
[project description](Project_Description.pdf) remain unchanged.

## Layer construction

```mermaid
flowchart TD
    File[Zockerfile] --> Parser[zockerfile.c: parse instructions]
    Parser --> Base[Resolve first FROM or BASEDIR]
    Base --> Key[Instruction + parent hash + payload hash]
    Key --> Cache{Cached layer?}
    Cache -- yes --> Reuse[Reuse layer]
    Cache -- no --> Overlay[Mount OverlayFS layer]
    Overlay --> Action[Apply RUN / COPY / ADD / WORKDIR]
    Action --> Store[Store layer and metadata]
    Reuse --> Manifest[Update image manifest]
    Store --> Manifest
    Manifest --> Next[Continue with next instruction]
```

`ARG` and `CMD` are metadata operations. Filesystem-changing operations build
on the current lower-directory chain. State is rooted at `/tmp/zocker` by the
source's `ZOCKER_PREFIX` default; it is not a portable exported image format.

## Source-backed feature map

| Feature | Behavior in this revision | Source |
| --- | --- | --- |
| `FROM` / `BASEDIR` | First instruction selects one base; supports a local directory, `zimg:` metadata or compatible Docker lowerdirs | `src/build.c`, `src/setup.c` |
| `RUN` | Executes a shell command in the mounted/chroot filesystem; expands build arguments | `src/build.c` |
| `WORKDIR` | Requires an absolute path and creates a filesystem layer | `src/build.c` |
| `COPY` | Copies a single local file; source must be a safe relative path | `src/build.c` |
| `ADD` | Copies a local file or downloads an HTTP(S) URL; no Docker-style archive extraction | `src/build.c` |
| `ARG` | Stores arguments/defaults and accepts CLI overrides | `src/build.c`, `src/main.c` |
| `CMD` | Stores the final shell command in the manifest | `src/build.c` |
| Image management | `images`, `history`, `rmi`, `prune` have dispatch paths | `src/main.c`, `src/image_cmd.c`, `src/history.c` |
| Runtime | Namespace setup, OverlayFS/chroot and shell command execution | `src/run.c`, `src/setup.c` |
| `exec` | Recognized by the CLI but prints an unimplemented message | `src/main.c` |
| Multi-stage builds | Not implemented: no stage table/alias resolution or `COPY --from` handler | `src/build.c`, `src/zockerfile.c` |

Source paths in the table are relative to the
[pinned submodule](https://github.com/ArashGhavami/zocker/tree/55f6a3f095c1c94f8aac20e9bd20303b53a00993).
Presence of code is distinct from runtime verification.

## Corrections to the previous README

- `FROM ubuntu:22.04 AS builder` and `COPY --from=builder ...` are not supported
  by this checkout. Only the first base instruction is used to initialize the
  build; subsequent `FROM` instructions do not implement stage transitions.
- `COPY src/ /app/` implied recursive directory copying. The implementation uses
  a file-copy helper; use a single regular file and explicit destination instead.
- `run example-image` does not select a stored image. Use
  `run --name example-run --base-image zimg:example-image`.
- A Docker image name is inspected locally for
  `GraphDriver.Data.LowerDir`. The resolver does not pull an image or support
  every Docker storage backend. Even a pulled image can lack the required field.

## Boundaries

Dockerfile compatibility, production-grade isolation and comprehensive feature
coverage are not established by this prototype. Docker layer resolution depends
on host-visible storage paths; Docker Desktop paths from its separate VM are
not equivalent to a native Linux filesystem. URL-based `ADD` cache payloads use
the URL string, so upstream content freshness is not guaranteed by a cache hit.

The current CI compiles the source. It does not validate privileged mounts,
image execution, cache invalidation or every instruction. See the
[usage and evidence guide](build-and-usage.md).

# Build, usage and verification

[Back to README](../README.md) · [Implementation status](architecture-and-status.md)

## Compile on Linux

Compilation needs GCC and Make. Runtime experiments additionally need Linux
OverlayFS/namespace support and root privileges. Docker-based resolution needs
Docker and `jq`; HTTP(S) `ADD` needs `curl`.

For Debian/Ubuntu, the original project prerequisites are:

```bash
sudo apt update
sudo apt install build-essential docker.io jq curl
```

Clone with submodules, or initialize an existing checkout, then compile from the
wrapper repository root:

```bash
git submodule update --init --recursive
make
```

Do not build using the submodule's own course-task Makefile: the wrapper's
Makefile builds `build/zocker` without installing capabilities. To remove that
generated executable, use `make clean`.

## Runtime prerequisites

Use a disposable Linux VM. Before running any Zocker subcommand, create its
expected state directory:

```bash
sudo mkdir -p /tmp/zocker
```

For the local-rootfs example below, prepare a Linux root filesystem containing
`/bin/sh`, `cat` and their required libraries at an absolute path you control.
The literal `/absolute/path/to/linux-rootfs` is a placeholder to replace. This
filesystem must be visible to the Linux kernel performing the OverlayFS mounts.

Docker image names are an alternative base only when the local daemon exposes
usable `GraphDriver.Data.LowerDir` paths. The current resolver does not pull
images. Merely having Docker installed is not sufficient.

## Single-stage recipe

Create a file named `greeting.txt` containing any short test message alongside
your `Zockerfile`. The example does not need GCC inside the image:

```dockerfile
BASEDIR /absolute/path/to/linux-rootfs
WORKDIR /app
COPY greeting.txt /app/greeting.txt
RUN cat /app/greeting.txt
CMD cat /app/greeting.txt
```

From the repository root, with the prepared files in that working directory:

```bash
sudo ./build/zocker build -t example-image -f Zockerfile
sudo ./build/zocker run --name example-run --base-image zimg:example-image
sudo ./build/zocker history example-image
sudo ./build/zocker images
```

This is a source-aligned manual recipe, not a transcript of a runtime test in
this documentation update. A successful manual run should print the chosen
message; record the actual output and Linux environment before treating it as
execution evidence. Repeating the build can exercise layer reuse, but a cache-hit
message alone is not a complete cache-correctness test.

The CLI also supports `--build-arg KEY=VALUE`. `ARG KEY=default` declarations
supply values used by argument expansion in supported instructions. See the
[source-backed feature map](architecture-and-status.md#source-backed-feature-map)
for syntax limits.

## Image management

```bash
sudo ./build/zocker rmi example-image
sudo ./build/zocker prune
```

`rmi` removes the named image; `prune` removes unused layers. Run them only for
state you intend to remove in the experimental environment. Do not delete the
state directory while mounts or containers are active.

## Verification and evidence

The existing [workflow](../.github/workflows/build.yml) uses Ubuntu, recursively
checks out the submodule and runs `make` without elevated privileges.

A [successful build of wrapper revision 95dbd32](https://github.com/sarahghazavi/Zocker-Build-System-Winter-1404/actions/runs/50277802355)
provides existing compilation evidence. The workflow does not execute Zocker or
its privileged operations. No fresh OverlayFS/runtime result is claimed here.

For a future runtime report, record the wrapper/submodule revisions, kernel,
backing filesystem, base-rootfs provenance, commands, exit codes and captured
output. Keep compilation, image construction, cache behavior and runtime
isolation results separate.

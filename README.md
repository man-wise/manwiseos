# manwiseOS

A minimal voice-first operating system for normal PCs (x86_64).
No desktop. You talk to it, it talks back.

Built on Debian with `live-build`. The output is a bootable ISO (USB stick or VM).

## Small image

The image ships only what is needed to boot and run the assistant
(about 525 MB, of which about 210 MB are the speech models):

- Minimal Debian base (no desktop), kernel, network, audio (ALSA)
- `llama.cpp` for local models, built with Vulkan: uses the GPU if there is one, otherwise the CPU
- TLS/HTTP support for cloud providers
- `apt`, so the assistant can install anything else a job needs
- Speech: [whisper.cpp](https://github.com/ggml-org/whisper.cpp) (listening) and the
  standalone [Piper](https://github.com/rhasspy/piper) 2023.11.14-2 release (speaking, no Python;
  the project is archived, but it only reads our own pinned voice), with an English model and voice
- The manwiseOS assistant

Everything else is installed later, on demand, by the assistant.

The assistant owns the machine: it runs as root, as a system service started at boot.
Shell commands still need the user's "yes", and every action is written to the audit log
(`/var/log/manwise/audit.log`).

## Build

You need [Podman](https://podman.io). Put the assistant repo next to this one, then:

```bash
./build.sh
```

The build runs in a Debian container (nothing is installed on your system) and writes
`out/manwiseos-amd64.iso`. Test it in a VM, e.g.:

```bash
qemu-system-x86_64 -enable-kvm -m 2048 -cdrom out/manwiseos-amd64.iso
```

### Build caches

The first build takes about 30-40 minutes; later builds about 8 minutes. The speed comes
from a builder image (`manwiseos-builder`) and podman volumes named `manwiseos-*` that keep
downloads, the Rust toolchain and the compiled whisper.cpp and llama.cpp.

To start fresh (e.g. to get Debian updates for the build tools):

```bash
podman build --pull --no-cache -t manwiseos-builder -f scripts/Containerfile scripts
podman volume rm manwiseos-compiled manwiseos-target
```

## Keeping the local model (USB persistence)

The local AI model (about 2.9 GB) is not in the ISO. It is downloaded once, on the first
start with internet, and kept on a USB partition labelled `persistence`. Without that
partition, manwiseOS still works with a cloud provider (`manwise-assistant set-key`).

After writing the ISO to a USB stick, add a partition in the free space (at least 6 GB):

```bash
sudo mkfs.ext4 -L persistence /dev/sdX3        # the new partition
sudo mount /dev/sdX3 /mnt
echo "/ union" | sudo tee /mnt/persistence.conf  # keep the whole system
sudo umount /mnt
```

`/ union` is required: the model download only starts with it.

## First start

On the first start, screen 1 shows a setup: choose a local model (and whether to download it
now) or a cloud AI with your API key. Then screen 1 shows what the assistant hears and does.
Without a persistence partition the choices are forgotten at reboot, so the setup shows again.
A model link you type yourself is downloaded without a checksum; the default model is checked.

## Layout

| Folder                    | Job |
|---------------------------|-----|
| `config/package-lists`    | Debian packages to install |
| `config/includes.chroot`  | Files copied into the OS (services, settings) |
| `config/includes.chroot_before_packages` | Files in place before packages are installed (dpkg settings) |
| `config/hooks`            | Scripts run while building the image |
| `scripts`                 | The build steps used by `build.sh` |
| `docs`                    | Notes and how-tos |

The assistant itself lives in the `manwiseos-assistant` repo.

## Status

The image builds (525 MB), boots, has working network (wired and Wi-Fi with DHCP, DNS),
starts the assistant at boot, can listen and speak, and downloads the local model on first
start (with USB persistence) for llama.cpp.

## Contributing with AI

AI agents must read [AGENTS.md](AGENTS.md) before making changes.

## License

Apache-2.0. See [LICENSE](LICENSE).

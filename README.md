# manwiseOS

A minimal voice-first operating system for normal PCs (x86_64).
No desktop. You talk to it, it talks back.

Built on Debian with `live-build`. The output is a bootable ISO (USB stick or VM).

## Small image

The image ships only what is needed to boot and run the assistant
(about 510 MB, of which about 210 MB are the speech models):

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

The image builds (507 MB), boots, has working network (wired and Wi-Fi with DHCP, DNS),
starts the assistant at boot, and can listen and speak. Next: llama.cpp and the local model.

## Contributing with AI

AI agents must read [AGENTS.md](AGENTS.md) before making changes.

## License

Apache-2.0. See [LICENSE](LICENSE).

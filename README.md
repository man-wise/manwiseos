# manwiseOS

A minimal voice-first operating system for normal PCs (x86_64).
No desktop. You talk to it, it talks back.

Built on Debian with `live-build`. The output is a bootable ISO (USB stick or VM).

## Small image

The image ships only what is needed to boot and run the assistant:

- Minimal Debian base (no desktop), kernel, network, audio (ALSA)
- `llama.cpp` for local models, built with Vulkan: uses the GPU if there is one, otherwise the CPU
- TLS/HTTP support for cloud providers
- `apt`, so the assistant can install anything else a job needs
- The manwiseOS assistant

Everything else is installed later, on demand, by the assistant.

The assistant owns the machine: it runs as root, as a system service started at boot.
Shell commands still need the user's "yes", and every action is written to the audit log
(`/var/log/manwise/audit.log`).

## Layout

| Folder                    | Job |
|---------------------------|-----|
| `config/package-lists`    | Debian packages to install |
| `config/includes.chroot`  | Files copied into the OS (services, settings) |
| `config/hooks`            | Scripts run while building the image |
| `docs`                    | Notes and how-tos |

The assistant itself lives in the `manwiseos-assistant` repo.

## Status

Structure only. No build scripts yet.

## Contributing with AI

AI agents must read [AGENTS.md](AGENTS.md) before making changes.

## License

Apache-2.0. See [LICENSE](LICENSE).

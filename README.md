# Ecoder

[Español](README.es.md)

The echo of your meetings: records, transcribes and summarizes them in the background. No window, Linux only, written in [Blood](https://github.com/anomalyco/blood).

It detects the call and records on its own. When the call ends, it leaves the transcript, with each person's name, and the summary in Obsidian, or in a plain folder if you do not use it. Inspired by [Meetily](https://github.com/Zackriya-Solutions/meetily), with no code copied from it.

The commands, notifications, notes and specs are in Spanish. The default model transcribes 14 languages, English and Spanish included.

By default, audio and voices never leave your machine. Summaries are off until you choose an AI provider, which can be local. Tell people before you record them: in many places the law requires their consent.

## Use it

```sh
git clone https://github.com/oliveralerubio/ecoder && cd ecoder
./instalar.sh          # builds, installs and starts the service; run it again to update
ecoder panel           # the window
ecoder ayuda           # every command
```

It works on any Omarchy with an Intel or AMD processor that has AVX2 (2013-2015 onwards); ARM is not supported. The installer adds whatever is missing and, the first time, asks whether to set up **F10** to record, **SUPER+ALT+M** for the window and a bar indicator (Omarchy 4). It never changes a shortcut you already use. To add them later: `./instalar.sh omarchy`.

A GPU with Vulkan is faster, but the CPU is enough. The first meeting downloads the models, a few GB. On another Linux with PipeWire you also need `curl`, `ffmpeg`, `libnotify`, `clang`, `bubblewrap`, `jq` and `libarchive`.

## Summaries and projects

To get summaries, just choose an AI in `~/.config/ecoder/config.toml` ([every key](specs/01-arquitectura.md)). Notes go to the vault you have open in Obsidian. Without Obsidian they go to `Documents/Ecoder` as plain text files; if you install it later, Ecoder asks whether to move them:

```toml
[resumen]
motor = "claude"

[proveedor.claude]
tipo = "claude"
clave = "env:ANTHROPIC_API_KEY"   # or "cmd:command that prints it"
```

The service must see that variable; `cmd:` does not need it.

To split meetings by job, client or topic, create one file per project in `~/.config/ecoder/proyectos/`. Only the name is required:

```toml
# ~/.config/ecoder/proyectos/shop.toml
nombre = "Shop"
reglas = "Anything about orders and suppliers belongs here."
```

Ecoder decides which project each meeting belongs to, leaves the note in `Shop/Reuniones` and asks when in doubt. [Spec 05](specs/05-resumen.md) explains the other options.

## Measured

On a Core Ultra 5 225F with an RTX 5070, on 2026-12-25:

| | Ecoder | Meetily 0.4.1 |
|---|---|---|
| Waiting | 0.002% of one core, 4 MB | 0.07%, 359 MB |
| Recording | 0.14%, 4 MB | 167%, 1,757 MB |

Both were measured recording on an isolated sound server, at different times. Meetily transcribes live and Ecoder does it at the end: a 52-minute meeting takes 33 seconds, using 3 GB of GPU memory that is freed when it finishes.

## Test

```sh
./construir prueba                    # logic
panel/construir test panel            # the window, without opening it (needs blood in PATH)
pruebas/e2e.sh                        # a full fake call: records, transcribes, recognizes, notifies and recovers from a crash
```

## Design

The [specs](specs/) define what it does, how it is built and what is still unverified.

## License

[MIT](LICENSE). The libraries and models downloaded when you install or use it have their own licenses.

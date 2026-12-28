# Ecoder

[Español](README.es.md)

The echo of your meetings: records, transcribes and summarizes them in the background. No window, Linux only, written in [Blood](https://github.com/anomalyco/blood).

It detects the call and records on its own. When the call ends, it leaves the transcript, with each person's name, and the summary in Obsidian. Inspired by [Meetily](https://github.com/Zackriya-Solutions/meetily), with no code copied from it.

The commands, notifications, notes and specs are in Spanish. The default model transcribes 14 languages, English and Spanish included.

By default, audio and voices never leave your machine. Summaries are off until you choose an AI provider, which can be local. Tell people before you record them: in many places the law requires their consent.

## Use it

```sh
git clone https://github.com/oliveralerubio/ecoder && cd ecoder
./instalar.sh          # builds, installs and starts the service; run it again to update
ecoder panel           # the window
ecoder ayuda           # every command
```

You need Linux with PipeWire, a GPU with Vulkan (it also runs on the CPU, more slowly), `curl`, `ffmpeg`, `libnotify`, `clang`, `bubblewrap` and `jq`. Settings live in `~/.config/ecoder/config.toml` ([every key](specs/01-arquitectura.md)), and the jobs used to classify and summarize meetings in `~/.config/ecoder/trabajos/`.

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

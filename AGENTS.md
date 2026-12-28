# ecoder

- Lee `specs/` antes de escribir código. Si el código tiene que apartarse de un spec, cambia el spec en el mismo commit.
- Blood puro: no hay C en el repo. Las bibliotecas nativas se declaran con `extern service`. Toda ventana usa `ui` de Blood.
- La versión de Blood está fijada (`specs/01-arquitectura.md`). No la subas de paso en otro cambio: va en su propio commit, con todas las pruebas en verde.
- Usa la skill de Blood de la versión fijada: `~/.blood/toolchains/v<versión>/share/skill/SKILL.md`.
- Al editar: `blood test`. Al cerrar: `blood check`, `blood lint` y `blood build`.
- Nunca subas audio, transcripciones, voces, modelos ni claves. Las pruebas usan audio sintético o de dominio público.
- Nada de esto nombra empresas ni personas reales, tampoco en pruebas o ejemplos.

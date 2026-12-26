# oido

- Lee `specs/` antes de escribir código. Si el código tiene que apartarse de un spec, cambia el spec en el mismo commit.
- Todo se escribe en Blood. Solo puede haber C en `src/puente/*.c`, para unir Blood con bibliotecas de C, y sin lógica del producto.
- La versión de Blood está fijada (`specs/01-arquitectura.md`). No la subas de paso en otro cambio: va en su propio commit, con todas las pruebas en verde.
- Usa la skill de Blood de la versión fijada: `~/.blood/toolchains/v<versión>/share/skill/SKILL.md`.
- Al editar: `blood test`. Al cerrar: `blood check`, `blood lint` y `blood build`.
- Nunca subas audio, transcripciones, voces, modelos ni claves. Las pruebas usan audio sintético o de dominio público.
- Nada de esto nombra empresas ni personas reales, tampoco en pruebas o ejemplos.

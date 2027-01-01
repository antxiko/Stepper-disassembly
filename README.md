# Stepper - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Stepper** (ASCII, 1985) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 5,884 bytes of code and 10,500 of named data; not one byte unassigned.
- **42.1 %** of the instructions commented, 330 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The 32 floors and what is on each: [THE FLOORS](docs/THE-FLOORS.md).
- The editor the title screen does not mention: [THE EDITOR](docs/THE-EDITOR.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Stepper-disassembly/>
(in Spanish: <https://antxiko.github.io/Stepper-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `stepper.rom` (sha1 `1fa73980...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).

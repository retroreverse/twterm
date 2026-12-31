# TWterm 5.5: byte-identical rebuild

`python3 build.py` deletes `build/`, extracts fresh reference copies from the read-only `TWTERM55.ZIP` archive, builds all three programs from `src/`, and compares each with `cmp -s` and SHA-256. Results land in `build/out/`. Naming programs (`build.py TWTERM`) builds only those. Needs `dosbox-staging`, `script`, and Python 3 (standard library only).

[BUILD.BAT](BUILD.BAT) runs the DOS compilers, assemblers, linkers, and LZEXE. To run that batch in DOSBox Staging, use `python3 tools/dosbuild.py all`. It checks sizes and SHA-256 hashes and puts the results in `work/dosbuild/PACKED/`. Use `python3 build.py` for a fresh archive comparison.

| Program | Size | SHA-256 | Built from | Tools |
|---|---:|---|---|---|
| `TWTERM.EXE` | 208,971 | `4784bd76…` | 7 BASIC modules (`TWTERM50`, `PLAYVOC`, `TWEXTRA`, `TWFEATS`, `TWMACRO`, `MAPER`, `TWSCREEN`), `WILLS.BAS`, 8 ASM modules (`src/asm/`), `QBSER.OBJ` | QuickBASIC 4.5, TASM 3.0, LZEXE 0.91 |
| `SETUP.EXE` | 69,947 | `1da6dbe7…` | `SETUP.BAS`, `WILLS.BAS`, 5 ASM modules (`src/asm/`) | QuickBASIC 4.5, TASM 3.0, LZEXE 0.91 |
| `INSTALL.EXE` | 37,211 | `1720d7fd…` | `INSTALL.BAS` | QuickBASIC 4.5, LZEXE 0.91 |

`RESOURCE.001` inside `TWTERM55.ZIP` is a PKZIP self-extractor holding `TWTERM.EXE` and `SETUP.EXE`.

No program is patched after linking. The build does not read the reference copies except to compare.

## Sources

10 QuickBASIC 4.5 modules (`src/*.BAS`) and 8 Turbo Assembler 3.0 modules (`src/asm/*.ASM`, plus `src/asm/EVGFX.INC`):

- **BASIC (`src/`):** `TWTERM50.BAS`, `TWFEATS.BAS`, `TWEXTRA.BAS`, `TWMACRO.BAS`, `TWSCREEN.BAS`, `MAPER.BAS`, `PLAYVOC.BAS`, `WILLS.BAS`, `SETUP.BAS`, `INSTALL.BAS`
- **ASM (`src/asm/`):** `DOSMEM.ASM`, `EVGDATA.ASM`, `FPRINT.ASM`, `GPOINT.ASM`, `PIXADR.ASM`, `RUCKUS.ASM`, `SVAL.ASM`, `VMODE.ASM` (`EVGFX.INC`)

## Running BUILD.BAT by hand

1. Run `python3 tools/dosbuild.py prepare` on the host. This replaces `work/dosbuild/` with a DOS work disk containing `BUILD.BAT`, CP437 CRLF sources, QuickBASIC 4.5 tools (`BC.EXE`, `LINK.EXE`, `LIB.EXE`, `QB.LIB`, `BCOM45.LIB`, and the patched `BCOLOR.LIB`), `TASM.EXE` 3.0, `QBSER.OBJ`, and `LZEXE.EXE` 0.91.
2. Mount `work/dosbuild/` as `C:` in DOSBox Staging (or DOS) and run `BUILD ALL` from `C:\`. Use uppercase targets. Individual targets are `BUILD TWTERM`, `BUILD SETUP`, and `BUILD INSTALL`.
3. The packed executables (`TWTERM.EXE`, `SETUP.EXE`, `INSTALL.EXE`) are written to `C:\`.

## What the sources are, and are not

These are reconstructions, not the authors' lost files.

- Variable names, some `CONST`s, labels, and a few unused `DIM`s were chosen so that `BC`'s pad bytes come out right.
- `BCOM45.LIB` is modified before linking `TWTERM.EXE` and `SETUP.EXE`: three run-time colour checks (`llega`, `llegasup`, `llvga`) are disabled, as they are in the originals (`tools/qb45.py`, `patch_library`). `BUILD.BAT` uses this copy under the name `BCOLOR.LIB`. `INSTALL.EXE` uses the stock `BCOM45.LIB`.
- `RUCKUS.ASM` (RUCKUS-DAC by Cornel Huth), `EVGDATA.ASM`, and the other `src/asm/` files are reconstructed from the image. One undocumented 80386 instruction (`LOADALL`) is written as `DB 0FH,7`.
- `QBSER.OBJ` (QBSerial 3.10) is the vendor's object file (located in untracked `toolchain/qbser/`).
- QuickBASIC string padding depends on the DOS environment size, so changing environment variables can change the packed files. Both workflows use LZEXE 0.91 (`build.py` runs it under `emu2`; `tools/dosbuild.py` runs `BUILD.BAT` under DOSBox Staging using `tools/bc.py`).

## Reconstruction ledgers (`RECON/`)

Run `python3 RECON/lint.py` to check naming, comment cleanliness, routine headings, and line widths across all 10 BASIC and 8 ASM source files (plus `EVGFX.INC`).

| Table | Contents |
|---|---|
| [SYMBOLS.TSV](RECON/SYMBOLS.TSV) | Historical identifiers, current names, scopes, kinds, and BC length groups across all BASIC and ASM modules. |
| [GLOSSARY.TSV](RECON/GLOSSARY.TSV) | Domain terminology, shared arrays, and subsystem notes. |
| [SHAPE.TSV](RECON/SHAPE.TSV) | Compiler options, BC constant-segment padding constraints, and naming rules. |
| [lint.py](RECON/lint.py) | Standalone source linter for `src/*.BAS` and `src/asm/*`. |

## Folders

- `src/` — Reconstructed QuickBASIC 4.5 and TASM 3.0 sources.
- `tools/` — Build scripts (`dosbuild.py`, `qb45.py`, `bc.py`) and QuickBASIC analysis/fitting tools.
- `RECON/` — Reconstruction ledgers and source linter.
- `toolchain/` — Untracked local directory holding QuickBASIC 4.5, TASM 3.0, LZEXE 0.91, `emu2`, and `QBSER.OBJ`.

## Preservation & Rights Disclaimer

I claim **no ownership, copyright, or rights of any kind** over this software or this reconstructed source code. All rights remain with the original author(s) and rights holder(s).

This full decompilation is shared solely for historical preservation, education, bug fixing, and keeping decades-old software running on modern systems where the original source code is no longer publicly available. With modern LLMs, anyone can already decompile legacy binaries like this on their own—by sharing the finished reconstruction, I hope to save others from repeating the exact same compute-heavy experiments, wasting time, money, and electricity, and driving up power and GPU prices for everyone else.

- **If you are the original rights holder and lost your source code:** You are completely free to take this reconstruction and make it your own.
- **If you are the original rights holder and do not want this code hosted here:** Please contact me and I will gladly remove the reconstructed source code right away. If removed, I will replace it with a deterministic decompiler and script pipeline so that anyone who already owns an original binary can regenerate the code locally without needing an LLM—avoiding the wasted power, money, time, and hardware/energy cost of repeating the work.

# Turbo Vision 2026 for Delphi (Win32 & Win64) + TV WorkShop

> **A tribute to Borland Turbo Vision** — a true pioneer of modern event-driven and object-oriented interface programming. After 34 years, it deserves a second life: rebuilt natively for 32-bit and 64-bit Delphi so its speed, clarity, and classic console craftsmanship can run on today's systems.
>
> **Un tributo a Borland Turbo Vision** — un verdadero precursor de la programación moderna orientada a objetos y eventos. Después de 34 años, merece una segunda oportunidad: reconstruido de forma nativa para Delphi de 32 y 64 bits, para que su velocidad, claridad y el arte de las interfaces clásicas de consola sigan vivos en los sistemas actuales.

---

## ✨ Key Highlights

* **Native 32-bit & 64-bit Delphi Support:** Full migration of Borland Pascal 7 Turbo Vision units (`Objects`, `Drivers`, `Views`, `Dialogs`, `Menus`, `App`, `Editors`, `OutLine`, `TextView`, `Validate`, `HistList`, `MsgBox`, `StdDlg`) with 64-bit pointer/VMT safety (`NativeInt`) and Windows Console API integration.
* **Extended Capabilities:**
  * `TTerminal` buffer expanded beyond the classic 16-bit 64 KB limit (up to 2 GB).
  * Native Windows Clipboard integration (`winclpb.pas`) for `TInputLine` and editors.
  * Extended 128-byte application color palette supporting all three dialog schemes (`dpBlueDialog`, `dpCyanDialog`, `dpGrayDialog`) plus custom retro themes (such as classic green-on-black phosphor terminal).
  * It includes a console that emulates native CMD/DOS commands, provided by the "TOSShellEmulated" class within the "OsShell.pas" unit.
* **TV WorkShop (Self-Hosted RAD Visual Designer):**
  * Visual design of **Menu Bars**, **Status Lines** (with automatic menu command linking), **Dialogs**, and **Windows**.
  * Support for **16 visual controls** (`TButton`, `TInputLine`, `TLabel`, `TStaticText`, `TColoredText`, `TParamText`, `THistory`, `TProgressBar`, `TRadioButtons`, `TCheckBoxes`, `TMultiCheckBoxes`, `TMemo`, `TListBox`, `TTerminal`, `TOutLine`, `TColorSelector`).
  * Live **Color Palette Designer** with isolated real-time preview and `.PAL` import/export.
  * **String List Maker** integrated with project `HelpCtx` constants.
  * Generates clean, ready-to-compile Delphi projects (`.dpr`, `.dproj`, `.rc`, `.tvr`, `Globals.pas`, and individual form units with `packed record` data transfer).
* **Classic Utilities & Full Applications Included:**
  * **TVFM (Turbo Vision File Manager):** Complete 32/64-bit dual-pane file manager.
  * **TVHC:** Turbo Vision Help Compiler.
  * **TVRDemo & 16 Basic Examples:** Ready-to-build sample projects covering collections, streams, resources, validators, and terminals.
* **TUI Installer (`TVInstaller.exe`):** Compact (< 4 MB) standalone console installer that deploys the entire directory tree, generates `README.txt`, and automatically configures Delphi's **Library Search Path** for `Win32` and `Win64`.

---

## 📸 Screenshots

<img width="1360" height="768" alt="GitHub03" src="https://github.com/user-attachments/assets/2c8e9af0-88db-4055-b71e-b2d4e8715a1c" />

<img width="1360" height="768" alt="GitHub02" src="https://github.com/user-attachments/assets/bfbe6824-c51d-4ab8-b20b-1028580626cd" />

<img width="1360" height="768" alt="GitHub01" src="https://github.com/user-attachments/assets/ffb623dd-4cf2-4913-8f60-c0a868aa1301" />

---

## 📂 Repository & Installation Structure

```text
TV2026/
├── TV2026.groupproj        # Master Delphi Project Group (all 24 projects)
├── Source/                 # Core Turbo Vision 32/64-bit RTL units
│   ├── anothers/           # ASCIITab, Calc, Calendar, Gadgets, HelpFile, MouseDlg, Puzzle
│   └── TVFM/               # Turbo Vision File Manager units
├── Package/                # TurboVisionCore.dpk & .dproj (32/64-bit runtime package)
├── Lib/                    # Compiled .dcu output (Win32/Win64, Debug/Release)
├── Bin/                    # Compiled .bpl packages and TVWorkShop.exe binaries
├── TVWorkShop/             # Full source code and templates of TV WorkShop RAD Designer
└── Demos/                  # TVDesign01, TVFM, TVHC, TVRDemo, and 16 TVBasic examples
```

---

## 🚀 Quick Start

### Option A: Using the TUI Installer (Recommended)
1. Go to the [**Releases**](../../releases) section and download **`TVInstaller.exe`**.
2. Run `TVInstaller.exe`, choose your base folder (it will create the `\TV2026` directory), and let it extract all files and register the `Win32`/`Win64` Library Search Paths in RAD Studio / Delphi.
3. Open `TV2026\TV2026.groupproj` in Delphi and build **`TurboVisionCore`** and **`TVWorkShop`** (or click **Build All**).

### Option B: Manual Setup from Source
1. Clone or download this repository.
2. Add `Source`, `Source\anothers`, and `Source\TVFM` to your Delphi **Library Path** (`Tools -> Options -> Delphi Options -> Library`) for both **Win32** and **Win64**.
3. Open `Package\TurboVisionCore.dproj` and build it for your target platform(s).
4. Open `TVWorkShop\TVWorkShop.dproj` to build the visual designer, or explore any demo inside `Demos\`.

---

## 🛠️ Requirements

* **OS:** Windows (32-bit or 64-bit)
* **IDE / Compiler:** Embarcadero Delphi / RAD Studio (tested on Delphi 10.1 Berlin and compatible with modern 32/64-bit Delphi versions).

---

## 📄 License

This project is distributed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

## 📄 License & Copyright Notice

* **Original Work & New Tools (MIT License):** All newly developed tools, components, and adaptations created for this project—including **TV WorkShop**, **TVInstaller**, the 32/64-bit Windows Console/Clipboard layer, 32-bit buffer extensions, and sample templates—are licensed under the **MIT License** (see the [LICENSE](LICENSE) file for details).
* **Base Turbo Vision RTL Units:** The core RTL units (`Source/` and classic utilities in `Source/anothers/`) are a 32/64-bit Delphi port derived from the classic Borland Pascal 7.0 Turbo Vision source code. Original copyright notices (`Copyright (c) 1992 Borland International`) have been preserved in those files for historical attribution and educational/preservation purposes, and remain subject to Borland/Embarcadero's original terms.


================================================================================
  TURBO VISION 2026 FOR DELPHI (32-BIT & 64-BIT) + TV WORKSHOP
================================================================================

0. ABOUT THIS PROJECT / ACERCA DE ESTE PROYECTO
------------------------------------------------
  [EN] This project is a tribute to Borland Turbo Vision, a true pioneer of
       modern event-driven and object-oriented interface programming. After 34
       years, it deserves a second life--rebuilt natively for 32-bit and 64-bit
       Delphi so its speed, clarity, and classic console craftsmanship can run
       on today's systems.

  [ES] Este proyecto es un tributo a Borland Turbo Vision, un verdadero precursor
       de la programaci¢n moderna orientada a objetos y eventos. Despu‚s de 34
       a¤os, merece una segunda oportunidad: reconstruido de forma nativa para
       Delphi de 32 y 64 bits, para que su velocidad, claridad y el arte de las
       interfaces cl sicas de consola sigan vivos en los sistemas actuales.


1. DIRECTORY STRUCTURE
----------------------
  \Source          Core Turbo Vision units (Objects, Drivers, Views, Dialogs,
                   App, Editors, OutLine, TextView, Menus, StdDlg, etc.).
  \Source\anothers Classic utilities (ASCIITab, Calc, Calendar, Gadgets,
                   HelpFile, MouseDlg, Puzzle).
  \Source\TVFM     Turbo Vision File Manager units.
  \Package         TurboVisionCore.dpk & .dproj (32/64-bit runtime package).
  \Lib             Compiled .dcu files separated by Platform (Win32/Win64) and
                   Configuration (Debug/Release).
  \Bin             Compiled .bpl packages and TVWorkShop.exe binaries.
  \TVWorkShop      Full source code and templates of TV WorkShop RAD Designer.
  \Demos           Ready-to-compile examples:
                     - TVBasic    : Collection, Stream, Resource, Terminal &
                                    Validation examples.
                     - TVFM       : 32/64-bit Turbo Vision File Manager.
                     - TVHC       : Help Compiler utility.
                     - TVRDemo    : Classic Turbo Vision Resource Demo.
                     - TVDesign01 : Full sample built with TV WorkShop.

2. GETTING STARTED
------------------
  Step 1: Open \Package\TurboVisionCore.dproj in Delphi, select Win32 and/or
          Win64 (Debug & Release), and click Build.
          - Generates TurboVisionCore.bpl in \Bin\<Platform>
          - Generates .dcu units in \Lib\<Platform>\<Config>

  Step 2: Open \TVWorkShop\TVWorkShop.dproj in Delphi and Build it.
          - Generates TVWorkShop.exe in \Bin\<Platform>.
          - Note: Make sure \TVWorkShop\resources\TURBO.ICO is copied if you
            move the executable manually.

  Step 3: Explore \Demos\ or launch TVWorkShop.exe to visually design Menus,
          Status Lines, Dialogs, Windows, Color Palettes, and String Lists,
          and compile them directly into ready-to-build Delphi projects.

3. DELPHI LIBRARY PATH
----------------------
  The installer automatically adds the following paths to your Delphi Library
  Search Path (Win32 & Win64):
    - <InstallDir>\TV2026\Source
    - <InstallDir>\TV2026\Source\anothers
    - <InstallDir>\TV2026\Source\TVFM

================================================================================

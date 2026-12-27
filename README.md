# The Ascent · Keyboard and mouse in local co-op

Keep playing with a keyboard and mouse when a second player joins with a controller. This unofficial Windows patch changes four bytes in your own copy of the game. It includes no game files and requires no mod loader.

**Tested only on one Windows x64 build, `++depot+release-CL-69749`.** The two-player setup was confirmed working with player 1 on keyboard and mouse and player 2 on a gamepad. The patch does not assign separate keyboards or mice to additional players. Three or four players, online play, other builds and other store editions are untested.

> **No warranty. Use at your own risk.** This patch modifies the game executable. Back up your saves before using it. An update or file verification may remove the patch. See [Warranty and liability](#warranty-and-liability).

## Install

1. Close the game. Download **AscentKBM-v1.0.0.zip** from the [v1.0.0 release](https://github.com/thedancingdeveloper/ascent-kbm-coop/releases/tag/v1.0.0) and extract it.
2. Copy the **AscentKBM** folder into the game installation directory, alongside `TheAscent.exe`. Keep the scripts together.
3. Double-click **Apply.cmd** inside **AscentKBM**. Wait for “Apply verified”. The script needs write access to the game directory.
4. Start the game normally or use **Launch.cmd** to verify the patch and start the shipping executable directly. Start local co-op with the keyboard and mouse, then join with the gamepad.

```text
The Ascent/
  TheAscent.exe
  TheAscent/
    Binaries/Win64/TheAscent-Win64-Shipping.exe
  AscentKBM/
    Apply.cmd
    Launch.cmd
    Revert.cmd
    KBM.ps1
```

## Compatibility

The build string above is the game's internal changelist. **v1.0.0 is the patch version.** The executable hash determines compatibility, even if a storefront or another edition shows the same version number.

To check your copy without changing anything, open PowerShell in the game installation directory and run

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath '.\TheAscent\Binaries\Win64\TheAscent-Win64-Shipping.exe' | Format-List Hash
```

| Executable | SHA-256 |
| --- | --- |
| Original, 90,259,456 bytes | `C0747FD2FA2912D0B4BB57E754CA58D2BB988F3795D822C6C2EEBF490D1551DE` |
| Patched | `EF3F23646A27CC026B1D8D08B16733ADFF205706FF8C8688DBA7B5862D65A15E` |

The script also recognizes the earlier axis-only test patch on this same build if the clean backup is present. It refuses unknown executables. Do not change the hashes to force installation.

## Revert and updates

Close the game and run **Revert.cmd**. It restores the verified original from `TheAscent-Win64-Shipping.exe.bak-prekbmcoop` beside the shipping executable. Keep that backup until you have reverted successfully. The scripts leave saves and game settings alone.

If the backup is missing or invalid, use your store's repair or verify feature to recover the game. If an update changes the executable, leave the updated version in place. Never copy an old backup over a newer build.

## How it works

- At file offset `0x11DD1E0`, the viewport input filter returns false. This lets mouse movement through and affects device and focus handling.
- At `0x11ACA7D`, the player controller takes the existing forwarding branch for all keys. This removes the co-op keyboard allowlist restriction and can affect menu shortcuts.

The installer creates a verified backup on first use, stages a copy, checks the resulting hash and replaces the executable. The PowerShell scripts are unsigned. The command wrappers use a process-local execution policy override. Review [KBM.ps1](AscentKBM/KBM.ps1) before running it.

## Warranty and liability

This is an independent community project, unaffiliated with the game's developers, publishers or distributors. All game names and trademarks belong to their respective owners.

**The patch is provided “as is”, without any express or implied warranty**, including warranties of merchantability, fitness for a particular purpose and non-infringement. There is no guarantee of compatibility, uninterrupted operation, save integrity or continued support. To the extent permitted by applicable law, the authors and contributors accept no liability for loss or damage arising from use of the patch, including lost progress, damaged files or the need to reinstall the game. This disclaimer does not limit rights that cannot legally be excluded.

# Hotline Miami Super R-R — Online Co-op Mod

2-player **online co-op** for the Hotline Miami fan mod "Super R-R" (version 29.10.0).

Each player plays on their own PC with their own camera. The host controls the game flow (level selection, floor transitions); enemies, combat, doors, and dialogues are replicated in real time.

## Download v1.2.0

[Full Windows build (327 MiB)](https://github.com/defl0r1an/hotline-rr-coop/releases/download/v1.2.0/Hotline_Miami_Super_RR_Coop.zip) · [Two-file update (60 MiB)](https://github.com/defl0r1an/hotline-rr-coop/releases/download/v1.2.0/Hotline_Miami_Super_RR_Coop_update.zip) · [Release notes](https://github.com/defl0r1an/hotline-rr-coop/releases/tag/v1.2.0) · [Инструкция на русском](coop/README_RU.md)

Close the game on both PCs before updating. Extract the update next to the game executable on each PC, replacing `data.win` and `SuperRRCoop.dll`. Keep each player's own `coop.ini`.

Use the same protocol 7 build on both machines. Press **F9** to request a pause or accept your partner's vote. Either player can resume. Hold **Tab** for the host's score and kill counters.

The host now resolves reliable guest melee samples and tracks the attacker's mask for hits. Both players exchange built-in mask variants and special face frames. A custom skin requires the matching slot on both PCs. A reliable world snapshot repairs missing and stale objects and doors every 4.2 seconds. The ping readout measures the game round trip. Loss is estimated from gaps in player updates.

See the [1.2.0 notes](docs/RELEASE_NOTES_v1.2.0.md) for limitations and test coverage. [Older releases](https://github.com/defl0r1an/hotline-rr-coop/releases) remain available.

## Features

- **Networking**: ENet-based DLL (`SuperRRCoop.dll`) with a worker thread; CRC32 build validation, auto-reconnect after `game_restart`, Tailscale / Radmin VPN / LAN support.
- **Co-op Menu**: HOST / JOIN / IP entry integrated into the main menu (under CO-OP).
- **Level Sync** lets the client follow the host through supported combat floors. The host chooses the chapter.
- **Player Visibility**: Both players see each other with full animations (masks, body direction, weapons, legs).
- **Enemy Replication**: Host enemies appear on the client as ghosts (20 Hz); AI targets whichever player is closest.
- **Combat**: Gun shots, melee, throws, pickups, human shields, explosions, and ground executions work both ways.
- **Synchronized Doors**: Doors swing on contact from either player (or enemies), knocking down anyone behind them; swing angle and speed are network-replicated.
- **Story & Dialogue Sync**: Shared dialogue text and animated speaker portraits; picking up ringing phones or talking to NPCs requires both players to be nearby ("WAIT FOR YOUR PARTNER"); host controls advancing and skipping lines.
- **Boss Floors**: Dedicated handlers for Boss 1/2/4, Jones, Panther, Bodyguard, CEO, Inspector, SWAT, and Waiters.
- **Vehicles & Exits**: Cars, bikes, vans, stairs, and elevators can be used by either player once the floor is cleared.
- **Death & spectator camera**. A fallen player spectates until the next floor or a shared restart. Press R when both players are dead. If a scripted scene needs the fallen host, the surviving guest can hold R for 1.5 seconds at the on-screen prompt to restart the whole floor.

## Rejoining a session

Both PCs need matching `data.win` and `SuperRRCoop.dll` files. After a disconnect, the host can keep playing. The client returns to the main menu and can press **F8** to reconnect to the saved host address. The host sends a fresh copy of the current enemies, dropped weapons, doors, encounter status and dialogue.

On the same attempt, the host can also restore the last reported position, weapon and ammunition of a regular player, or return a dead player to spectator mode. A blocked position falls back to the normal spawn. Changing floors, restarting the attempt, closing the host or admitting a different player clears this checkpoint. Special characters and mid-animation state have limited support.

The DLL creates a random `player_id` in the local `coop.ini` on first launch. Keep that file when updating each PC. Give your partner a clean copy of the archive. Sharing a previously used configuration can make two installations look like the same player.

## Local regression checks

After building, run `powershell -NoProfile -ExecutionPolicy Bypass -File coop\test_rejoin.ps1`. The default check covers reconnecting on a live floor, host loss, joining a replacement host, a client stair request and a joint restart. Additional switches run one case each. Use `-CombatOnly`, `-DialogueOnly`, `-PhoneOnly`, `-VanOnly`, `-SpectatorOnly` or `-ReturnOnly`.

Use `-TransitOnly -HostLevel 106`, `141` or `145` for elevator and stair arrivals. Use `-JonesOnly` for the hard-mode sewer intro and the handoff to combat. Use `-MansionOnly` for the panther attack and joint restart in the mansion hall. Use `-FinishDrop` to disconnect during a ground finish and verify the restored enemy on rejoin.

The broader suites run in two actual game processes with a private test driver.

Use `-HostFPS 60 -ClientFPS 15 -Jitter -LossPct 7` with these suites. The two caps can be reversed. The log records measured frame rates and round-trip delay. `-Jitter` cycles the one-way queue through 25, 75, 175, 400, 100 and 25 ms on a shared clock. Loss affects unreliable datagrams. `-Stress` checks masks, automatic world repair, pause, spectator mode, shared restart and kill attribution. `-ScriptRetry` checks a guest-initiated retry in the mansion after host death.

- `-Campaign -LagMs 100 -LossPct 5` checks chapter entries, floor changes, return visits, matching world IDs and the absence of duplicate client AI. See `campaign.csv`.
- `-Encounters -LagMs 100 -LossPct 5` exercises boss fights and scripted scenes. See `encounters.csv`. In PowerShell, add `-Chapters 124,135` to either suite to select routes by starting room.
- `-Races -LagMs 150 -LossPct 10` checks simultaneous weapon pickup, gunfire, execution, exit and restart, plus an uncontested client pickup.
- `-Encounters -JacketLoss` checks the alternate wounded Biker outcome, including its replication. Use `-Encounters -Chapters 141` to test winning the same fight.

The driver skips ordinary combat between checkpoints, positions players, advances selected timers and sends test input. It enters chapters directly and uses scripted floor changes when a normal exit is unavailable. These checks do not cover every story choice or a continuous playthrough from the title to the credits. The driver is excluded from release builds.

Close the normal game first. The harness requires a second display and an existing profile with the intro skipped. It uses a private desktop and muted test copies, then restores and verifies the shared profile files. Logs stay in `_work/rejoin-*`. The default simulator adds 80 ms each way and drops 5% of unreliable packets. A real two-PC session is still needed to evaluate VPN performance and input feel.

## Quick Start (Pre-built Release)

1. Download the latest `Hotline_Miami_Super_RR_Coop.zip` from [Releases](https://github.com/defl0r1an/hotline-rr-coop/releases).
2. Extract the archive onto both PCs.
3. If using Tailscale / Radmin VPN, run `coop_firewall.bat` once on the host PC to allow incoming UDP on port 27515.
4. Launch `Hotline Miami Super R-R.exe` on both PCs.
5. Host: Go to **CO-OP** → **HOST GAME** (shows your VPN IP).
6. Client: Go to **CO-OP** → **IP:** (enter host's VPN IP) → **JOIN GAME**.
7. Host selects a chapter — both players enter the game together!

## Requirements (for building from source)

- **Hotline Miami Super R-R** v29.10.0
- **Windows** (32-bit GameMaker runner)
- **MSVC 2022 Build Tools** (to compile the DLL)
- **UndertaleModCli 0.9.2** (in `_tools/utmt_cli/`)
- **ENet 1.3.18** source (in `_tools/deps/enet/enet-1.3.18/`)

## Building from source

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File coop\build_all.ps1
```

This compiles `SuperRRCoop.dll`, patches `_backup_original/data.win` → `_work/data.win`, and packages the test build into `_work/game/`.

To package a standalone ready-to-run release zip:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File coop\package_release.ps1
```

## Releasing

Run `powershell -NoProfile -ExecutionPolicy Bypass -File coop\package_release.ps1 -Suffix RC3` to create a named local candidate in `_dist`. Add `-UpdateOnly` to package just `data.win` and `SuperRRCoop.dll` for existing installations. The full package uses the example configuration. Both variants check every archived file against its source. Omitting the suffix rebuilds the standard release archive.

Release notes are tracked in the repository, in English: `docs/RELEASE_NOTES_v<version>.md`.
Publish (or update) the GitHub release from that file, never from a gitignored local note:

```powershell
gh release create v<version> _dist\Hotline_Miami_Super_RR_Coop.zip _dist\Hotline_Miami_Super_RR_Coop_update.zip --notes-file docs\RELEASE_NOTES_v<version>.md
gh release edit v<version> --notes-file docs\RELEASE_NOTES_v<version>.md
```

## Folder Structure

| Path | Description |
|---|---|
| `coop/dll/` | C++ source for `SuperRRCoop.dll` (ENet networking) |
| `coop/gml/` | New GML scripts and objects (`objCoopNet`, `objCoopPuppet`) |
| `coop/hooks/` | Hooks into existing game events |
| `coop/patch/` | UTMT patcher script (`ApplyCoop.csx`) + special enemy retarget rules |
| `coop/dist/` | Firewall helper scripts (`coop_firewall.bat` / `.ps1`) |
| `coop_notes/` | Architecture design, reviewer notes, subsystem maps |
| `decompiled/` | Decompiled reference code of the original game |

## Configuration

Settings are saved in `coop.ini` next to the executable:

```ini
[coop]
ip=100.x.x.x
port=27515
name=Player1
windowed=0
```

## License

This mod is provided for personal use. Hotline Miami is © Devolver Digital / Dennaton Games.

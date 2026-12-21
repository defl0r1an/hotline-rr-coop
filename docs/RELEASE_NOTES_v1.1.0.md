Two-player online co-op for Hotline Miami Super R-R 29.10.0 on Windows.

## Install or update

- **New installation** — extract [the full build](https://github.com/defl0r1an/hotline-rr-coop/releases/download/v1.1.0/Hotline_Miami_Super_RR_Coop.zip) into a separate folder on each PC.
- **Existing installation** — close the game and extract [the two-file update](https://github.com/defl0r1an/hotline-rr-coop/releases/download/v1.1.0/Hotline_Miami_Super_RR_Coop_update.zip) beside the executable on both PCs. Replace `data.win` and `SuperRRCoop.dll`. Keep each PC's own `coop.ini`.

Both players need v1.1.0. In **CO-OP**, one player selects **HOST GAME** and the other enters the host's LAN or VPN address and selects **JOIN GAME**. The host chooses the chapter.

## Changes since v1.0.0

- Press **F8** in the main menu to rejoin the host. On the same floor and attempt, the game can restore the last reported position, weapon and ammunition or return a dead player to spectator mode. Special characters and interrupted animations have limited recovery.
- The host sends a fresh world snapshot after loading. Messages from a previous floor or attempt are discarded.
- The host resolves competing weapon pickups and executions. Simultaneous restart requests trigger one shared restart.
- Fixed duplicate arrivals, elevator and ladder transitions, and a guest crash on the way back from the janitors.
- Improved synchronization in the hospital, morgue, mansion, van and sewer scenes. Both living players must approach the mansion phone. The host picks up the special pistol.
- Biker's throwing knives reach the host. Guests now see the knockdown and receive the wounded outcome if Jacket wins.

## Test coverage

Two local game processes passed 76 checkpoints in 65 rooms and 13 encounter checks with 100 ms of added delay each way and 5% simulated loss on unreliable packets. Separate tests covered both Jacket outcomes, a panther kill and restart, and competing inputs at 150 ms each way with 10% loss.

The scripted checks position players, skip some ordinary combat and advance selected scenes. A continuous manual playthrough and a live two-PC VPN session remain unverified for this release.

## SHA-256

```text
7edb74ae94278dfd6079d5699bd001410f2f30424bb5f50027d9c59ffa6a2362  Hotline_Miami_Super_RR_Coop.zip
225af95e6188b7e2d41cb1b2918859cdd8a4d8c1a218f328d91a19c18ebafa61  Hotline_Miami_Super_RR_Coop_update.zip
```

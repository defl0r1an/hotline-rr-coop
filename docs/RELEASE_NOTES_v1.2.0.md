Two-player online co-op for Hotline Miami Super R-R 29.10.0 on Windows.

## Install or update

- **New installation** — extract [the full Windows build (327 MiB)](https://github.com/defl0r1an/hotline-rr-coop/releases/download/v1.2.0/Hotline_Miami_Super_RR_Coop.zip) into a separate folder on each PC.
- **Existing installation** — close the game on both PCs. Extract [the two-file update (60 MiB)](https://github.com/defl0r1an/hotline-rr-coop/releases/download/v1.2.0/Hotline_Miami_Super_RR_Coop_update.zip) beside the executable on each PC. Replace `data.win` and `SuperRRCoop.dll`. Keep each player's own `coop.ini`.

Both players need v1.2.0 with protocol 7. Replace any earlier test build on both PCs. In **CO-OP**, one player selects **HOST GAME** and the other enters the host's LAN or VPN address and selects **JOIN GAME**.

## Playing together

- Press F9 to offer, accept or cancel a pause. Either player can resume. The network stays connected while the game waits.
- A fallen player spectates until the next floor or a shared restart. Reconnecting on the same attempt preserves spectator mode. If both players fall, press R to restart together.
- The guest can finish fighting Biker after the host falls. In scenes that require a living host, the guest can hold R for 1.5 seconds at the `HOST DOWN` prompt to restart the entire floor.
- Hold Tab to see the host's score and chapter kill counters. The arrow at the edge points to your partner. Red means they are down.
- The status line displays round-trip time including both game loops, variation in that time and the percentage of missed player updates over the latest sample.

## Synchronization

- Guest melee attacks travel separately from motion updates. The host resolves the sampled attack with the guest's mask, direction, position and power. Bullet and throw hits carry the shooter's mask. Built-in mask variants and special face frames are replicated. Matching custom slots require the same files on both PCs.
- Ordinary straight guest bullets can catch up by up to five simulation steps across empty space. A wall, door or target stops this advance. Delayed melee reports can be rejected when the player has moved away or got behind cover.
- The host sends a reliable world snapshot at entry, after a pause and approximately every 4.2 seconds. It repairs missing objects, removes stale copies and refreshes stopped doors. Older position and door packets cannot overwrite a newer update.
- The guest sees `SYNCING FLOOR` until the first complete snapshot. A visible partner alone cannot confirm that enemies and pickups have arrived. Claims, exit requests and pause requests wait for that snapshot.
- Rejoining a live attempt can restore position and ammunition for Biker and Griffin as well as Jacket. A special animation uses the most recent restorable state. If the guest disconnects before a ground finish completes, the host restores the downed enemy. Dialogues and encounter state are sent again when the guest is ready.

## Limits

The original host still drives the story and local saves. Between cooperative floors the guest sees the host's stage and available conversation text in the menu. Some scripted finishes, special items and dialogue choices still require the host. Counters track credited kills, not a second independent score or save. Environmental effects, chain reactions, shield use and unusual boss scripts can differ from direct attacks. The catch-up logic does not rewind the world. Very high latency can still delay pickups, cause visible corrections and change the outcome of a close fight.

## Validation

Two local game processes ran on a private desktop with separate frame caps. The test driver cycles one-way delays between 25 and 400 ms and drops a configured percentage of unreliable datagrams. Protocol 7 checks cover host and guest deaths, continued spectator mode, the guest finishing Biker, a shared restart after both deaths and a survivor requesting a new attempt in the mansion.

### Earlier 1.2.0 tests on protocol 6

The campaign run checked 76 entries and transitions. The encounter run checked 13 scripted fights and scenes. Both used a 15 FPS guest cap and 7% loss. The host and guest median frame rates were 21/15 in the campaign and 24/15 in the encounters. The separate 10% loss stress run used a 15 FPS host cap. It checked independent masks, repairs after removing a weapon and adding a spurious ghost, pause and resume with the same frame and floor, guest kill credit, a punch and a moving bullet. Simultaneous inputs in the race test arrived 5 to 33 ms apart. Separate checks covered a reconnect during dialogue, host loss, joining a replacement host, both deaths and a shared restart.

With a 15 FPS host and a faster guest, room 144 first reported a partner before the two janitors arrived. After the snapshot readiness fix, all 76 campaign checks passed at 10% loss, with median frame rates of 15/22. The guest logged a complete snapshot before reporting each floor. In room 144 the first snapshot took 865 ms. The two campaign runs each cover 27 entries, 40 transitions through in-game exits and 9 scripted transitions, in 65 distinct rooms.

Separate tests confirmed that disconnecting before a guest finish restores the downed opponent and that a completed Tiger finish still produces a corpse. The alternate Jacket outcome and the panther bite with a shared floor restart also passed. After a disconnect during a shared pause, the host resumed on the same frame and a rejoining Biker or Griffin recovered the saved ammunition. A repeat of the simultaneous actions after the readiness change passed with 13–39 ms between inputs, at median frame rates of 24/15 and 10% loss.

Tests enter chapters directly, position players, shorten some timers and skip combat between checkpoints. Real VPN play, distinct machines and an uninterrupted manual playthrough remain unverified.

## SHA-256

```text
d282a8da881d1aa235368b3ebc4c4aa0a46970bfe499a1bb38e965e77dcd771c  Hotline_Miami_Super_RR_Coop.zip
6cb685a0a5c3fbb71e2d84a20ce86fe4b9a80c31ade547d3158e6c047e766d10  Hotline_Miami_Super_RR_Coop_update.zip
```

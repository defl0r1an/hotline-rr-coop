// Restart this PC's floor the game's way (objEffector's R handler) past the co-op gate. On the host it also tells
// the client (115 for two deaths, 118 for a survivor's explicit scripted retry).
if (global.coop_role == 1 && global.coop_restart_sent == global.coop_epoch) { exit; }
if (global.coop_role == 1)
{
    global.coop_restart_sent = global.coop_epoch;
    if (argument0) { scrCoopBeginFloor(118); }
    else { scrCoopBeginFloor(115); }
    external_call(global.coop_f_wi, room);
    external_call(global.coop_f_end, 1);
}
else
{
    // ROOM may arrive either side of the fade. Wait for both it and the local Room Start.
    global.coop_epoch = 0;
    global.coop_host_epoch = 0;
    global.coop_wait_restart = 1;
    if (argument0)
    {
        // The native restart expects the player to be gone before the fade.
        with (objPlayer) { persistent = false; instance_destroy(); }
    }
}
global.coop_restart_ok = 1;
with (objEffector)
{
    if (object_index == objEffectorHouse)
    {
        // Boss floors: objEffectorHouse's own R handler only serves rmAlley; the bosses' handlers restart with
        // objEffector.fade = 1 (the fade's end calls room_restart in those rooms).
        fade = 1;
    }
    else
    {
        event_perform(ev_keypress, ord("R"));
    }
}
global.coop_restart_ok = 0;
if (argument0) { external_call(global.coop_f_log,"floor restart (survivor retry) in " + room_get_name(room)); }
else { external_call(global.coop_f_log, "floor restart (both players dead) in " + room_get_name(room)); }

// These floors expect the previous room's persistent player. A peer can also load them directly.
var body, gate, px, py, who, side, n, i, j;
body = instance_find(objPlayer, 0);
if (instance_exists(body) && body.x >= 10 && body.y >= 10 && body.x < room_width - 10 && body.y < room_height - 10) { exit; }
if (instance_exists(objPlayerDead)) { exit; }
who = objPlayerBiker;
if (room == rmPhoneHomUpstairs) { who = objPlayerMouse; }
gate = objElevator;
if (room == rmGriffinUpstairs)
{
    gate = objTransitioner;
    who = objPlayerGriffin;
}
n = instance_number(gate);
for (i = 0; i < n; i += 1)
{
    side = instance_find(gate, i);
    if (!instance_exists(side)) { continue; }
    for (j = 0; j < 8; j += 1)
    {
        px = side.x + 48 + 8 * (j mod 4);
        py = side.y;
        if (gate == objTransitioner) { py += 24; }
        if (j >= 4) { px = side.x - 48 - 8 * (j mod 4); }
        if (px < 12 || px > room_width - 12 || collision_circle(px, py, 12, objSolid, false, true) != noone) { continue; }
        if (!instance_exists(body)) { body = instance_create(px, py, who); }
        if (!instance_exists(body)) { exit; }
        body.x = px;
        body.y = py;
        body.persistent = false;
        if (who == objPlayerMouse)
        {
            global.checkpointx = px;
            global.checkpointy = py;
        }
        if (who != objPlayerMouse && global.coop_transit_obj == who) { body.ammo = global.coop_transit_ammo; }
        external_call(global.coop_f_log, "co-op arrival " + object_get_name(who) + " at " + string(px) + "," + string(py));
        exit;
    }
}

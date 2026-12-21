// A persistent lift passenger can meet the room's saved player on a return visit. Keep the
// passenger, including its current loadout. Never remove cutscene actors or execution objects.
var body, gate, current, i, copies;
if (room == rmJanitors && global.coop_previous_room == rmHideout && instance_exists(objManhole))
{
    objManhole.enter = 1;
    with (objPlayerBikerHouse) { x = 288; y = 400; }
}
copies = instance_number(objPlayerMouse);
body = noone;
for (i = 0; i < instance_number(objPlayerMouse); i += 1)
{
    current = instance_find(objPlayerMouse,i);
    if (instance_exists(current) && (body == noone || (current.persistent && room != global.level))) { body = current; }
}
if (instance_exists(body))
{
    coop_primary = body;
    with (objPlayerMouse)
    {
        if (id != other.coop_primary)
        {
            external_call(global.coop_f_log, "discarded duplicate player on arrival at " + room_get_name(room));
            instance_destroy();
        }
    }
    if (room == rmMansionEntrance && copies > 1)
    {
        body.x = 224;
        body.y = 528;
        body.persistent = false;
    }
    if (room == rmMansionMainHall && (body.x < 12 || body.y < 12 || body.x >= room_width - 12 || body.y >= room_height - 12))
    {
        body.x = 224;
        body.y = 496;
        body.persistent = false;
        global.checkpointx = body.x;
        global.checkpointy = body.y;
        view_xview[0] = body.x - view_wview[0] / 2;
        view_yview[0] = body.y - view_hview[0] / 2;
    }
    if (global.coop_previous_room == rmPoliceHQFloor2 && (room == rmPoliceHQFloor3 || room == rmPoliceHQFloor3TigerHard) && instance_exists(objElevator))
    {
        body.x = objElevator.x + 2;
        body.y = objElevator.y - 1;
        body.persistent = false;
        body.move = 0;
        global.checkpointx = body.x;
        global.checkpointy = body.y;
    }
}
if (instance_exists(objPlayer) && instance_exists(objElevator))
{
    gate = instance_nearest(objPlayer.x,objPlayer.y,objElevator);
    if (instance_exists(gate) && point_distance(gate.x,gate.y,objPlayer.x,objPlayer.y) < 30)
    {
        global.coop_lift_entry = gate;
    }
}

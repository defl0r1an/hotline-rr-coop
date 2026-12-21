// Room End: destroy dead bodies so they do not persist into the room's persistent save
if (global.coop_active || global.coop_client_floor)
{
    global.coop_previous_room = room;
    global.coop_transit_obj = noone;
    if (instance_exists(objPlayerBiker) || instance_exists(objPlayerGriffin))
    {
        global.coop_transit_obj = objPlayer.object_index;
        global.coop_transit_ammo = objPlayer.ammo;
    }
    with (objPlayerDead) { instance_destroy(); }
}

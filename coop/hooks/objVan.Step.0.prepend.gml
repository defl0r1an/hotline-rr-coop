if (global.coop_client_floor && global.coop_role == 2)
{
    exit;
}
if (global.coop_active && global.coop_role == 1 && instance_exists(objCoopPuppet))
{
    if (objCoopPuppet.p_kind == 1 && objCoopPuppet.coop_hit_cd == 0 && place_meeting(x, y, objCoopPuppet))
    {
        objCoopPuppet.coop_hit_cd = 60;
        scrCoopBeginFloor(96);
        external_call(global.coop_f_wi, room);
        external_call(global.coop_f_w4, x, y, 4, 0);
        external_call(global.coop_f_end, 1);
    }
}

if (global.coop_active && global.coop_role == 2)
{
    if (called == 1 && answered == 0 && instance_exists(objPlayer) && point_distance(x, y, objPlayer.x, objPlayer.y) <= 40)
    {
        if (scrCoopPartnerNear(140))
        {
            scrCoopBeginFloor(51);
            external_call(global.coop_f_wi, room);
            external_call(global.coop_f_wi, round(x));
            external_call(global.coop_f_wi, round(y));
            external_call(global.coop_f_end, 1);
        }
    }
    exit;
}
if (!scrCoopPartnerNear(140))
{
    exit;
}

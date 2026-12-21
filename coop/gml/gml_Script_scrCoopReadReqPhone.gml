var px, py, ph;
if (external_call(global.coop_f_ri) != room)
{
    exit;
}
px = external_call(global.coop_f_ri);
py = external_call(global.coop_f_ri);
if (global.coop_active && global.coop_role == 1 && instance_exists(objCoopPuppet) && !instance_exists(objPhoneConversation))
{
    if (objCoopPuppet.p_kind != 1 || objCoopPuppet.stale > 60 || point_distance(px, py, objCoopPuppet.x, objCoopPuppet.y) > 48)
    {
        exit;
    }
    ph = instance_nearest(px, py, objPhone);
    if (ph != noone && point_distance(ph.x, ph.y, px, py) < 32)
    {
        with (ph)
        {
            event_perform(ev_mouse, 54);
        }
    }
    else
    {
        ph = instance_nearest(px, py, objBossPhone);
        if (ph != noone && point_distance(ph.x, ph.y, px, py) < 32)
        {
            with (ph)
            {
                event_perform(ev_mouse, 54);
            }
        }
    }
}

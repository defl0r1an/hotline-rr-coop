// A late joiner also needs doors that stopped moving while they were away.
with (objDoorV)
{
    if (other.coop_snapshot || abs(swingspeed) > 0 || (other.coop_frame mod 60) == 0)
    {
        scrCoopBeginFloor(70);
        external_call(global.coop_f_wi, room);
        external_call(global.coop_f_wi, round(x));
        external_call(global.coop_f_wi, round(y));
        external_call(global.coop_f_wi, global.coop_serial);
        external_call(global.coop_f_wi, object_index);
        external_call(global.coop_f_wf, image_angle);
        external_call(global.coop_f_wf, swingspeed);
        external_call(global.coop_f_end, other.coop_snapshot);
    }
}

var dx, dy, d_angle, d_speed, d_inst;
if (external_call(global.coop_f_ri) != room)
{
    exit;
}
dx = external_call(global.coop_f_ri);
dy = external_call(global.coop_f_ri);
d_angle = external_call(global.coop_f_rf);
d_speed = external_call(global.coop_f_rf);

d_inst = instance_nearest(dx, dy, objDoorV);
if (d_inst != noone && instance_exists(d_inst))
{
    if (point_distance(d_inst.x, d_inst.y, dx, dy) < 16)
    {
        d_inst.image_angle = d_angle;
        d_inst.swingspeed = d_speed;
        d_inst.swinger = abs(d_speed) > 0;
    }
}

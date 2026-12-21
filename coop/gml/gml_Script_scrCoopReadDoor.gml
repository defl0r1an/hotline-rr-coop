var dx, dy, d_angle, d_speed, d_inst;
if (external_call(global.coop_f_ri) != room)
{
    exit;
}
dx = external_call(global.coop_f_ri);
dy = external_call(global.coop_f_ri);
var door_rev, door_type, key;
door_rev = external_call(global.coop_f_ri);
door_type = external_call(global.coop_f_ri);
d_angle = external_call(global.coop_f_rf);
d_speed = external_call(global.coop_f_rf);

if (!object_exists(door_type) || (door_type != objDoorV && object_get_parent(door_type) != objDoorV && door_type != objMorgueDoor)) { exit; }
d_inst = instance_nearest(dx, dy, door_type);
if (d_inst != noone && instance_exists(d_inst))
{
    if (d_inst.object_index == door_type && point_distance(d_inst.x, d_inst.y, dx, dy) < 4)
    {
        key = -d_inst.id;
        if (ds_map_exists(global.coop_versions,key))
        {
            if (ds_map_find_value(global.coop_versions,key) > door_rev) { exit; }
            ds_map_replace(global.coop_versions,key,door_rev);
        }
        else { ds_map_add(global.coop_versions,key,door_rev); }
        d_inst.image_angle = d_angle;
        d_inst.swingspeed = d_speed;
        d_inst.swinger = abs(d_speed) > 0;
    }
}

var coop_door;
if (!global.coop_active)
{
    instance_destroy();
    exit;
}
// Hide the partner if their updates stop (1.5 s); objCoopNet removes the puppet on room changes.
stale = (external_call(global.coop_f_time) - p_seen_ms) * 0.06;
if (coop_hit_cd > 0)
{
    coop_hit_cd -= 1;
}
if (stale > 90)
{
    p_kind = 0;
}
if (point_distance(x, y, t_x, t_y) > 48)
{
    x = t_x;
    y = t_y;
}
else
{
    var mixrate;
    mixrate = clamp(global.coop_tick_ms / (32 + min(32,global.coop_jitter * 0.2)),0.23,0.94);
    x += (t_x - x) * mixrate;
    y += (t_y - y) * mixrate;
}
// Fields the special enemies read (see Create).
myxspeed = x - xprevious;
myyspeed = y - yprevious;
legindex = p_legimg;
maskindex = p_mask;
prevsprite = sprite_index;
if (sprite_index != last_sprite && sprite_index >= 0)
{
    scrUpdateMaskPos(sprite_index);
    last_sprite = sprite_index;
}
// Only reliable swing samples deal damage. A stalled pose must not hit once per host frame.
if (global.coop_role == 1 && p_kind == 1 && sprite_index >= 0)
{
    dir = p_ang;
    left = p_left;
    speed = 0;
    friction = 0;
}
// Host: puppet opens doors on contact so client can push and slam doors
if (global.coop_role == 1 && p_kind == 1)
{
    coop_door = instance_place(x, y, objDoorV);
    if (coop_door != noone)
    {
        with (coop_door)
        {
            if (solid == 0 && abs(swingspeed) <= 3.5)
            {
                swinger = 1;
                if (abs(swingspeed) < 2)
                {
                    audio_play_sound(sndDoorOpen, 0, false);
                }
                if (object_index == objDoorH || object_index == objDoorDoneH)
                {
                    if (x > other.x && other.y < y) swingspeed = -7;
                    else if (x > other.x && other.y > y) swingspeed = 7;
                    else if (other.y < (y + lengthdir_y(32, image_angle))) swingspeed = -7;
                    else swingspeed = 7;
                }
                else if (object_index == objDoorH2)
                {
                    if (x > other.x && other.y < y) swingspeed = 7;
                    else if (x > other.x && other.y > y) swingspeed = -7;
                    else if (other.y < (y + lengthdir_y(32, image_angle))) swingspeed = 7;
                    else swingspeed = -7;
                }
                else if (object_index == objDoorV2)
                {
                    if (y > other.y && other.x < x) swingspeed = -8;
                    else if (y > other.y && other.x > x) swingspeed = 8;
                    else if (other.x < (x + lengthdir_x(32, image_angle + 270))) swingspeed = -8;
                    else swingspeed = 8;
                }
                else
                {
                    if (y > other.y && other.x < x) swingspeed = 8;
                    else if (y > other.y && other.x > x) swingspeed = -8;
                    else if (other.x < (x + lengthdir_x(32, image_angle + 270))) swingspeed = 8;
                    else swingspeed = -8;
                }
            }
        }
    }
}

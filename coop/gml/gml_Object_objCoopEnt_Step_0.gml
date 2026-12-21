if (!global.coop_active)
{
    instance_destroy();
    exit;
}
// Changed entities arrive up to 20 times a second, everything at least once a second; DESPAWN removes them
// normally, the timeout only catches lost messages.
stale = external_call(global.coop_f_time) - last_update_ms;
if (stale > 6500)
{
    instance_destroy();
    exit;
}
if (point_distance(x, y, t_x, t_y) > 64)
{
    x = t_x;
    y = t_y;
}
else
{
    var rate;
    rate = clamp(global.coop_tick_ms / (42 + min(20,global.coop_jitter * 0.15)),0.24,0.9);
    x += (t_x - x) * rate;
    y += (t_y - y) * rate;
}

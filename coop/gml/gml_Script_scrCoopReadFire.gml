// FIRE (80) on the host, EFIRE (81) / host bullets (82) on the client: re-creates the partner's projectile here
// (field order in scrCoopFireSend). argument0 = message type.
var r, obj, spr, px, py, dir, spd, ang, fr, xs, ys, b;
r = external_call(global.coop_f_ri);
obj = external_call(global.coop_f_ri);
spr = external_call(global.coop_f_ri);
px = external_call(global.coop_f_rf);
py = external_call(global.coop_f_rf);
dir = external_call(global.coop_f_rf);
spd = external_call(global.coop_f_rf);
ang = external_call(global.coop_f_rf);
fr = external_call(global.coop_f_rf);
xs = external_call(global.coop_f_rf);
ys = external_call(global.coop_f_rf);
var fire_mask;
fire_mask = external_call(global.coop_f_ri);
if (!global.coop_active || r != room || !object_exists(obj))
{
    exit;
}
if (argument0 == 80 && global.coop_role != 1)
{
    exit;
}
if (argument0 == 81 && (global.coop_role != 2 || obj != objEBullet || global.coop_restore > 0))
{
    exit;
}
if (argument0 == 82 && global.coop_role != 2)
{
    exit;
}
// Accept only the projectile families sent by scrCoopSendShots.
if (argument0 != 81 && obj != objBullet && object_get_parent(obj) != objBullet && obj != objFlame && obj != objExplosion && obj != objExplosionSkippy)
{
    if (!(argument0 == 82 && obj == objBottleExplosion) && !(argument0 == 80 && obj == objThrowingKnife))
    {
        exit;
    }
}
if (argument0 == 82 && test_auto == 3)
{
    external_call(global.coop_f_log, "test: client received host projectile " + object_get_name(obj));
}
// Advance only straight player bullets over empty space. The native collision event
// must still resolve every impact, including intervening doors, glass and bosses.
if (argument0 == 80 && obj == objBullet && spd > 0 && spd <= 48 && fr == 0)
{
    var steps, nx, ny;
    steps = min(5,floor(global.coop_latency * 0.5 / global.coop_tick_ms));
    repeat (steps)
    {
        nx = px + lengthdir_x(spd,dir);
        ny = py + lengthdir_y(spd,dir);
        if (collision_line(px,py,nx,ny,objSolid,0,1) || collision_line(px,py,nx,ny,objDoorV,0,1) || collision_line(px,py,nx,ny,objGlassPanelH,0,1) || collision_line(px,py,nx,ny,objEnemy,0,1) || collision_line(px,py,nx,ny,objBoss,0,1) || collision_line(px,py,nx,ny,objKnockedOut,0,1) || collision_line(px,py,nx,ny,objMiscEnemy,0,1) || collision_line(px,py,nx,ny,objSwat,0,1) || collision_line(px,py,nx,ny,objPanther,0,1)) { break; }
        px = nx;
        py = ny;
    }
}
b = instance_create(px, py, obj);
ds_map_add(global.coop_net_ids, b, 100 + clamp(fire_mask,0,27));
b.direction = dir;
b.speed = spd;
b.image_angle = ang;
b.friction = fr;
b.image_xscale = xs;
b.image_yscale = ys;
if (sprite_exists(spr))
{
    b.sprite_index = spr;
}
if (argument0 == 80 && obj != objThrowingKnife)
{
    coop_heard = 1;  // enemies near the puppet hear the shot (objCoopNet, after the message loop)
}

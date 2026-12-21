// Host, reliable channel. Replay each sampled contact once, independent of host render rate.
var q, ss, px, py, frame_i, ang, hand, mask, power, rounds, oldmask, oldpower, oldactor, ox, oy, os, oi, od, ol, oa, before_k;
ss = external_call(global.coop_f_ri);
px = external_call(global.coop_f_rf);
py = external_call(global.coop_f_rf);
frame_i = external_call(global.coop_f_rf);
ang = external_call(global.coop_f_rf);
hand = external_call(global.coop_f_rf);
mask = external_call(global.coop_f_rf);
power = external_call(global.coop_f_rf);
rounds = external_call(global.coop_f_rf);
var old_energy;
old_energy = global.EnergieSkippyGun;
q = instance_find(objCoopPuppet,0);
if (!instance_exists(q) || !sprite_exists(ss) || mask < 0 || mask > 27 || px < -32 || px > room_width + 32 || py < -32 || py > room_height + 32) { exit; }
if (q.p_kind == 2 || point_distance(q.t_x,q.t_y,px,py) > 112) { exit; }
oldmask = global.maskindex;
oldpower = global.powerIgel;
oldactor = global.my_id;
before_k = global.kills;
global.maskindex = mask;
global.powerIgel = power;
global.EnergieSkippyGun = external_call(global.coop_f_ri);
ox = q.x;
oy = q.y;
os = q.sprite_index;
oi = q.image_index;
od = q.dir;
ol = q.left;
oa = q.ammo;
q.x = px;
q.y = py;
q.sprite_index = ss;
q.image_index = frame_i;
q.dir = ang;
q.left = hand;
q.ammo = rounds;
q.maskindex = mask;
with (q)
{
    scrCoopPuppetAttack();
    scrCoopPuppetPunch();
}
global.my_id = oldactor;
global.maskindex = oldmask;
global.powerIgel = oldpower;
global.EnergieSkippyGun = old_energy;
global.coop_guest_delta += max(0,global.kills - before_k);
if (instance_exists(q))
{
    q.x = ox;
    q.y = oy;
    q.sprite_index = os;
    q.image_index = oi;
    q.dir = od;
    q.left = ol;
    q.ammo = oa;
    q.maskindex = q.p_mask;
}

// Reads a partner PSTATE (32; field order in scrCoopSendPState) and applies it to objCoopPuppet,
// creating the puppet when the partner is on this PC's floor. Fields are always read in full.
var r, k, o, spr, lspr, m, mon, thr, px, py, img, ang, lft, xs, ys, al, limg, ldir, lt, pup;
r = external_call(global.coop_f_ri);
k = external_call(global.coop_f_ri);
o = external_call(global.coop_f_ri);
spr = external_call(global.coop_f_ri);
lspr = external_call(global.coop_f_ri);
m = external_call(global.coop_f_ri);
mon = external_call(global.coop_f_ri);
thr = external_call(global.coop_f_ri);
px = external_call(global.coop_f_rf);
py = external_call(global.coop_f_rf);
img = external_call(global.coop_f_rf);
ang = external_call(global.coop_f_rf);
lft = external_call(global.coop_f_rf);
xs = external_call(global.coop_f_rf);
ys = external_call(global.coop_f_rf);
al = external_call(global.coop_f_rf);
limg = external_call(global.coop_f_rf);
ldir = external_call(global.coop_f_rf);
lt = external_call(global.coop_f_rf);
var checkpoint_ammo, checkpoint_weapon;
checkpoint_ammo = external_call(global.coop_f_rf);
checkpoint_weapon = external_call(global.coop_f_ri);
var r_skin, r_power, r_serial, r_life;
r_skin = external_call(global.coop_f_ri);
r_power = external_call(global.coop_f_ri);
r_serial = external_call(global.coop_f_ri);
r_life = external_call(global.coop_f_ri);
global.coop_ps_in += 1;
if (!global.coop_active || r != room || k < 0 || k > 2 || (k != 0 && !sprite_exists(spr)) || (lspr >= 0 && !sprite_exists(lspr)))
{
    // A delayed update from another room must not remove the current partner.
    exit;
}
if (coop_last_ps >= 0 && r_serial > coop_last_ps) { coop_gap += r_serial - coop_last_ps - 1; }
coop_last_ps = r_serial;
coop_seen += 1;
if (coop_seen >= 60)
{
    global.coop_loss = round(100 * coop_gap / (coop_seen + coop_gap));
    coop_seen = 0;
    coop_gap = 0;
}
if (global.coop_role == 1 && peer_hello && peer_key != "" && ready_room == room && (k == 2 || (k == 1 && ((o == objPlayerMouse && checkpoint_weapon != -999) || o == objPlayerBiker || o == objPlayerGriffin))))
{
    global.coop_saved_key = peer_key;
    global.coop_saved_kind = k;
    global.coop_saved_x = px;
    global.coop_saved_y = py;
    global.coop_saved_weapon = checkpoint_weapon;
    global.coop_saved_ammo = checkpoint_ammo;
    global.coop_saved_mask = m;
    if (test_auto == 11 && checkpoint_weapon == 28 && checkpoint_ammo == 5 && coop_test_loadout == 0)
    {
        coop_test_loadout = 1;
        external_call(global.coop_f_log, "test: stored pistol 5 at " + string(round(px)) + "," + string(round(py)));
    }
}
pup = instance_find(objCoopPuppet, 0);
if (!instance_exists(pup))
{
    pup = instance_create(px, py, objCoopPuppet);
    external_call(global.coop_f_log, "partner puppet created in " + room_get_name(room));
}
pup.stale = 0;
pup.p_seen_ms = external_call(global.coop_f_time);
pup.p_skin = clamp(r_skin,0,11);
pup.p_face = external_call(global.coop_f_ri);
pup.p_face_frame = external_call(global.coop_f_rf);
pup.p_power = r_power;
pup.p_life = r_life;
if (k == 2 && pup.p_kind != 2)
{
    external_call(global.coop_f_log, "partner died in " + room_get_name(room));
}
pup.p_kind = k;
pup.p_obj = o;
pup.t_x = px;
pup.t_y = py;
if (k != 0 && sprite_exists(spr))
{
    pup.sprite_index = spr;
    pup.image_index = img;
    pup.image_xscale = xs;
    pup.image_yscale = ys;
    pup.image_alpha = al;
}
pup.p_ang = ang;
pup.p_left = lft;
pup.p_legspr = lspr;
pup.p_legimg = limg;
pup.p_legdir = ldir;
pup.p_mask = clamp(m,0,27);
pup.p_maskon = mon;
pup.p_thr = thr;
pup.p_light = lt;
pup.ammo = checkpoint_ammo;

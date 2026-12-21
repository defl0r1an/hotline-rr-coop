// Called as the player before the original script can change the inventory or body.
var op, pick, n, k, obj, xs, ys, ok;
if (!global.coop_active) { return 0; }
op = argument0;
if (global.coop_role == 1)
{
    if (op < 3 || !instance_exists(global.coop_claim) || global.coop_claim_action < 3) { return 0; }
    pick = global.coop_claim;
    return point_distance(x,y,pick.x,pick.y) < 64;
}
if (global.coop_role != 2) { return 0; }
if (global.coop_syncing) { return 1; }
if (global.coop_grant == noone && global.coop_claim != noone) { return 1; }
obj = objWeapon;
if (op >= 3) { obj = objKnockedOut; }
n = instance_number(obj);
for (k = 0; k < n; k += 1)
{
    pick = instance_find(obj,k);
    if (!instance_exists(pick)) { continue; }
    ok = point_distance(x,y,pick.x,pick.y) < 32;
    if (op >= 3)
    {
        xs = pick.image_xscale;
        ys = pick.image_yscale;
        pick.image_xscale = 3;
        pick.image_yscale = 3;
        ok = place_meeting(x,y,pick);
        pick.image_xscale = xs;
        pick.image_yscale = ys;
    }
    if (!ok) { continue; }
    if (global.coop_grant != noone) { return pick != global.coop_grant; }
    if (!ds_map_exists(global.coop_net_ids,pick)) { return 0; }
    global.coop_claim_seq += 1;
    global.coop_claim = pick.coop_nid;
    global.coop_claim_body = id;
    global.coop_claim_action = op;
    global.coop_claim_time = external_call(global.coop_f_time) + 3200;
    scrCoopSendClaim(71,global.coop_claim,op,global.coop_claim_seq);
    return 1;
}
return global.coop_grant != noone;

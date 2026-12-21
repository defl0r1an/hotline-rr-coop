var r, nid, op, seq, allowed, p, g, obj;
r = external_call(global.coop_f_ri);
nid = external_call(global.coop_f_ri);
op = external_call(global.coop_f_ri);
seq = external_call(global.coop_f_ri);
if (r != room || !global.coop_active || nid < 100000) { exit; }
if (global.coop_role == 1 && argument0 == 71)
{
    allowed = 0;
    p = instance_find(objCoopPuppet,0);
    if (instance_exists(nid) && instance_exists(p) && p.p_kind == 1 && point_distance(p.t_x,p.t_y,nid.x,nid.y) < 104 && !instance_exists(global.coop_claim))
    {
        obj = nid.object_index;
        if ((op == 1 || op == 2) && (obj == objWeapon || obj == objSpecificWeapon || obj == objWeaponThrow)) { allowed = op; }
        if ((op == 3 || op == 4) && (obj == objKnockedOut || obj == objSubwayKnockedOut || obj == objFatKnockedOut)) { allowed = op; }
        if (allowed)
        {
            global.coop_claim = nid;
            global.coop_claim_time = external_call(global.coop_f_time) + 3600;
            global.coop_claim_action = op;
            global.coop_claim_seq = seq;
        }
    }
    if (test_auto == 3 || test_auto == 19) { external_call(global.coop_f_log,"claim " + string(nid) + " action=" + string(op) + " granted=" + string(allowed)); }
    scrCoopSendClaim(72,nid,allowed,seq);
    exit;
}
if (nid != global.coop_claim || seq != global.coop_claim_seq) { exit; }
if (argument0 == 73 && global.coop_role == 1) { scrCoopClearClaim(); exit; }
if (argument0 != 72 || global.coop_role != 2) { exit; }
p = global.coop_claim_body;
if (op != 0 && op == global.coop_claim_action && instance_exists(p) && ds_map_exists(global.coop_ents,nid))
{
    g = ds_map_find_value(global.coop_ents,nid);
    if (instance_exists(g) && ds_map_exists(global.coop_net_ids,g))
    {
        global.coop_grant = g;
        if (p.object_index == objPlayerMouse)
        {
            if (op == 1) { with (p) { scrPlayerPickUp(0,0,0,0,0); } }
            if (op == 2) { with (p) { scrPlayerPickUp2(); } }
            if (op == 3) { with (p) { scrKillShield(0,0,0,0,0); } }
        }
        else if (op == 4 && p.object_index == objPlayerBiker) { with (p) { scrMCKill(); } }
    }
}
// The normal Destroy event queues 66/67 before the release. Cancel cleanly if the player moved.
if (op != 0) { scrCoopSendClaim(73,nid,op,seq); }
scrCoopClearClaim();

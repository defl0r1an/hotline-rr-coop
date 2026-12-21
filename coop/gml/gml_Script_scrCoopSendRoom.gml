// Host: tells the client which floor to be on. argument0 = room, or -1 when the host is not on a co-op floor.
// ROOM (16): room i, level i, sequence d, hardmode i, title s, pretitle s, epoch i.
// Story globals always exist: scrCoopInit gives them defaults on first boot.
var lev, seq, hard, ti, pti;
lev = -1;
seq = 0;
hard = 0;
ti = "";
pti = "";
if (argument0 >= 0)
{
    lev = global.level;
    seq = global.sequence;
    hard = global.hardmode;
    ti = string(global.title);
    pti = string(global.pretitle);
}
external_call(global.coop_f_begin, 16);
external_call(global.coop_f_wi, argument0);
external_call(global.coop_f_wi, lev);
external_call(global.coop_f_wd, seq);
external_call(global.coop_f_wi, hard);
external_call(global.coop_f_ws, ti);
external_call(global.coop_f_ws, pti);
external_call(global.coop_f_wi, global.coop_epoch);
if (argument0 == room && global.coop_resume_offer > 0 && global.coop_saved_key == peer_key)
{
    external_call(global.coop_f_wi, global.coop_resume_offer);
    external_call(global.coop_f_wf, global.coop_saved_x);
    external_call(global.coop_f_wf, global.coop_saved_y);
    external_call(global.coop_f_wi, global.coop_saved_weapon);
    external_call(global.coop_f_wd, global.coop_saved_ammo);
    external_call(global.coop_f_wi, global.coop_saved_mask);
    external_call(global.coop_f_log, "resume: sending same-floor player state");
}
else
{
    external_call(global.coop_f_wi, 0);
}
if (argument0 == rmMadnessMorgue) { external_call(global.coop_f_wf,global.executionx); }
external_call(global.coop_f_end, 1);
external_call(global.coop_f_log, "ROOM sent: room " + string(argument0) + " level " + string(lev));

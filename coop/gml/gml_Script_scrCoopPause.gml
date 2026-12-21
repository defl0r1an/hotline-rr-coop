// 125: vote, withdraw, host-approved freeze, host-approved resume.
// Only objCoopNet stays active and the worker keeps servicing ENet.
var action, from_peer, freeze_now;
action = argument0;
from_peer = argument1;
freeze_now = global.coop_frozen;
if (action == -1)
{
    freeze_now = 0;
    coop_vote = 0;
    coop_peer_vote = 0;
}
else if (action <= 1)
{
    if (from_peer) { coop_peer_vote = action; }
    else
    {
        coop_vote = action;
        scrCoopBeginFloor(125);
        external_call(global.coop_f_wi,action);
        external_call(global.coop_f_end,1);
    }
    if (global.coop_role == 1)
    {
        freeze_now = coop_vote && coop_peer_vote;
        if (freeze_now != global.coop_frozen)
        {
            scrCoopBeginFloor(125);
            external_call(global.coop_f_wi,3 - freeze_now);
            external_call(global.coop_f_end,1);
        }
    }
}
else if (from_peer && global.coop_role == 2) { freeze_now = action == 2; }
if (freeze_now == global.coop_frozen) { exit; }
global.coop_frozen = freeze_now;
external_call(global.coop_f_freeze,freeze_now);
if (freeze_now)
{
    coop_retry_since = 0;
    coop_had_swat = instance_exists(objSwat);
    coop_frozen_at = coop_clock;
    instance_deactivate_all(true);
    external_call(global.coop_f_log,"team paused at frame " + string(coop_frame));
}
else
{
    instance_activate_all();
    coop_thaw = 1;
    if (!coop_had_swat) { instance_deactivate_object(objSwat); }
    if (global.coop_claim_time > 0) { global.coop_claim_time += coop_clock - coop_frozen_at; }
    with (objCoopPuppet) { p_seen_ms = other.coop_clock; }
    with (objCoopEnt) { last_update_ms = other.coop_clock; }
    coop_vote = 0;
    coop_peer_vote = 0;
    coop_snapshot = 1;
    external_call(global.coop_f_log,"team resumed at frame " + string(coop_frame));
}

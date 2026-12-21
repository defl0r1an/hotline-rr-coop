// Room Start: optional windowed mode for testing two copies on one PC (windowed=1 in coop.ini).
// The splash screen forces fullscreen in its Create event, which runs before this.
if (cfg_windowed)
{
    window_set_fullscreen(false);
}
global.coop_wait_restart = 0;
coop_last_ps = -1;
coop_seen = 0;
coop_gap = 0;
coop_audit_at = 0;
coop_audit_serial = -1;
global.coop_syncing = 0;
coop_stats_at = 0;
coop_pending_finish = 0;
coop_vote = 0;
coop_peer_vote = 0;
coop_rescue = 0;
coop_boss_wait = 0;
global.coop_actor = -1;
ds_map_clear(global.coop_repair);
ds_map_clear(global.coop_versions);
scrCoopClearClaim();
global.coop_saved_kind = 0;
global.coop_resume_offer = 0;
if (global.coop_role == 2)
{
    global.coop_epoch = 0;
}
else
{
    global.coop_epoch += 1;
}
if (sent_room == room)
{
    sent_room = -2;  // A floor restart can keep the same room number.
}
sent_done = 0;
ready_room = -1;
coop_snapshot = 0;
coop_jones = -100;
coop_dlg_current = -1;
coop_dlg_id = noone;
coop_phone_state = -1;
phonex = 0;
blackx = -15;
global.coop_death_sprite = -1;
global.coop_restart_cd = 0;
global.coop_restart_sent = -1;
global.coop_exit_cd = 0;
global.coop_ladder_ready = 0;
global.coop_lift_entry = noone;
ds_map_clear(coop_ent_sum);
ds_list_clear(coop_ent_list_prev);
ds_list_clear(coop_ent_list_now);
ds_map_clear(global.coop_net_ids);
ds_map_clear(global.coop_gone);
global.coop_spec_t = 0;
// Co-op: clean up stale dead player corpse if local player is alive
if (global.coop_state == 3 && instance_exists(objPlayer))
{
    with (objPlayerDead)
    {
        instance_destroy();
    }
}
if (global.coop_state == 3 && global.coop_role == 2)
{
    scrCoopClientRoomStart();
}
if (global.coop_state == 3 && global.PauseRestart == 0 && (room == rmPhoneHomUpstairsBiker || room == rmPhoneHomUpstairs || room == rmGriffinUpstairs))
{
    scrCoopArrival();
}
// A partner-triggered elevator does not carry a persistent player. The street spawn (352,0) is
// directly in the path of the van. Use the actual returning lift on both machines.
if (global.coop_state == 3 && global.PauseRestart == 0 && scrCoopOnFloor())
{
    scrCoopCheckArrival();
}
if (global.coop_state == 3 && global.PauseRestart == 0 && room == rmOfficeEntrance && global.coop_previous_room == rmOfficeFloor3 && instance_exists(objElevator))
{
    with (objPlayerMouse)
    {
        x = objElevator.x + 2;
        y = objElevator.y;
        global.checkpointx = x;
        global.checkpointy = y;
        xview = x - view_wview[0] / 2;
        yview = y - view_hview[0] / 2;
        view_xview[0] = xview;
        view_yview[0] = yview;
        external_call(global.coop_f_log, "office lift arrival " + string(x) + "," + string(y));
        global.coop_lift_entry = objElevator.id;
    }
}
external_call(global.coop_f_log, "room start " + room_get_name(room) + " state " + string(global.coop_state) + " role " + string(global.coop_role));
coop_test_t = 0;

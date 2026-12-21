// Begin Step: no game object uses it, so the network state is applied before any game logic runs.
var st, t, proto, ver, nm, fr, r_done, old_actor;
st = external_call(global.coop_f_state);
if (coop_thaw)
{
    coop_thaw = 0;
    with (objCoopPuppet) { p_seen_ms = other.coop_clock; }
    with (objCoopEnt) { last_update_ms = other.coop_clock; }
}
if (!global.coop_frozen && global.coop_claim_time > 0)
{
    if (external_call(global.coop_f_time) >= global.coop_claim_time) { scrCoopClearClaim(); }
}
global.coop_role = external_call(global.coop_f_role);
if (st != last_state)
{
    external_call(global.coop_f_log, "state " + string(last_state) + " -> " + string(st) + " in " + room_get_name(room));
    if (st == 3)
    {
        global.coop_partner = "";
        global.coop_notice_time = 0;
        ready_room = -1;
        ds_map_clear(coop_ent_skip);
        sent_room = -2;
        external_call(global.coop_f_begin, 1);
        external_call(global.coop_f_wi, coop_proto);
        external_call(global.coop_f_ws, coop_modver);
        external_call(global.coop_f_ws, my_name);
        external_call(global.coop_f_ws, global.coop_player_key);
        external_call(global.coop_f_end, 1);
    }
    if (st == 4 || st == 5)
    {
        global.coop_notice = external_call(global.coop_f_error);
        global.coop_notice_time = 300;
    }
    if (st != 3)
    {
        scrCoopPause(-1,0);
        coop_retry_since = 0;
        global.coop_syncing = 0;
        global.coop_latency = 0;
        global.coop_loss = 0;
        global.coop_jitter = 0;
        coop_last_ps = -1;
        if (last_state == 3 && st == 1 && coop_pending_finish && object_exists(coop_finish_obj))
        {
            // A lost guest must not delete an enemy halfway through a finish or a shield grab.
            old_actor = instance_create(coop_finish_x,coop_finish_y,coop_finish_obj);
            old_actor.angle = coop_finish_angle;
            old_actor.sprite_index = coop_finish_sprite;
            old_actor.type = coop_finish_type;
            old_actor.reload = 480;
            global.done = 0;
            with (objLevelComplete) { instance_destroy(); }
            external_call(global.coop_f_log,"restored interrupted finish");
        }
        coop_pending_finish = 0;
        global.coop_story = "";
        global.coop_scene = "";
        scrCoopClearClaim();
        global.coop_partner = "";
        global.coop_host_room = -1;
        global.coop_host_epoch = 0;
        peer_key = "";
        peer_hello = 0;
        coop_heard = 0;
        ready_room = -1;
        coop_snapshot = 0;
    }
    if (last_state == 3 && st == 1)
    {
        global.coop_resume_offer = global.coop_saved_kind;
        global.coop_notice = "PARTNER LEFT";
        global.coop_notice_time = 300;
    }
    last_state = st;
}
global.coop_state = st;
// In the disconnect regression, wait for the replacement host before exercising the real F8 handler.
if (test_auto == 11 && st == 4 && room == rmMenu && (coop_beat mod 30) == 0)
{
    if (external_call(global.coop_f_cfg, "test_rejoin") == "1")
    {
        test_auto = 4;
        external_call(global.coop_f_log, "test: pressing F8 after connection loss");
        event_perform(ev_keypress, 119);
    }
}
// The client has no local enemies or authoritative weapons. Never let it continue this floor offline.
if (st != 3 && global.coop_client_floor)
{
    global.coop_active = 0;
    if (!global.coop_restarting)
    {
        global.coop_restarting = 1;
        global.coop_netdestroy = 1;
        external_call(global.coop_f_log, "connection ended on client floor: back to menu");
        game_restart();
    }
    exit;
}
if (st == 3)
{
    scrCoopNetTick();
    external_call(global.coop_f_poll);
}
t = external_call(global.coop_f_next);
while (t >= 0)
{
    // Read the prefix once, before dispatch. coop_next discards unread fields.
    if (t >= 17)
    {
        if (external_call(global.coop_f_ri) != global.coop_epoch || global.coop_epoch == 0)
        {
            t = external_call(global.coop_f_next);
            continue;
        }
    }
    if (t == 1)
    {
        proto = external_call(global.coop_f_ri);
        ver = external_call(global.coop_f_rs);
        nm = external_call(global.coop_f_rs);
        peer_key = external_call(global.coop_f_rs);
        external_call(global.coop_f_log, "HELLO from '" + nm + "' proto " + string(proto) + " modver " + ver);
        if (proto != coop_proto)
        {
            external_call(global.coop_f_begin, 3);
            external_call(global.coop_f_ws, "co-op protocol differs");
            external_call(global.coop_f_end, 1);
            global.coop_notice = "PARTNER HAS A DIFFERENT CO-OP VERSION";
            global.coop_notice_time = 300;
        }
        else
        {
            // A mask animation can destroy just the host controller while the connection survives.
            // Answer a repeated host HELLO once. A client HELLO only receives WELCOME, never a loop.
            if (global.coop_role == 2 && peer_hello)
            {
                external_call(global.coop_f_begin, 1);
                external_call(global.coop_f_wi, coop_proto);
                external_call(global.coop_f_ws, coop_modver);
                external_call(global.coop_f_ws, my_name);
                external_call(global.coop_f_ws, global.coop_player_key);
                external_call(global.coop_f_end, 1);
                external_call(global.coop_f_log, "replied to recreated host controller");
            }
            global.coop_partner = nm;
            peer_hello = 1;
            if (global.coop_role == 1)
            {
                if (peer_key == "" || peer_key != global.coop_saved_key)
                {
                    global.coop_resume_offer = 0;
                    global.coop_saved_kind = 0;
                }
                external_call(global.coop_f_begin, 2);
                external_call(global.coop_f_wi, 1);
                external_call(global.coop_f_end, 1);
                sent_room = -2;  // a (re)connected client needs to know where the host is
            }
        }
    }
    else if (t == 2 && global.coop_role == 2)
    {
        // After the client returns to the menu only its controller is new. WELCOME completes that handshake.
        peer_hello = 1;
        external_call(global.coop_f_log, "WELCOME, slot " + string(external_call(global.coop_f_ri)));
    }
    else if (t == 3)
    {
        global.coop_notice = external_call(global.coop_f_rs);
        global.coop_notice_time = 300;
        external_call(global.coop_f_disconnect);
    }
    else if (t == 16 && global.coop_role == 2)
    {
        scrCoopPause(-1,0);
        // ROOM, fields in scrCoopSendRoom order
        global.coop_host_room = external_call(global.coop_f_ri);
        global.coop_host_level = external_call(global.coop_f_ri);
        global.coop_host_sequence = external_call(global.coop_f_rd);
        global.coop_host_hardmode = external_call(global.coop_f_ri);
        global.coop_host_title = external_call(global.coop_f_rs);
        global.coop_host_pretitle = external_call(global.coop_f_rs);
        global.coop_host_epoch = external_call(global.coop_f_ri);
        global.coop_restore = external_call(global.coop_f_ri);
        if (global.coop_restore > 0)
        {
            global.coop_restore_x = external_call(global.coop_f_rf);
            global.coop_restore_y = external_call(global.coop_f_rf);
            global.coop_restore_weapon = external_call(global.coop_f_ri);
            global.coop_restore_ammo = external_call(global.coop_f_rd);
            global.coop_restore_mask = external_call(global.coop_f_ri);
        }
        if (global.coop_host_room == rmMadnessMorgue) { global.executionx = external_call(global.coop_f_rf); }
        ready_room = -1;
        external_call(global.coop_f_log, "ROOM from host: room " + string(global.coop_host_room) + " level " + string(global.coop_host_level));
    }
    else if (t == 17 && global.coop_role == 1)
    {
        r_done = external_call(global.coop_f_ri);
        if (r_done == room && scrCoopOnFloor())
        {
            ready_room = room;
            global.coop_resume_offer = 0;
            coop_snapshot = 1;
            sent_done = -1;
            sent_morgue = -1;
            coop_phone_state = -1;
            coop_dlg_current = -1;
            external_call(global.coop_f_log, "client ready: snapshot in " + room_get_name(room) + " epoch " + string(global.coop_epoch));
        }
    }
    else if (t == 10 && global.coop_role == 2)
    {
        global.coop_host_kills = external_call(global.coop_f_ri);
        global.coop_guest_kills = external_call(global.coop_f_ri);
        global.coop_score = external_call(global.coop_f_ri);
        global.coop_scene = external_call(global.coop_f_rs);
        global.coop_story = external_call(global.coop_f_rs);
    }
    else if (t == 7)
    {
        fr = external_call(global.coop_f_rd);
        external_call(global.coop_f_begin,8);
        external_call(global.coop_f_wd,fr);
        external_call(global.coop_f_end,0);
    }
    else if (t == 8)
    {
        fr = max(0,coop_clock - external_call(global.coop_f_rd));
        if (global.coop_latency > 0) { global.coop_jitter += (abs(fr - global.coop_latency) - global.coop_jitter) * 0.25; }
        global.coop_latency = fr;
        coop_peak = max(coop_peak,fr);
    }
    else if (t == 122 && global.coop_active && global.coop_role == 1)
    {
        scrCoopSwing();
    }
    else if (t == 123 && global.coop_role == 2)
    {
        ds_map_clear(global.coop_repair);
        coop_repaired = 0;
        coop_audit_serial = external_call(global.coop_f_ri);
    }
    else if (t == 124 && global.coop_role == 2 && global.coop_active)
    {
        if (external_call(global.coop_f_ri) == coop_audit_serial) { scrCoopAudit(); }
    }
    else if (t == 125 && global.coop_active)
    {
        scrCoopPause(external_call(global.coop_f_ri),1);
    }
    else if (t == 32)
    {
        scrCoopReadPState();
    }
    else if (t == 50 && global.coop_role == 2 && global.coop_active)
    {
        scrCoopReadDialogue();
    }
    else if (t == 51 && global.coop_role == 1 && global.coop_active)
    {
        scrCoopReadReqPhone();
    }
    else if (t == 52 && global.coop_role == 2 && global.coop_active)
    {
        scrCoopReadPhone();
    }
    else if (t == 53 && global.coop_role == 2 && global.coop_active && room == rmSecretSewer && global.hardmode == 1)
    {
        coop_jones = external_call(global.coop_f_ri);
    }
    else if (t == 64)
    {
        scrCoopReadEnt();
    }
    else if (t == 65)
    {
        scrCoopReadDespawn();
    }
    else if (t == 70 && global.coop_role == 2 && global.coop_active)
    {
        scrCoopReadDoor();
    }
    else if (t == 80 || t == 81 || t == 82)
    {
        scrCoopReadFire(t);
    }
    else if (t == 71 || t == 72 || t == 73)
    {
        scrCoopReadClaim(t);
    }
    else if (t == 66 || t == 67)
    {
        scrCoopReadPickup(t);
    }
    else if (t == 68)
    {
        scrCoopReadCorpse();
    }
    else if (t == 83)
    {
        scrCoopReadThrow();
    }
    else if (t == 112)
    {
        scrCoopReadReqExit();
    }
    else if (t == 113)
    {
        global.coop_notice = "CLEAR THE FLOOR FIRST";
        global.coop_notice_time = 120;
    }
    else if (t == 114 || t == 115)
    {
        // REQ_RESTART (client -> host) / RESTART (host -> client): restart only if this PC's player is dead too.
        r_done = external_call(global.coop_f_ri);
        if (r_done == room && global.coop_active && (global.coop_role == 1) == (t == 114) && !instance_exists(objPlayer) && instance_exists(objPlayerDead))
        {
            scrCoopRestartBoth(0);
        }
    }
    else if (t == 117 && global.coop_role == 1)
    {
        if (external_call(global.coop_f_ri) == room && ready_room == room && scrCoopNeedsHost() && scrCoopPartnerAlive())
        {
            scrCoopRestartBoth(1);
        }
    }
    else if (t == 118 && global.coop_role == 2)
    {
        if (external_call(global.coop_f_ri) == room && global.coop_active && !global.coop_wait_restart) { scrCoopRestartBoth(1); }
    }
    else if (t == 116)
    {
        r_done = external_call(global.coop_f_ri);
        if (global.coop_role == 2 && global.coop_active && r_done == room)
        {
            fr = external_call(global.coop_f_ri);
            if (external_call(global.coop_f_ri) == 1 && room == rmHouse1Downstairs)
            {
                with (objBoss1Spawn)
                {
                    if (!instance_exists(objBossChair)) { instance_create(x - 8, y, objBossChair); }
                    instance_destroy();
                }
                with (objGate) { image_index = 1; solid = 0; }
                with (objDoorV) { if (x < 80) { solid = 1; image_angle = 0; } }
                with (objSurveillanceCamera) { observer = 0; }
                with (objGirlfriend) { restart = 1; }
            }
            // The client has no local undead AI. Replay its one-shot room changes on completion.
            if (room == rmMorgue && external_call(global.coop_f_ri) == 1 && global.Paranormal == 0 && instance_exists(objPlayerHospital))
            {
                old_actor = global.my_id;
                with (instance_create(368,2528,objBoss1Undead)) { event_perform(ev_alarm,0); }
                global.my_id = old_actor;
                external_call(global.coop_f_log,"client: morgue scene completed");
            }
            if (room == rmPhoneHomUpstairsBiker)
            {
                global.gotbeaten = external_call(global.coop_f_ri);
                if (fr == 1)
                {
                    with (objElevator) { valid = 1; }
                    with (objDoorH) { solid = 0; }
                    with (objDoorH2) { solid = 0; }
                    if (global.gotbeaten)
                    {
                        with (objPlayerBiker)
                        {
                            sprite_index = sprBikerWalkWounded;
                            if (global.hardmode == 1) { myspeed = 1.5; }
                        }
                    }
                    external_call(global.coop_f_log,"client: Jacket outcome wounded=" + string(global.gotbeaten));
                }
            }
            if (fr == 0)
            {
                global.done = 0;
                with (objLevelComplete) { instance_destroy(); }
            }
            else if (global.done == 0)
            {
                global.done = 1;
                if (!instance_exists(objLevelComplete) && !instance_exists(objEffectorHouse) && !instance_exists(objEffectorHospital))
                {
                    instance_create(x, y, objLevelComplete);
                }
            }
        }
    }
    else if (t == 96)
    {
        scrCoopReadMeleeDeath();
    }
    if (coop_thaw) { exit; }
    t = external_call(global.coop_f_next);
}
if (global.coop_active && ready_room == room && (!global.coop_syncing || global.coop_frozen) && keyboard_check_pressed(vk_f9))
{
    if (global.coop_frozen || (instance_exists(objEffector) && !objEffector.next && !objEffector.fade && !instance_exists(objMaskMenu)))
    {
        scrCoopPause(!coop_vote,0);
    }
}
if (coop_thaw) { exit; }
if (global.coop_frozen) { exit; }
if (global.coop_role == 2 && global.coop_active && !global.coop_syncing && ready_room == room && instance_exists(objPlayer) && instance_exists(objCoopPuppet) && objCoopPuppet.p_kind == 2 && objCoopPuppet.p_retry && keyboard_check(ord("R")))
{
    if (coop_retry_since == 0) { coop_retry_since = coop_clock; }
    if (coop_clock - coop_retry_since >= 1500)
    {
        scrCoopBeginFloor(117);
        external_call(global.coop_f_wi, room);
        external_call(global.coop_f_end,1);
        coop_retry_since = coop_clock;
    }
}
else { coop_retry_since = 0; }
// Co-op floor state. coop_active gates every co-op patch in the game's own code.
global.coop_active = 0;
if (st == 3)
{
    if (scrCoopOnFloor())
    {
        global.coop_active = 1;
    }
    if (global.coop_role == 1 && test_level > 0 && room == rmMenu && global.coop_partner != "")
    {
        scrCoopEnterLevel(test_level, 0, test_auto == 18, "CO-OP TEST", "M1");
        test_level = 0;
    }
    if (global.coop_role == 1)
    {
        fr = -1;
        if (global.coop_active)
        {
            fr = room;
        }
        // The intermediate rooms of the level reset walk are not a trip back to the menu.
        if (peer_hello && fr != sent_room && (global.PauseRestart == 0 || !instance_exists(objEffector)))
        {
            scrCoopSendRoom(fr);
            sent_room = fr;
            sent_done = 0;
        }
        // A cleared office can return to combat without changing rooms (the van).
        if (global.coop_active && ready_room == room && (global.done != sent_done || (room == rmMorgue && global.Paranormal != sent_morgue)))
        {
            sent_done = global.done;
            scrCoopBeginFloor(116);
            external_call(global.coop_f_wi, room);
            external_call(global.coop_f_wi, sent_done);
            external_call(global.coop_f_wi, room == rmHouse1Downstairs && instance_exists(objEffectorHouse));
            if (room == rmPhoneHomUpstairsBiker) { external_call(global.coop_f_wi,global.gotbeaten); }
            if (room == rmMorgue)
            {
                sent_morgue = global.Paranormal;
                external_call(global.coop_f_wi, sent_morgue);
            }
            external_call(global.coop_f_end, 1);
        }
        if (global.coop_active && ready_room == room)
        {
            if (instance_exists(objPhone) || instance_exists(objBossPhone))
            {
                scrCoopSendPhone();
            }
            if (instance_exists(objPhoneConversation))
            {
                with (objPhoneConversation)
                {
                    // A second call can replace the first without a blank frame, even on line zero.
                    if (id != other.coop_dlg_id || current != other.coop_dlg_current || sprite != other.coop_dlg_sprite || line1[current] != other.coop_dlg_first || line2[current] != other.coop_dlg_second)
                    {
                        other.coop_dlg_id = id;
                        other.coop_dlg_sprite = sprite;
                        other.coop_dlg_first = line1[current];
                        other.coop_dlg_second = line2[current];
                        other.coop_dlg_current = current;
                        scrCoopBeginFloor(50);
                        external_call(global.coop_f_wi, room);
                        external_call(global.coop_f_wi, 1);
                        external_call(global.coop_f_wi, current);
                        external_call(global.coop_f_wi, messages);
                        external_call(global.coop_f_wi, sprite);
                        external_call(global.coop_f_ws, line1[current]);
                        external_call(global.coop_f_ws, line2[current]);
                        external_call(global.coop_f_end, 1);
                    }
                }
            }
            else if (coop_dlg_current != -1)
            {
                coop_dlg_current = -1;
                scrCoopBeginFloor(50);
                external_call(global.coop_f_wi, room);
                external_call(global.coop_f_wi, 0);
                external_call(global.coop_f_end, 1);
            }
        }
    }
    else if (global.coop_role == 2)
    {
        scrCoopClientFollow();
        if (global.coop_active && room == global.coop_host_room && ready_room != room && global.coop_host_epoch > 0 && !global.coop_wait_restart)
        {
            global.coop_epoch = global.coop_host_epoch;
            // PSTATE may arrive a round trip before the entities. Only a complete
            // baseline makes the new floor ready for interactions.
            global.coop_syncing = 1;
            coop_audit_serial = -1;
            scrCoopBeginFloor(17);
            external_call(global.coop_f_wi, room);
            external_call(global.coop_f_end, 1);
            ready_room = room;
            external_call(global.coop_f_log, "ready for snapshot in " + room_get_name(room) + " epoch " + string(global.coop_epoch));
        }
        if (global.coop_restore > 0 && global.coop_active && (instance_exists(objMaskMenu) || (ready_room == room && global.coop_epoch > 0)))
        {
            scrCoopRestorePlayer();
        }
        // The client's floors have no enemies of their own, so the game thinks they are cleared and its exits
        // (stairs, elevators, teleporters, trains) fire by themselves. They all go through objEffector.next;
        // cancel those here, the host's ROOM decides floor changes.
        if (global.coop_active)
        {
            with (objEffector)
            {
                if (next == 1 && fade == 1)
                {
                    next = 0;
                    fade = 0;
                    with (objPlayer)
                    {
                        persistent = false;
                    }
                    if (other.coop_cancel_log <= 0)
                    {
                        external_call(global.coop_f_log, "client: cancelled a local floor exit to room " + string(nextroom));
                        other.coop_cancel_log = 120;
                    }
                }
            }
        }
    }
}
// The partner fired on the host: enemies near the puppet hear it (scrHearPlayer is retargeted, run as the puppet).
if (coop_heard)
{
    coop_heard = 0;
    if (global.coop_active && global.coop_role == 1)
    {
        with (objCoopPuppet)
        {
            scrHearPlayer();
        }
    }
}
if (global.coop_active && room == rmSecretSewer && global.hardmode == 1 && ready_room == room)
{
    scrCoopJones();
}
if (global.coop_active && test_auto && test_auto != 19)
{
    scrCoopTestAuto();
}
if (!global.coop_active)
{
    with (objCoopPuppet)
    {
        instance_destroy();
    }
}
if (global.coop_notice_time > 0)
{
    global.coop_notice_time -= 1;
}
// Diagnostics heartbeat every 3 s while connected.
coop_beat += 1;
if (st == 3 && coop_beat >= 180)
{
    coop_beat = 0;
    external_call(global.coop_f_log, "beat " + room_get_name(room) + " active=" + string(global.coop_active) + " PauseRestart=" + string(global.PauseRestart) + " players=" + string(instance_number(objPlayer)) + " dead=" + string(instance_number(objPlayerDead)) + " puppets=" + string(instance_number(objCoopPuppet)) + " ghosts=" + string(instance_number(objCoopEnt)) + " weapons=" + string(instance_number(objWeapon)) + " knocked=" + string(instance_number(objKnockedOut)) + " enemies=" + string(instance_number(objEnemy)) + " ps_out=" + string(global.coop_ps_out) + " ps_in=" + string(global.coop_ps_in) + " rtt=" + string(external_call(global.coop_f_rtt)));
}
if (coop_cancel_log > 0)
{
    coop_cancel_log -= 1;
}
if (global.coop_exit_cd > 0)
{
    global.coop_exit_cd -= 1;
}
if (global.coop_restart_cd > 0)
{
    global.coop_restart_cd -= 1;
}

// Compiled into quiet test copies only. Each command is id * 10000000 + action * 10000 + argument.
var raw, token, op, dest, tick, host, partner, body, seq, hard, gate, pick, seen, textlog, check, k;
host = global.coop_role == 1;
raw = external_call(global.coop_f_cfg, "qa_command");
if (raw == "") { raw = "0"; }
token = real(raw);
op = floor((token mod 10000000) / 10000);
dest = token mod 10000;
if (token != qa_command)
{
    qa_command = token;
    qa_start = external_call(global.coop_f_wall);
    if (op == 11 || op == 12)
    {
        var sync_ms;
        sync_ms = external_call(global.coop_f_cfg,"qa_start");
        if (sync_ms != "") { qa_start = real(sync_ms); }
    }
    qa_tick = 0;
    qa_event = 0;
    qa_tries = 0;
    external_call(global.coop_f_log, "QA command " + raw + " at " + string(room));
}
qa_tick += 1;
tick = qa_tick;
if (op == 16 && tick == 1) { scrCoopPause(dest,0); }
if (global.coop_frozen) { exit; }
if (coop_peer_vote && !coop_vote && (tick mod 5) == 0) { external_call(global.coop_f_log,"QA vote pending"); }
if (op == 1 && host && tick == 1 && (room == rmMenu || global.level != (dest mod 1000)))
{
    seq = floor(dest / 1000);
    hard = seq;
    dest = dest mod 1000;
    seq = 12;
    if (dest == 89) { seq = 44; }
    if (dest == 92) { seq = 46; }
    if (dest == 94) { seq = 48; }
    if (dest == 96) { seq = 50; }
    if (dest == 98) { seq = 52; }
    if (dest == 101) { seq = 54; }
    if (dest == 104) { seq = 56; }
    if (dest == 106) { seq = 71; }
    if (dest == 112) { seq = 73; }
    if (dest == 119) { seq = 75; }
    if (dest == 115) { seq = 77; }
    if (dest == 121) { seq = 79; }
    if (dest == 124) { seq = 82; }
    if (dest == 128) { seq = 84; }
    if (dest == 132) { seq = 86; }
    if (dest == 138) { seq = 37; }
    if (dest == 139) { seq = 38; }
    if (dest == 141) { seq = 40; }
    if (dest == 143) { seq = 42; }
    with (objPlayer) { persistent = false; }
    if (room != rmMenu) { scrFreeSurfaces(); }
    scrCoopEnterLevel(dest, seq, hard, "CAMPAIGN", "TEST");
    exit;
}
if (global.PauseRestart != 0 || !global.coop_active || ready_room != room || global.coop_epoch < 1)
{
    if ((tick mod 65) == 0 && instance_exists(objEffector)) { external_call(global.coop_f_log, "QA blocked " + string(room) + " controller=" + object_get_name(objEffector.object_index) + " reset=" + string(global.PauseRestart) + " ready=" + string(ready_room)); }
    exit;
}
if (instance_exists(objMaskMenu) && (coop_frame mod 9) == 1)
{
    with (objMaskMenu)
    {
        if (global.hardmode == 1)
        {
            select = 0;
            while (select < 26 && global.hardmodemasks[select] == 0) { select += 1; }
        }
        event_perform(ev_keypress, vk_enter);
    }
}
if (qa_room != global.coop_epoch || qa_prev != room)
{
    qa_room = global.coop_epoch;
    qa_prev = room;
    qa_wait = 0;
    qa_seen = -1;
}
qa_wait += 1;
body = instance_find(objPlayer, 0);
partner = instance_find(objCoopPuppet, 0);
if (instance_exists(body)) { qa_body = object_get_name(body.object_index); } else { qa_body = "none"; }
qa_kind = -1;
if (instance_exists(partner)) { qa_kind = partner.p_kind; }
if (qa_wait == 14 || (qa_wait mod 75) == 0)
{
    external_call(global.coop_f_log, "QA watch " + string(room) + " tick=" + string(qa_wait) + " body=" + qa_body + " peer=" + string(qa_kind) + " mask=" + string(instance_number(objMaskMenu)) + " enemies=" + string(instance_number(objEnemy)) + " ghosts=" + string(instance_number(objCoopEnt)) + " boss=" + string(instance_number(objBoss)) + " dialog=" + string(instance_number(objPhoneConversation)));
}
if (qa_wait >= 23 && !global.coop_syncing && !instance_exists(objMaskMenu) && qa_seen != room && instance_exists(body) && instance_exists(partner) && (qa_kind == 1 || room == rmHospitalCutscene) && body.sprite_index != sprPMaskSlip)
{
    qa_seen = room;
    qa_ids = "";
    if (host)
    {
        with (objEnemy) { other.qa_ids += "," + string(id); }
        with (objBoss) { other.qa_ids += "," + string(id); }
        with (objPanther) { other.qa_ids += "," + string(id); }
        with (objPlayerBoss) { other.qa_ids += "," + string(id); }
        with (objPrisoner) { other.qa_ids += "," + string(id); }
        with (objJanitor) { other.qa_ids += "," + string(id); }
        with (objBoss1Undead) { other.qa_ids += "," + string(id); }
        with (objDoctorPatrol) { other.qa_ids += "," + string(id); }
        with (objClubOwner) { other.qa_ids += "," + string(id); }
        with (objSushiGuy) { other.qa_ids += "," + string(id); }
    }
    else
    {
        with (objCoopEnt) { other.qa_ids += "," + string(nid); }
    }
    external_call(global.coop_f_log, "QA floor " + string(room) + " epoch=" + string(global.coop_epoch) + " body=" + qa_body + " count=" + string(instance_number(objPlayer)) + " partner=" + string(qa_kind) + " enemies=" + string(instance_number(objEnemy)) + " bosses=" + string(instance_number(objBoss)) + " at=" + string(round(body.x)) + "," + string(round(body.y)) + " ids=" + qa_ids);
    with (objTransitioner) { external_call(global.coop_f_log, "QA link stairs " + string(nextroom)); }
    with (objTeleporter) { external_call(global.coop_f_log, "QA link portal " + string(nextroom)); }
    if (room != rmMansionBalcony) { with (objElevator) { external_call(global.coop_f_log, "QA link lift " + string(nextroom)); } }
}
if (op == 2 && host && tick == 1 && room != dest)
{
    with (objEnemy) { instance_destroy(); }
    with (objKnockedOut) { instance_destroy(); }
    with (objEBullet) { instance_destroy(); }
    if ((room == 97 && dest == 96) || (room == 123 && dest == 121)) { global.done = 1; }
    gate = noone;
    for (k = 0; k < instance_number(objTransitioner); k += 1)
    {
        pick = instance_find(objTransitioner,k);
        if (instance_exists(pick) && pick.nextroom == dest) { gate = pick; }
    }
    for (k = 0; k < instance_number(objTeleporter); k += 1)
    {
        pick = instance_find(objTeleporter,k);
        if (instance_exists(pick) && pick.nextroom == dest) { gate = pick; }
    }
    for (k = 0; k < instance_number(objElevator) && room != rmMansionBalcony; k += 1)
    {
        pick = instance_find(objElevator,k);
        if (instance_exists(pick) && pick.nextroom == dest) { gate = pick; }
    }
    with (objPlayer) { persistent = false; }
    if (room == rmPoliceHQFloor1 && dest == rmPoliceHQShootingRange)
    {
        global.maskindex = 1;
        objElevator.nextroom = dest;
        gate = objElevator.id;
    }
    if (room == rmMorgue && dest == rmMadnessMorgue && instance_exists(objTeleportMorgue))
    {
        external_call(global.coop_f_log,"QA gate morgue");
        with (objTeleportMorgue) { event_perform(ev_collision,objPlayer); }
        exit;
    }
    if (instance_exists(gate) && !instance_exists(objEffectorHospital))
    {
        external_call(global.coop_f_log, "QA gate " + string(room) + " -> " + string(dest));
        scrCoopExitVia(gate);
    }
    else
    {
        external_call(global.coop_f_log, "QA route " + string(room) + " -> " + string(dest));
        objEffector.nextroom = dest;
        objEffector.next = 1;
        objEffector.fade = 1;
    }
}
if (op == 3 && host && tick == 1 && room != dest)
{
    external_call(global.coop_f_log, "QA direct " + string(room) + " -> " + string(dest));
    room_goto(dest);
}
if (instance_number(objPlayer) > 1 && qa_wait == 14)
{
    with (objPlayer) { external_call(global.coop_f_log,"QA multiple " + object_get_name(object_index) + " at " + string(x) + "," + string(y) + " persistent=" + string(persistent)); }
}
if (op >= 4) { scrCoopProbe(op,dest,tick); }

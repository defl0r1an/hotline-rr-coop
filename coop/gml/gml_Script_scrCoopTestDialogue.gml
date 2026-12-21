// Scenario 12 uses a real conversation object, started part-way through a call on an ordinary floor.
// The harness changes the host stage only after checking the matching client frame.
var call_obj, stage_name;
// This synthetic clear is independent of the van encounter, which has its own test.
with (objBoss3Spawn) { instance_destroy(); }
if (global.coop_role == 1)
{
    if (coop_test_phase == 0 && coop_test_t >= 180 && ready_room == room)
    {
        with (objEnemy) { instance_destroy(); }
        with (objKnockedOut) { instance_destroy(); }
        global.done = 1;
        call_obj = instance_create(0, 0, objPhoneConversation);
        call_obj.sprite = 1297;
        call_obj.current = 1;
        call_obj.messages = 2;
        call_obj.line1[1] = "CHECKPOINT";
        call_obj.line2[1] = "LINE TWO";
        call_obj.line1[2] = "NEXT";
        call_obj.line2[2] = "...";
        coop_test_phase = 1;
        external_call(global.coop_f_log, "test: cleared floor and opened conversation");
    }
    if (coop_test_phase > 0 && (coop_test_t mod 10) == 0)
    {
        stage_name = external_call(global.coop_f_cfg, "test_stage");
        if (stage_name == "advance" && coop_test_phase == 1)
        {
            with (objPhoneConversation) { event_perform(ev_mouse, 53); }
            coop_test_phase = 2;
        }
        if (stage_name == "replace" && coop_test_phase == 2)
        {
            with (objPhoneConversation)
            {
                sprite = 232;
                line1[current] = "REPLACED";
                line2[current] = "SAME INDEX";
            }
            coop_test_phase = 3;
        }
        if (stage_name == "close" && coop_test_phase == 3)
        {
            with (objPhoneConversation)
            {
                skip = 30;
                event_perform(ev_mouse, 51);
            }
            coop_test_phase = 4;
        }
    }
    exit;
}
if (global.done == 1 && instance_exists(objLevelComplete) && coop_test_phase == 0)
{
    external_call(global.coop_f_log, "test: received floor completion");
    coop_test_phase = 1;
}
if (instance_exists(objPhoneConversation) && blackx > 38 && phonex > 120)
{
    call_obj = instance_find(objPhoneConversation, 0);
    if (call_obj != noone && instance_exists(call_obj) && call_obj.reload == 0)
    {
        if (coop_test_phase == 1 && call_obj.current == 1 && call_obj.messages == 2 && sprite == 1297 && call_obj.line1[1] == "CHECKPOINT" && call_obj.line2[1] == "LINE TWO")
        {
            with (objPhoneConversation) { event_perform(ev_mouse, 53); }
            if (call_obj.current == 1)
            {
                external_call(global.coop_f_log, "test: both lines and portrait drawn, client input blocked");
                coop_test_phase = 2;
            }
        }
        if (coop_test_phase == 2 && call_obj.current == 2 && call_obj.line1[call_obj.current] == "NEXT")
        {
            external_call(global.coop_f_log, "test: host advanced dialogue");
            coop_test_phase = 3;
        }
        if (coop_test_phase == 3 && sprite == 232 && call_obj.line1[call_obj.current] == "REPLACED" && call_obj.line2[call_obj.current] == "SAME INDEX")
        {
            external_call(global.coop_f_log, "test: portrait and text refreshed on same line");
            coop_test_phase = 4;
        }
    }
}
if (coop_test_phase == 4 && !instance_exists(objPhoneConversation) && blackx == -15 && global.done == 1 && !instance_exists(objCoopEnt))
{
    external_call(global.coop_f_log, "test: conversation closed on cleared floor");
    coop_test_phase = 5;
}

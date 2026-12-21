// Reach the original fourth-floor phone, wait out its real countdown and use the client's mouse event.
if (room == rmBuildingFloor1 && global.coop_role == 1 && coop_test_t == 230)
{
    objEffector.nextroom = rmBuildingFloor4;
    objEffector.next = 1;
    objEffector.fade = 1;
}
if (room != rmBuildingFloor4 || !instance_exists(objPhone)) { exit; }
if (global.coop_role == 1 && coop_test_t == 10)
{
    with (objEnemy) { instance_destroy(); }
    with (objKnockedOut) { instance_destroy(); }
    with (objEBullet) { instance_destroy(); }
}
if (instance_exists(objPlayer) && coop_test_phase == 0)
{
    objPlayer.x = objPhone.x;
    objPlayer.y = objPhone.y;
    objPlayer.dir = 0;
}
if (global.coop_role == 2 && coop_test_t == 90 && objPhone.called == 0 && instance_exists(objPlayerMouse))
{
    external_call(global.coop_f_log, "test: no early client call");
}
if (global.coop_role == 2 && objPhone.called == 1 && objPhone.answered == 0 && (coop_test_t mod 20) == 0)
{
    external_call(global.coop_f_log, "test: client answers real phone");
    with (objPhone) { event_perform(ev_mouse, 54); }
}
if (instance_exists(objPhoneConversation) && coop_test_phase == 0 && objPhone.answered == 1)
{
    if (objPhoneConversation.messages == 5 && objPhoneConversation.line1[0] != "" && objPhoneConversation.line2[0] != "")
    {
        external_call(global.coop_f_log, "test: real call synced " + objPhoneConversation.line1[0] + " / " + objPhoneConversation.line2[0]);
        coop_test_phase = 1;
    }
}
if (coop_test_phase == 1 && global.coop_role == 1 && coop_test_t > 390 && instance_exists(objPhoneConversation))
{
    with (objPhoneConversation) { skip = 30; event_perform(ev_mouse, 51); }
}
if (coop_test_phase == 1 && !instance_exists(objPhoneConversation) && instance_exists(objPlayerMouse) && global.done == 1)
{
    coop_test_phase = 2;
    external_call(global.coop_f_log, "test: back in control after real call");
}

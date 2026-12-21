// Private two-runner fixture. Observe real host entities and their network IDs on the other side.
var op, arg, tick, host, pl, shot, g, n, seen, phase;
op = argument0;
arg = argument1;
tick = argument2;
host = global.coop_role == 1;
pl = instance_find(objPlayer,0);
if (!host)
{
    if (room == rmHideout && instance_exists(pl) && instance_exists(objLadder))
    {
        if (tick < 12) { pl.x = 316; pl.y = 172; }
        if (global.done && tick > 12) { pl.x = objLadder.x - 8; pl.y = objLadder.y; }
    }
    // Both players must be near the phone for the original co-op interaction to succeed.
    if (room == rmMansionMainHall && instance_exists(objBossPhone) && objBossPhone.on && !objBossPhone.talked && instance_exists(pl))
    {
        pl.x = objBossPhone.x + 36;
        pl.y = objBossPhone.y + 32;
    }
    if (tick == 1 || (tick mod 4) == 0)
    {
        with (objCoopEnt)
        {
            external_call(global.coop_f_log,"QA copy " + string(nid) + " spr=" + string(sprite_index));
        }
        if (instance_exists(objBoss) || instance_exists(objPlayerBoss) || instance_exists(objJanitor) || instance_exists(objBoss1Undead) || instance_exists(objChief) || instance_exists(objPanther)) { external_call(global.coop_f_log,"QA duplicate AI"); }
    }
    if (op > 20 && tick < 240 && (tick mod 6) == 1)
    {
        n = (op - 20) * 10000 + arg;
        if (!ds_map_exists(global.coop_ents,n))
        {
            external_call(global.coop_f_log,"QA removed " + string(n) + " after volley");
        }
        else
        {
            g = ds_map_find_value(global.coop_ents,n);
            if (instance_exists(g))
            {
                if (room == 103)
                {
                    shot = instance_create(g.t_x,g.t_y,objThrowingWeapon);
                    shot.image_index = 0;
                    shot.speed = 2;
                    external_call(global.coop_f_log,"QA guest bottle");
                    exit;
                }
                if (room == 142 && qa_event == 0)
                {
                    shot = instance_create(g.t_x,g.t_y,objThrowingKnife);
                    shot.speed = 0;
                    external_call(global.coop_f_log,"QA guest knife");
                    qa_event = 1;
                    exit;
                }
                if (room == 142) { exit; }
                repeat (8)
                {
                    shot = instance_create(g.t_x,g.t_y,objBullet);
                    shot.speed = 0;
                    with (shot) { scrCoopFireSend(80); instance_destroy(); }
                }
                external_call(global.coop_f_log,"QA guest volley " + string(n));
            }
        }
    }
    if (room == 103 && coop_jones == 2 && !global.player_lock && instance_exists(objPlayerMouse) && qa_event == 0)
    {
        external_call(global.coop_f_log,"QA Jones unlocked");
        qa_event = 1;
    }
    exit;
}
if (tick == 1 || (tick mod 4) == 0)
{
    with (objBoss) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objPanther) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objBodyguardCrawl) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objChief) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objPrisoner) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objJanitor) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objBoss1Undead) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objBoss1Die) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objBoss3) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objBoss3Kneel) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objBoss3Dead) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objPlayerBoss) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objBikerKnocked) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objJanitorDennisDie) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objJanitorJonatanDie) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objClubOwner) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
    with (objSushiGuy) { external_call(global.coop_f_log,"QA boss " + object_get_name(object_index) + " nid=" + string(id) + " spr=" + string(sprite_index)); }
}
if (instance_exists(objPhoneConversation) && (tick mod 18) == 0)
{
    with (objPhoneConversation) { skip = 30; event_perform(ev_mouse,51); }
}
if (room == 91 && tick == 1 && instance_exists(pl))
{
    pl.x = objDumpster.x;
    pl.y = objDumpster.y + 14;
    with (objDumpster) { event_perform(ev_mouse,50); }
}
if (room == 96)
{
    if (instance_exists(objBoss1) && objBoss1.state == 2 && qa_event == 0)
    {
        external_call(global.coop_f_log,"QA engaged");
        qa_event = 1;
    }
    if (instance_exists(objBoss1Down) && instance_exists(objPlayerMouse) && qa_event == 1)
    {
        if (objBoss1Down.energie <= 0 && objBoss1Down.wait < 42)
        {
            objPlayerMouse.x = objBoss1Down.x;
            objPlayerMouse.y = objBoss1Down.y;
        }
    }
    if (instance_exists(objBoss1Die) && qa_event == 1)
    {
        external_call(global.coop_f_log,"QA producer finish");
        qa_event = 2;
    }
    if (qa_event == 2 && instance_exists(objPlayerMouse) && !instance_exists(objBoss1Die))
    {
        external_call(global.coop_f_log,"QA producer cleared");
        qa_event = 3;
    }
}
if (room == 103 && coop_jones == 2 && !global.player_lock && instance_exists(objPlayerMouse) && qa_event == 0)
{
    external_call(global.coop_f_log,"QA Jones unlocked");
    qa_event = 1;
}
if (room == 103 && instance_exists(objJonesKnocked) && objJonesKnocked.state == 2 && instance_exists(objPlayerMouse))
{
    objPlayerMouse.x = objJonesKnocked.x;
    objPlayerMouse.y = objJonesKnocked.y;
    objPlayerMouse.sprite_index = sprPWalkChainsaw;
}
if (room == 103 && instance_exists(objJonesKillChainsaw) && qa_event == 1)
{
    external_call(global.coop_f_log,"QA Jones finish");
    qa_event = 2;
}
if (room == 103 && qa_event == 2 && instance_exists(objPlayerMouse) && global.done == 1)
{
    external_call(global.coop_f_log,"QA Jones cleared");
    qa_event = 3;
}
if (room == 111)
{
    if (tick == 1 && instance_exists(pl)) { pl.x = 332; pl.y = 344; }
    if (instance_exists(objBoss2) && objBoss2.state == 3 && qa_event == 0)
    {
        external_call(global.coop_f_log,"QA engaged");
        if (global.coop_life > 0) { external_call(global.coop_f_log,"QA Biker resumed"); }
        qa_event = 1;
    }
}
if (room == 121)
{
    if (instance_exists(objBoss3Kneel) && instance_exists(objPlayerMouseHouse) && objPlayerMouseHouse.active == 1)
    {
        objPlayerMouseHouse.x = objBoss3Kneel.x;
        objPlayerMouseHouse.y = objBoss3Kneel.y;
        qa_event = 1;
    }
    if (instance_exists(objBoss3Dead) && global.done == 1 && instance_exists(objPlayerMouse) && qa_event == 1)
    {
        external_call(global.coop_f_log,"QA van cleared");
        qa_event = 2;
    }
    if (instance_exists(pl) && tick < 180) { pl.x = 128; pl.y = 224; }
    if (instance_exists(objVan))
    {
        with (objEnemy) { instance_destroy(); }
        with (objEBullet) { instance_destroy(); }
        with (objMolotov) { instance_destroy(); }
        with (objVan)
        {
            if ((other.qa_tick mod 40) == 0) { external_call(global.coop_f_log,"QA van " + string(state) + " frame=" + string(image_index) + "/" + string(image_number) + " y=" + string(objPlayer.y) + " wave=" + string(MaxEnemies)); }
            if (sprite_index == sprVanDoorsOpen && image_index < 56) { image_index += 2; }
        }
    }
}
if (room == 161)
{
    if (tick == 1 && instance_exists(pl)) { pl.x = 360; pl.y = 2500; }
    with (objBoss1Undead)
    {
        if (alarm[1] > 30) { alarm[1] = 30; }
        if (stage == "Walk" && point_distance(x,y,368,2528) > 24) { x = 368; y = 2506; }
        if (stage == "Walk" && other.qa_event == 0)
        {
            external_call(global.coop_f_log,"QA undead walking");
            other.qa_event = 1;
        }
    }
    if (qa_event == 1 && global.Paranormal == 1 && instance_exists(objPlayerHospital) && objPlayerHospital.active && !instance_exists(objBoss1Undead))
    {
        external_call(global.coop_f_log,"QA undead finished");
        qa_event = 2;
    }
}
if (room == 130)
{
    if (tick == 1) { with (objEnemy) { if (object_index != objChief) { instance_destroy(); } } }
    with (objEBullet) { instance_destroy(); }
    if (instance_exists(objChief))
    {
        if (objChief.state == 2 && qa_event == 0)
        {
            external_call(global.coop_f_log,"QA engaged");
            qa_event = 1;
        }
        if (objChief.sprite_index == sprChiefDie && qa_event == 1)
        {
            external_call(global.coop_f_log,"QA chief down");
            qa_event = 2;
        }
    }
}
if (room == 134)
{
    if (tick == 1 && instance_exists(pl))
    {
        with (objEnemy) { instance_destroy(); }
        pl.x = 496;
        pl.y = 80;
    }
    if (instance_exists(objClubOwner) && objClubOwner.state == 5 && qa_event == 0)
    {
        external_call(global.coop_f_log,"QA club ready");
        qa_event = 1;
    }
}
if (room == 138)
{
    if (tick == 1)
    {
        with (objEnemy) { instance_destroy(); }
        with (objPlayerBiker) { x = objSushiGuy.x - 26; y = objSushiGuy.y; talkto = 1; }
    }
    if (instance_exists(objPlayerBikerHouse) && instance_exists(objSushiGuy) && tick > 22)
    {
        objPlayerBikerHouse.x = objSushiGuy.x;
        objPlayerBikerHouse.y = objSushiGuy.y;
    }
    if (instance_exists(objBikerSushi) && qa_event == 0)
    {
        external_call(global.coop_f_log,"QA sushi scene");
        qa_event = 1;
    }
    if (qa_event == 1 && instance_exists(objPlayerBiker) && !instance_exists(objBikerSushi) && global.done)
    {
        external_call(global.coop_f_log,"QA sushi finished");
        qa_event = 2;
    }
}
if (room == 136)
{
    if (tick == 1 && instance_exists(pl)) { pl.x = 224; pl.y = 244; }
    with (objEBullet) { instance_destroy(); }
    if (instance_exists(objBoss4))
    {
        if (objBoss4.state == 2 && !instance_exists(objPhoneConversation) && tick > 35 && qa_event == 0)
        {
            external_call(global.coop_f_log,"QA panthers");
            qa_event = 1;
        }
        if (qa_event == 1 && instance_exists(objPlayerMouse))
        {
            with (objPanther)
            {
                if (state == 1 || state == 2)
                {
                    objPlayerMouse.x = x;
                    objPlayerMouse.y = y + 15;
                    objPlayerMouse.dir = 90;
                    objPlayerMouse.sprite_index = sprPAttackTrophy;
                    objPlayerMouse.image_index = 1;
                    pwait = 6;
                }
                if (state == 3)
                {
                    objPlayerMouse.x = 224;
                    objPlayerMouse.y = 310;
                    wait = 0;
                }
            }
        }
        if (objBoss4.state == 3 && qa_event == 1 && instance_exists(objBodyguard) && objBodyguard.state == 3)
        {
            external_call(global.coop_f_log,"QA guard");
            shot = instance_create(objBodyguard.x,objBodyguard.y,objWeaponThrow);
            shot.image_index = 1;
            shot.speed = 2;
            qa_event = 2;
        }
        if (qa_event == 2 && instance_exists(objPlayerMouse) && instance_exists(objBodyguard) && objBodyguard.sprite_index == sprBodyguardGetUp)
        {
            objPlayerMouse.x = objBodyguard.x;
            objPlayerMouse.y = objBodyguard.y;
        }
        with (objPKillBodyguard) { image_index += 1; }
        if (instance_exists(objBodyguardCrawl) && instance_exists(objPlayerMouse) && objBodyguardCrawl.wait <= 1)
        {
            objPlayerMouse.x = objBodyguardCrawl.x;
            objPlayerMouse.y = objBodyguardCrawl.y;
        }
        with (objPBodyguardBash) { event_perform(ev_mouse,53); }
        if (objBoss4.sprite_index == sprBoss4Shoot1 && qa_event == 2)
        {
            external_call(global.coop_f_log,"QA engaged");
            qa_event = 3;
        }
        if (objBoss4.state >= 5 && qa_event == 3)
        {
            external_call(global.coop_f_log,"QA disarmed");
            qa_event = 4;
        }
    }
    if (qa_event == 4 && instance_exists(objBossgun) && !instance_exists(objBoss4))
    {
        with (objBossPhone)
        {
            if (wait > 12) { wait = 12; }
            if (alarm[1] > 15) { alarm[1] = 15; }
        }
        if ((tick mod 60) == 0 && instance_exists(objBossPhone))
        {
            external_call(global.coop_f_log,"QA phone on=" + string(objBossPhone.on) + " talked=" + string(objBossPhone.talked) + " dialog=" + string(instance_exists(objPhoneConversation)));
        }
        if (instance_exists(objBossPhone) && objBossPhone.on && !objBossPhone.talked && instance_exists(objPlayerMouseHouse))
        {
            objPlayerMouseHouse.dir = 90;
            objPlayerMouseHouse.x = floor((objBossPhone.bbox_left + objBossPhone.bbox_right) / 2);
            objPlayerMouseHouse.y = floor((objBossPhone.bbox_top + objBossPhone.bbox_bottom) / 2) + 12;
            if ((tick mod 60) == 0) { external_call(global.coop_f_log,"QA phone active=" + string(objPlayerMouseHouse.active)); }
            with (objBossPhone) { event_perform(ev_mouse,54); }
        }
        if (instance_exists(objPlayerMouse) && objBossPhone.talked)
        {
            if ((tick mod 60) == 0) { external_call(global.coop_f_log,"QA pickup at gun"); }
            objPlayerMouse.x = floor((objBossgun.bbox_left + objBossgun.bbox_right) / 2);
            objPlayerMouse.y = floor((objBossgun.bbox_top + objBossgun.bbox_bottom) / 2);
            with (objBossgun) { event_perform(ev_mouse,54); }
            if (objPlayerMouse.sprite_index == sprPWalkBossgun)
            {
                external_call(global.coop_f_log,"QA mansion cleared");
                qa_event = 5;
            }
        }
    }
}
if (room == 137)
{
    if (tick == 1 && instance_exists(pl)) { pl.x = 240; pl.y = 156; }
    if (instance_exists(objOldman) && objOldman.sprite_index == sprOldmanDeath && qa_event == 0)
    {
        external_call(global.coop_f_log,"QA balcony ending");
        qa_event = 1;
    }
}
if (room == 142)
{
    if (tick == 1 && instance_exists(pl) && instance_exists(objCEO)) { pl.x = objCEO.x; pl.y = objCEO.y - 36; }
    if (instance_exists(objCEO) && objCEO.talked == 2 && tick > 25 && qa_event == 0)
    {
        external_call(global.coop_f_log,"QA CEO ready");
        qa_event = 1;
    }
    if (!instance_exists(objCEO) && instance_exists(objPlayerBikerHouse) && instance_exists(objCeoTable) && objCeoTable.active == 1)
    {
        objPlayerBikerHouse.x = objCeoTable.x + 12;
        objPlayerBikerHouse.y = objCeoTable.y - 26;
        with (objCeoTable) { event_perform(ev_mouse,54); if (alarm[0] > 30) { alarm[0] = 30; } }
    }
    if (instance_exists(objPlayerBoss))
    {
        if (objPlayerBoss.state == 0 && instance_exists(objPlayerBikerHack)) { objPlayerBoss.y = objPlayerBikerHack.y - 79; }
        if (objPlayerBoss.state >= 3 && qa_event == 1)
        {
            external_call(global.coop_f_log,"QA Jacket engaged");
            qa_event = 2;
        }
        // Hold the moving target for the guest knife, or let him reach the host for the loss branch.
        if (objPlayerBoss.state == 3 && instance_exists(objPlayerBiker))
        {
            if (arg == 0)
            {
                objPlayerBoss.speed = 0;
                objPlayerBiker.x = objPlayerBoss.x;
                objPlayerBiker.y = objPlayerBoss.y + 48;
            }
            else
            {
                objPlayerBiker.x = objPlayerBoss.x;
                objPlayerBiker.y = objPlayerBoss.y + 6;
            }
        }
        if (objPlayerBoss.state == 5 && objPlayerBoss.image_index >= 4 && instance_exists(objPlayerBikerHouse))
        {
            objPlayerBikerHouse.x = objPlayerBoss.x;
            objPlayerBikerHouse.y = objPlayerBoss.y;
        }
    }
    if (qa_event == 2 && global.done == 1 && global.gotbeaten == 1 && instance_exists(objPlayerBiker) && objPlayerBiker.sprite_index == sprBikerWalkWounded)
    {
        external_call(global.coop_f_log,"QA Jacket wounded");
        qa_event = 3;
    }
    if (qa_event == 2 && !instance_exists(objPlayerBoss) && global.done == 1 && global.gotbeaten == 0 && instance_exists(objPlayerBiker))
    {
        external_call(global.coop_f_log,"QA Jacket cleared");
        qa_event = 3;
    }
}
if (room == 144 && tick == 10 && instance_exists(pl)) { pl.x = 316; pl.y = 172; }
if (room == 144 && (instance_exists(objFinalDialogue) || instance_exists(objFinalDialogue2)) && qa_event == 0)
{
    external_call(global.coop_f_log,"QA janitor dialogue");
    qa_event = 1;
}
if (room == 144 && qa_event == 1)
{
    if ((tick mod 5) == 0)
    {
        with (objFinalDialogue) { reload = 0; select = 0; event_perform(ev_mouse,53); }
        with (objFinalDialogue2) { reload = 0; event_perform(ev_mouse,56); }
    }
    if (global.done && instance_exists(objPlayerBiker) && !instance_exists(objFinalDialogue) && !instance_exists(objFinalDialogue2))
    {
        external_call(global.coop_f_log,"QA janitor finished");
        qa_event = 2;
    }
}
if ((tick mod 90) == 0) { external_call(global.coop_f_log,"QA probe room=" + string(room) + " phase=" + string(qa_event) + " body=" + qa_body); }

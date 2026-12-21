// Test-only scripted input sequences.
var op, tick, host, pl, g, won;
op = argument0;
tick = argument2;
host = global.coop_role == 1;
pl = instance_find(objPlayerMouse,0);
if (op >= 20) { scrCoopBossProbe(op,argument1,tick); exit; }
if (op == 15 && argument1 >= 3 && qa_event == 0)
{
    if (!host)
    {
        g = instance_find(objPlayer,0);
        if (instance_exists(g) && (g.object_index == objPlayerBiker || g.object_index == objPlayerGriffin))
        {
            if (argument1 == 3) { g.ammo = 1; }
            if (argument1 == 4 && g.ammo == 1) { external_call(global.coop_f_log,"QA restored ammo=1"); }
            qa_event = 1;
        }
    }
    else if (global.coop_saved_kind == 1 && global.coop_saved_ammo == 1)
    {
        external_call(global.coop_f_log,"QA checkpoint ammo=1");
        qa_event = 1;
    }
}
if (op == 15 && argument1 == 1 && instance_exists(pl))
{
    global.maskindex = 2;
    if (!host) { global.maskindex = 9; }
    pl.maskon = 1;
    global.selectskin[global.maskindex] = 1;
    if (instance_exists(objCoopPuppet) && objCoopPuppet.p_mask == 11 - global.maskindex && objCoopPuppet.p_skin == 1 && qa_event == 0)
    {
        qa_event = 1;
        external_call(global.coop_f_log,"QA masks ok");
    }
}
if (op == 15 && argument1 == 2 && !host)
{
    if (tick == 1)
    {
        global.coop_netdestroy = 1;
        with (objWeapon) { instance_destroy(); }
        global.coop_netdestroy = 0;
        g = instance_create(48,496,objCoopEnt);
        g.nid = 999998;
        ds_map_add(global.coop_ents,999998,g);
        ds_list_add(coop_ent_list_prev,999998);
    }
    if (!ds_map_exists(global.coop_ents,999998) && instance_number(objWeapon) == 1 && qa_event == 0)
    {
        qa_event = 1;
        external_call(global.coop_f_log,"QA audit ok");
    }
}
if (op == 17 && tick == 1 && instance_exists(pl))
{
    pl.energie = 0;
    g = instance_create(pl.x - 6,pl.y,objEBullet);
    ds_map_add(global.coop_net_ids,g,1);
    g.direction = 0;
    g.speed = 8;
}
if (op == 18 && argument1 == 0)
{
    if (instance_exists(objPlayer) || !instance_exists(objPlayerDead)) { qa_event = -1; }
    if (qa_event == 0 && external_call(global.coop_f_wall) - qa_start >= 3600 && scrCoopPartnerAlive())
    {
        external_call(global.coop_f_log,"QA spectator stayed down");
        qa_event = 1;
    }
    if (room == rmPhoneHomUpstairs && qa_event == 1 && instance_exists(objBoss2) && instance_exists(objCoopPuppet))
    {
        if (objBoss2.state == 3 || objBoss2.state == 4)
        {
            external_call(global.coop_f_log,"QA Biker targeting guest");
            qa_event = 2;
        }
    }
    if (qa_event == 2 && !instance_exists(objBoss2) && global.done == 1 && scrCoopPartnerAlive())
    {
        external_call(global.coop_f_log,"QA guest cleared Biker");
        qa_event = 3;
    }
}
if (op == 18 && argument1 == 1 && tick == 1)
{
    with (objEffector) { event_perform(ev_keypress,ord("R")); }
}
if (op == 19 && argument1 == 1)
{
    if (tick == 1 && host)
    {
        with (objEnemy) { instance_destroy(); }
        with (objKnockedOut) { instance_destroy(); }
        g = instance_create(62,496,objEnemyMelee);
        g.energie = 0;
    }
    if (host)
    {
        with (objEnemy) { x = 62; y = 496; speed = 0; direction = 0; }
        with (objKnockedOut) { reload = 240; }
    }
    if (instance_exists(pl))
    {
        pl.x = 48;
        pl.y = 496;
        if (host) { pl.x = 18; }
        if (!host && tick >= 7 && tick < 14)
        {
            pl.dir = 0;
            pl.sprite_index = sprPAttackPunch;
            pl.image_index = 2;
            pl.image_speed = 0;
        }
        if (!host && tick == 14) { pl.sprite_index = sprPWalkUnarmed; }
    }
    if (instance_exists(objKnockedOut) && qa_event == 0 && (!host || global.maskindex == 2))
    {
        qa_event = 1;
        external_call(global.coop_f_log,"QA reliable punch");
    }
}
if (op == 19 && argument1 == 2)
{
    if (tick == 1)
    {
        if (instance_exists(pl)) { pl.sprite_index = sprPWalkUnarmed; pl.image_speed = 0; }
        with (objBullet) { instance_destroy(); }
    }
    if (host && qa_tries == 0 && external_call(global.coop_f_wall) - qa_start > 1300)
    {
        qa_tries = 1;
        qa_before_shot = global.coop_guest_kills;
        with (objKnockedOut) { instance_destroy(); }
        g = instance_create(82,496,objEnemyMelee);
        g.energie = 0;
    }
    if (host) { with (objEnemy) { x = 82; y = 496; speed = 0; } }
    if (!host && qa_tries == 0 && external_call(global.coop_f_wall) - qa_start > 1800 && global.coop_latency >= 200)
    {
        qa_tries = 1;
        external_call(global.coop_f_log,"QA fired moving bullet");
        g = instance_create(42,496,objBullet);
        g.direction = 0;
        g.speed = 8;
        with (g) { scrCoopFireSend(80); instance_destroy(); }
    }
    if (host && qa_tries == 1 && global.coop_guest_kills == qa_before_shot + 1 && !instance_exists(objEnemy) && qa_event == 0)
    {
        qa_event = 1;
        external_call(global.coop_f_log,"QA moving shot");
    }
}
if (op == 19 && argument1 == 0)
{
    if (tick == 1 && host)
    {
        g = instance_create(80,496,objEnemyMelee);
        g.energie = 0;
    }
    if (host) { with (objEnemy) { x = 80; y = 496; speed = 0; } }
    if (!host && tick == 6 && global.coop_guest_kills == 0)
    {
        g = instance_create(80,496,objBullet);
        g.speed = 0;
        with (g) { scrCoopFireSend(80); instance_destroy(); }
    }
    if (global.coop_guest_kills == 1 && global.coop_host_kills == 0 && qa_event == 0)
    {
        qa_event = 1;
        external_call(global.coop_f_log,"QA hit attributed");
    }
}
if (op == 13 && !host && room == rmJanitors && instance_exists(objManhole) && instance_exists(objPlayerBikerHouse))
{
    objPlayerBikerHouse.x = objManhole.x + 95;
    objPlayerBikerHouse.y = objManhole.y + 78;
}
if (op == 14 && !host && room == rmSecretSewer && instance_exists(objLadder) && instance_exists(objPlayer))
{
    if (tick < 12) { objPlayer.x = objLadder.x + 48; objPlayer.y = objLadder.y + 48; }
    else { objPlayer.x = objLadder.x; objPlayer.y = objLadder.y + 8; }
}
if (op == 4 || op == 6 || op == 9)
{
    if (tick == 1)
    {
        with (objBullet) { instance_destroy(); }
        if (host)
        {
            with (objEnemy) { instance_destroy(); }
            with (objEBullet) { instance_destroy(); }
            with (objWeapon) { instance_destroy(); }
            with (objKnockedOut) { instance_destroy(); }
        }
        if (instance_exists(pl))
        {
            pl.sprite_index = sprPWalkUnarmed;
            pl.ammo = 0;
            pl.reload = 0;
            pl.x = 48;
            pl.y = 496;
        }
        if (host && op != 9)
        {
            g = instance_create(48,496,objWeapon);
            g.image_index = 28;
            g.ammo = 6;
        }
        if (host && op == 9)
        {
            g = instance_create(48,496,objKnockedOut);
            g.sprite_index = sprEGetUp;
            g.reload = 300;
            g.angle = 0;
        }
    }
    if (qa_event == 0 && tick > 15 && ((op == 9 && instance_exists(objKnockedOut)) || (op != 9 && instance_exists(objWeapon))))
    {
        qa_event = 1;
        external_call(global.coop_f_log,"QA action " + string(op) + " prepared " + my_name);
    }
}
if (op == 5 || op == 7 || op == 10)
{
    if (tick == 1 && instance_exists(pl))
    {
        external_call(global.coop_f_log,"QA input " + string(op) + " " + my_name);
        pl.reload = 0;
        if (op == 10) { with (pl) { event_perform(ev_keypress,vk_space); } }
        else { with (pl) { release = 0; event_perform(ev_mouse,57); } }
    }
    if (op == 10 && !instance_exists(objPlayerMouse) && instance_exists(objPlayer)) { qa_event = 1; }
    if (qa_tries == 0 && external_call(global.coop_f_wall) - qa_start >= 1800)
    {
        qa_tries = 1;
        won = 0;
        if (op == 10) { won = qa_event; }
        else if (instance_exists(pl)) { won = pl.sprite_index == sprPWalk9mm && pl.ammo == 6; }
        external_call(global.coop_f_log,"QA action " + string(op) + " " + my_name + " won=" + string(won) + " body=" + qa_body + " weapons=" + string(instance_number(objWeapon)) + " knocked=" + string(instance_number(objKnockedOut)));
    }
    if (op == 10 && (tick mod 8) == 0)
    {
        with (objEnemyBash) { event_perform(ev_mouse,53); }
        with (objPTigerKill) { event_perform(ev_mouse,53); }
    }
}
if (op == 8)
{
    if (tick == 1)
    {
        g = instance_create(48,496,objBullet);
        g.speed = 0;
        external_call(global.coop_f_log,"QA input 8 " + my_name);
    }
    with (objBullet)
    {
        if (ds_map_exists(global.coop_net_ids,id)) { other.qa_event = 1; }
    }
    if (qa_tries == 0 && external_call(global.coop_f_wall) - qa_start >= 1400) { qa_tries = 1; external_call(global.coop_f_log,"QA action 8 " + my_name + " won=" + string(qa_event)); }
}
if (op == 11 && room == 96)
{
    with (objEnemyBash) { if ((other.qa_tick mod 6) == 0) { event_perform(ev_mouse,53); } }
    with (objPTigerKill) { if ((other.qa_tick mod 6) == 0) { event_perform(ev_mouse,53); } }
    if (qa_tries == 0 && external_call(global.coop_f_wall) - qa_start >= 3800 && instance_exists(pl))
    {
        qa_tries = 1;
        external_call(global.coop_f_log,"QA input 11 " + my_name);
        pl.x = objTransitioner.x;
        pl.y = objTransitioner.y;
    }
}
if (op == 12 && room == 97)
{
    if (tick == 1 && instance_exists(pl))
    {
        pl.energie = 0;
        g = instance_create(pl.x - 6,pl.y,objEBullet);
        ds_map_add(global.coop_net_ids,g,1);
        g.direction = 0;
        g.speed = 8;
    }
    if (qa_tries == 0 && external_call(global.coop_f_wall) - qa_start >= 1900 && !global.coop_wait_restart)
    {
        qa_tries = 1;
        external_call(global.coop_f_log,"QA input 12 " + my_name);
        with (objEffector) { event_perform(ev_keypress,ord("R")); }
    }
}

// Test-only scripted input sequences.
var op, tick, host, pl, g, won;
op = argument0;
tick = argument2;
host = global.coop_role == 1;
pl = instance_find(objPlayerMouse,0);
if (op >= 20) { scrCoopBossProbe(op,argument1,tick); exit; }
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
    if (tick == 38)
    {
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
    if (tick == 20) { external_call(global.coop_f_log,"QA action 8 " + my_name + " won=" + string(qa_event)); }
}
if (op == 11 && room == 96)
{
    with (objEnemyBash) { if ((other.qa_tick mod 6) == 0) { event_perform(ev_mouse,53); } }
    with (objPTigerKill) { if ((other.qa_tick mod 6) == 0) { event_perform(ev_mouse,53); } }
    if (tick == 75 && instance_exists(pl))
    {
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
    if (tick == 37)
    {
        external_call(global.coop_f_log,"QA input 12 " + my_name);
        with (objEffector) { event_perform(ev_keypress,ord("R")); }
    }
}

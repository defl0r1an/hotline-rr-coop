var ally, body, scripted, near_ally;
ally = instance_find(objCoopPuppet,0);
body = instance_find(objPlayer,0);
if (!instance_exists(ally) || ally.stale > 60 || instance_exists(objMaskMenu))
{
    coop_rescue = 0;
    coop_boss_wait = 0;
    exit;
}
near_ally = 0;
if (instance_exists(body) && ally.p_kind == 2 && point_distance(body.x,body.y,ally.t_x,ally.t_y) <= 56)
{
    if (!collision_line(body.x,body.y,ally.t_x,ally.t_y,objSolid,1,1)) { near_ally = 1; }
}
if (near_ally && argument0)
{
    if (coop_rescue == 0) { coop_rescue = coop_clock; }
    if (coop_clock - coop_rescue >= 1100)
    {
        scrCoopBeginFloor(126);
        external_call(global.coop_f_wi,ally.p_life);
        external_call(global.coop_f_end,1);
        coop_rescue = coop_clock;
    }
}
else { coop_rescue = 0; }
// A scripted controller may replace the local body, save a checkpoint, or move it.
// Keep it waiting instead of letting it enter the stock permanent game-over state.
scripted = instance_exists(objBoss) || instance_exists(objPlayerBoss) || instance_exists(objBoss3) || instance_exists(objBoss3Kneel) || instance_exists(objBodyguardCrawl) || instance_exists(objJonesEnemyCrawl) || instance_exists(objBoss1Undead) || instance_exists(objJanitor) || instance_exists(objPrisoner);
if (global.coop_role == 1 && (scripted || instance_exists(objChief) || instance_exists(objWaiter)) && ally.p_kind == 1 && instance_exists(objPlayerDead) && !instance_exists(body))
{
    if (coop_boss_wait == 0) { coop_boss_wait = coop_clock; }
    if (coop_clock - coop_boss_wait >= 2500) { scrCoopRevive(1); }
}
else { coop_boss_wait = 0; }

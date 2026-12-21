// Trigger the actual Deadline ambush and inspect both the moving van and its first wave.
if (room != rmOfficeEntrance) { exit; }
if (coop_test_t == 180 && global.coop_role == 1)
{
    with (objEnemy) { instance_destroy(); }
    with (objKnockedOut) { instance_destroy(); }
    with (objEBullet) { instance_destroy(); }
    global.done = 1;
    objPlayer.x = 128;
    objPlayer.y = 352;
}
if (coop_test_t == 225 && global.coop_role == 1 && instance_exists(objPlayer))
{
    objPlayer.x = 128;
    objPlayer.y = 224;
}
if (global.coop_role == 2 && coop_test_t == 170 && instance_exists(objPlayer))
{
    objPlayer.x = 128;
    objPlayer.y = 256;
}
if (instance_exists(objVan) && coop_test_phase == 0 && global.done == 0)
{
    external_call(global.coop_f_log, "test: van on active floor, clear reset");
    coop_test_phase = 1;
}
if (instance_exists(objVan) && coop_test_phase == 1 && objVan.state == 1)
{
    external_call(global.coop_f_log, "test: van stopped at " + string(round(objVan.x)) + "," + string(round(objVan.y)));
    coop_test_phase = 2;
}
if (coop_test_phase == 2 && global.coop_role == 2 && instance_exists(objCoopEnt))
{
    with (objCoopEnt)
    {
        if (mode == 1 && other.coop_test_phase == 2 && !instance_exists(objEnemy))
        {
            external_call(global.coop_f_log, "test: reinforcements without local AI");
            other.coop_test_phase = 3;
        }
    }
}
if (global.coop_role == 1 && instance_exists(objVan))
{
    // Let the game throw naturally, but keep the test players alive until the first impact.
    with (objEBullet) { instance_destroy(); }
    if (coop_test_phase == 2 && instance_exists(objEnemy))
    {
        external_call(global.coop_f_log, "test: host spawned reinforcement");
        coop_test_phase = 3;
    }
    with (objEnemy) { speed = 0; }
}
if (coop_test_phase == 3 && instance_exists(objBottleExplosion))
{
    external_call(global.coop_f_log, "test: bottle landed at " + string(round(objBottleExplosion.x)) + "," + string(round(objBottleExplosion.y)));
    coop_test_phase = 4;
}

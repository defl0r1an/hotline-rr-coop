// Use both directions of the persistent staircase and the real boss Room Start.
if (global.coop_role == 1)
{
    if (room == rmHouse1Downstairs && coop_test_phase == 0 && coop_test_t == 200)
    {
        with (objEnemy) { instance_destroy(); }
        with (objKnockedOut) { instance_destroy(); }
        coop_test_phase = 1;
        objEffector.nextroom = rmHouse1Upstairs;
        objEffector.next = 1;
        objEffector.fade = 1;
    }
    if (room == rmHouse1Upstairs && coop_test_phase == 1 && coop_test_t >= 100 && ready_room == room)
    {
        with (objEnemy) { instance_destroy(); }
        with (objKnockedOut) { instance_destroy(); }
        global.done = 1;
        coop_test_phase = 2;
        objEffector.nextroom = rmHouse1Downstairs;
        objEffector.next = 1;
        objEffector.fade = 1;
    }
    if (room == rmHouse1Downstairs && coop_test_phase == 2 && instance_exists(objBoss1) && ready_room == room && instance_exists(objEffectorHouse))
    {
        external_call(global.coop_f_log, "test: host return encounter " + sprite_get_name(objBoss1.sprite_index));
        coop_test_phase = 3;
    }
}
else if (room == rmHouse1Downstairs && !instance_exists(objBoss1Spawn) && !instance_exists(objBoss) && instance_exists(objBossChair) && instance_number(objPlayer) == 1 && coop_test_phase == 0)
{
    with (objCoopEnt)
    {
        if (string_pos("sprBoss1", sprite_get_name(sprite_index)) == 1 && other.coop_test_phase == 0)
        {
            external_call(global.coop_f_log, "test: client return encounter " + sprite_get_name(sprite_index));
            other.coop_test_phase = 1;
        }
    }
}

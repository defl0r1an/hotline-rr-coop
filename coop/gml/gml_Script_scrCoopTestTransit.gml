// Put the joining player on a real exit. Check both player bodies after the arrival animation.
var body, dest, puppet;
body = instance_find(objPlayer, 0);
if (room == rmBuildingFloor1)
{
    if (global.coop_role == 1 && coop_test_t == 200)
    {
        objEffector.nextroom = rmPhoneHomEntrance;
        objEffector.next = 1;
        objEffector.fade = 1;
    }
    exit;
}
if (room == global.level || room == rmPhoneHomEntrance)
{
    if (global.coop_role == 1 && coop_test_t == 175)
    {
        with (objEnemy) { instance_destroy(); }
        with (objKnockedOut) { instance_destroy(); }
        with (objEBullet) { instance_destroy(); }
    }
    if (global.coop_role == 2 && coop_test_t == 225 && instance_exists(body))
    {
        dest = instance_find(objElevator, 0);
        if (!instance_exists(dest)) { dest = instance_find(objTransitioner, 0); }
        if (instance_exists(dest))
        {
            body.x = dest.x;
            body.y = dest.y;
            external_call(global.coop_f_log, "test: stepping on the floor exit " + object_get_name(dest.object_index));
        }
    }
    exit;
}
puppet = instance_find(objCoopPuppet, 0);
if (coop_test_t == 80)
{
    external_call(global.coop_f_log, "test: upstairs players " + string(instance_number(objPlayer)) + " ghosts " + string(instance_number(objCoopEnt)));
    if (instance_exists(body))
    {
        external_call(global.coop_f_log, "test: arrived " + object_get_name(body.object_index) + " at " + string(body.x) + "," + string(body.y));
    }
}
if (coop_test_t < 80 || coop_test_phase != 0 || !instance_exists(body) || !instance_exists(puppet)) { exit; }
if (instance_number(objPlayer) != 1 || body.persistent || !body.visible || puppet.p_kind != 1 || puppet.stale > 30) { exit; }
if (body.x < 10 || body.y < 10 || body.x >= room_width - 10 || body.y >= room_height - 10) { exit; }
if (collision_circle(body.x, body.y, 10, objSolid, false, true) != noone) { exit; }
if (room == rmPhoneHomUpstairsBiker && (!instance_exists(objPlayerBiker) || puppet.p_legspr < 256 || puppet.p_legspr > 257)) { exit; }
if (room == rmGriffinUpstairs && (!instance_exists(objPlayerGriffin) || puppet.p_legspr != 548)) { exit; }
if (global.coop_role == 2 && room != rmGriffinUpstairs && !instance_exists(objCoopEnt)) { exit; }
coop_test_phase = 1;
external_call(global.coop_f_log, "test: single mobile player and visible partner in " + room_get_name(room));

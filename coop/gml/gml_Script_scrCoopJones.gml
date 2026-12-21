// The local boss normally controls the lights and replaces the cutscene player after two calls.
var phase, player;
if (global.coop_role == 1)
{
    phase = 5;
    if (instance_exists(objJonesBoss)) { phase = objJonesBoss.state; }
    if (instance_exists(objJonesKnocked)) { phase = 6; }
    if (phase != coop_jones || coop_snapshot)
    {
        coop_jones = phase;
        scrCoopBeginFloor(53);
        external_call(global.coop_f_wi, phase);
        external_call(global.coop_f_end, 1);
    }
    exit;
}
if (coop_jones == -100) { exit; }
global.player_lock = (coop_jones < 2);
if (instance_exists(objSecretSewerShadow))
{
    if (coop_jones == -3) { objSecretSewerShadow.dir = min(160, objSecretSewerShadow.dir + 1); }
    if (coop_jones >= -1) { objSecretSewerShadow.dir = 160; }
    if (coop_jones >= 2) { objSecretSewerShadow.dir1 = lerp(objSecretSewerShadow.dir1, 625, 0.015); }
}
if (coop_jones >= 2 && coop_jones <= 4 && instance_exists(objPlayerMouseHouse))
{
    player = instance_create(objPlayerMouseHouse.x, objPlayerMouseHouse.y, objPlayerMouse);
    player.ammo = objPlayerMouseHouse.ammo;
    player.sprite_index = sprPWalkLighter;
    player.maskon = 1;
    player.maskindex = global.maskindex;
    player.Spark = -1;
    with (objPlayerMouseHouse) { instance_destroy(); }
    if (!global.playing) { sxeasy_play(global.MadnessAlligatorLoop); global.playing = 1; }
}

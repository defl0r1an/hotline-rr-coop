// Resume only after the local mask and spawn animation have finished. Do not replay an attack animation.
var body, fallen, weapon;
if (instance_exists(objMaskMenu))
{
    if (objMaskMenu.on == 1 && global.coop_restore_mask >= 0 && global.coop_restore_mask < 28)
    {
        with (objMaskMenu)
        {
            select = global.coop_restore_mask;
            event_perform(ev_keypress, vk_enter);
        }
        // A locked mask must not prevent the player from choosing another one.
        global.coop_restore_mask = -1;
    }
    exit;
}
body = instance_find(objPlayerMouse, 0);
if (!instance_exists(body)) { body = instance_find(objPlayerBiker,0); }
if (!instance_exists(body)) { body = instance_find(objPlayerGriffin,0); }
if (body == noone || !instance_exists(body))
{
    if (instance_exists(objPlayerDead) || instance_exists(objPlayer)) { global.coop_restore = 0; }
    exit;
}
if (body.sprite_index == sprPMaskSlip || body.persistent) { exit; }
if (global.coop_restore_x >= 0 && global.coop_restore_x < room_width && global.coop_restore_y >= 0 && global.coop_restore_y < room_height)
{
    with (body)
    {
        if (!place_meeting(global.coop_restore_x, global.coop_restore_y, objSolid))
        {
            x = global.coop_restore_x;
            y = global.coop_restore_y;
        }
    }
}
if (global.coop_restore == 2)
{
    global.coop_restoring_dead = 1;
    fallen = instance_create(body.x, body.y, objPlayerDead);
    global.coop_restoring_dead = 0;
    fallen.sprite_index = sprPBackBlunt;
    with (body) { instance_destroy(); }
    external_call(global.coop_f_log, "resume: restored spectator");
}
else
{
    if (body.object_index != objPlayerMouse)
    {
        body.ammo = global.coop_restore_ammo;
        global.coop_restore = 0;
        external_call(global.coop_f_log,"resume: restored special actor " + object_get_name(body.object_index));
        exit;
    }
    weapon = global.coop_restore_weapon;
    body.sprite_index = sprPWalkUnarmed;
    body.image_index = 0;
    body.image_speed = 0;
    body.ammo = 0;
    if (weapon >= 0 && weapon <= 52)
    {
        if (weapon == 43 || weapon == 50 || weapon == 51)
        {
            body.sprite_index = sprPWalkThrow;
            body.throwindex = 8;
            if (weapon == 50) { body.throwindex = 10; }
            if (weapon == 51) { body.throwindex = 11; }
        }
        else
        {
            scrIndexToWeapon2(weapon);
        }
        body.ammo = global.coop_restore_ammo;
    }
    external_call(global.coop_f_log, "resume: restored " + sprite_get_name(body.sprite_index) + " ammo " + string(body.ammo) + " at " + string(round(body.x)) + "," + string(round(body.y)));
}
global.coop_restore = 0;

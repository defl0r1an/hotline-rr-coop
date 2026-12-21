// Called only for a real fallen body, never during executions or stairs.
var body, fallen, ally, actor;
fallen = instance_find(objPlayerDead,0);
ally = instance_find(objCoopPuppet,0);
actor = global.coop_actor;
if (instance_exists(objPlayer) || !instance_exists(fallen) || !instance_exists(ally) || ally.p_kind != 1 || ally.stale > 60) { exit; }
if (actor != objPlayerMouse && actor != objPlayerBiker && actor != objPlayerGriffin) { exit; }
if (!instance_exists(objEffector) || objEffector.next || objEffector.fade || global.coop_wait_restart || instance_exists(objPhoneConversation)) { exit; }
if (!argument0 && (point_distance(ally.t_x,ally.t_y,fallen.x,fallen.y) > 68 || collision_line(ally.t_x,ally.t_y,fallen.x,fallen.y,objSolid,1,1))) { exit; }
if (position_meeting(ally.t_x,ally.t_y,objSolid)) { exit; }
body = instance_create(ally.t_x,ally.t_y,actor);
with (fallen) { instance_destroy(); }
if (actor == objPlayerMouse) { body.sprite_index = sprPWalkUnarmed; }
body.ammo = 0;
body.image_index = 0;
body.persistent = false;
global.NotDead = 1;
global.coop_spec_t = 0;
global.coop_life += 1;
with (objBoss1) { if (state == 1000) { state = 2; } }
with (objBoss2) { if (state == 1000) { state = 3; } }
objEffector.playeroncareffector = 0;
global.coop_notice = "BACK IN ACTION";
global.coop_notice_time = 80;
external_call(global.coop_f_log,"revived " + object_get_name(actor) + " scripted=" + string(argument0));

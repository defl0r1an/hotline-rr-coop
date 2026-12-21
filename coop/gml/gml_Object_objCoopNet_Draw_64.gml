// Draw GUI: small co-op status line while a session exists (the CO-OP submenu shows it in its own style).
var txt, yy;
if (global.coop_frozen)
{
    draw_set_alpha(1);
    draw_set_color(c_black);
    draw_rectangle(0,0,4096,2160,false);
    draw_set_font(fntDate);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_text(36,48,"CO-OP PAUSED#F9  RESUME##" + scrCoopStatusText());
    exit;
}
if (global.coop_active && global.coop_role == 2 && !instance_exists(objEffectorHouse))
{
    with (objPhone)
    {
        if (called == 1 && answered == 0)
        {
            draw_sprite(sprArrow, 0, x - view_xview[0], y - view_yview[0] - 12);
        }
    }
}
if (instance_exists(objTitleNew))
{
    if (objTitleNew.level == 2)
    {
        exit;
    }
}
if (global.coop_active && instance_exists(objPhoneConversation))
{
    if (!instance_exists(objEffectorHouse) && !instance_exists(objDizzy))
    {
        sprite = objPhoneConversation.sprite;
        dialoguefont = 7;
        if (global.language == 1)
        {
            dialoguefont = 8;
        }
        else if (global.dialoguestyle == 0)
        {
            dialoguefont = 44;
        }
        scrDrawConversation();
    }
}
else
{
    phonex = 0;
    blackx = -15;
}
if (global.coop_state == 0 && global.coop_notice_time <= 0)
{
    exit;
}
txt = "CO-OP: " + scrCoopStatusText();
if (global.coop_syncing && global.coop_active) { txt = "CO-OP: SYNCING FLOOR..."; }
if (room == rmMenu)
{
    txt += "   (F7 HOST  F8 JOIN  F11 LEAVE)";
}
draw_set_font(fntDate);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
yy = 8;
if (global.coop_state != 0)
{
    draw_set_color(c_black);
    draw_text(10, yy + 2, txt);
    draw_set_color(c_white);
    draw_text(8, yy, txt);
    yy += 20;
    if (global.coop_active)
    {
        if (global.coop_role == 2 && instance_exists(objPlayer) && instance_exists(objCoopPuppet) && objCoopPuppet.p_kind == 2 && objCoopPuppet.p_retry)
        {
            draw_set_color(c_yellow);
            draw_text(8,yy,"HOST DOWN  HOLD R TO RETRY FLOOR");
            yy += 20;
        }
        if (coop_peer_vote || coop_vote)
        {
            draw_set_color(c_yellow);
            if (coop_vote) { draw_text(8,yy,"WAITING FOR PARTNER  F9 CANCEL"); }
            else { draw_text(8,yy,"PARTNER REQUESTS PAUSE  F9 ACCEPT"); }
            yy += 20;
        }
        with (objCoopPuppet)
        {
            if (p_kind != 0)
            {
                hud_x = x - view_xview[0];
                hud_y = y - view_yview[0];
                if (hud_x < 0 || hud_y < 0 || hud_x >= view_wview[0] || hud_y >= view_hview[0])
                {
                    hud_dir = point_direction(view_wview[0] / 2,view_hview[0] / 2,hud_x,hud_y);
                    hud_x = clamp(hud_x,16,view_wview[0]-16);
                    hud_y = clamp(hud_y,42,view_hview[0]-16);
                    draw_set_color(c_aqua);
                    if (p_kind == 2) { draw_set_color(c_red); }
                    draw_line(hud_x,hud_y,hud_x-lengthdir_x(12,hud_dir-33),hud_y-lengthdir_y(12,hud_dir-33));
                    draw_line(hud_x,hud_y,hud_x-lengthdir_x(12,hud_dir+33),hud_y-lengthdir_y(12,hud_dir+33));
                }
            }
        }
    }
}
if (global.coop_state == 3 && (keyboard_check(vk_tab) || (!global.coop_active && global.coop_scene != "")))
{
    txt = "HOST " + string(global.coop_host_kills) + "   GUEST " + string(global.coop_guest_kills) + "   SCORE " + string(global.coop_score);
    if (global.coop_active) { txt += "   F9 PAUSE"; }
    else
    {
        txt += "#" + global.coop_scene;
        if (global.coop_story != "") { txt += "#" + global.coop_story; }
    }
    draw_set_color(c_black);
    draw_text(10,yy+2,txt);
    draw_set_color(c_aqua);
    draw_text(8,yy,txt);
    yy += 22;
}
if (global.coop_notice_time > 0 && global.coop_notice != "")
{
    draw_set_color(c_black);
    draw_text(10, yy + 2, global.coop_notice);
    draw_set_color(c_yellow);
    draw_text(8, yy, global.coop_notice);
}
draw_set_color(c_white);

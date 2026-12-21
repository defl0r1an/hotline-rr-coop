// Draw GUI: small co-op status line while a session exists (the CO-OP submenu shows it in its own style).
var txt, yy;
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
}
if (global.coop_notice_time > 0 && global.coop_notice != "")
{
    draw_set_color(c_black);
    draw_text(10, yy + 2, global.coop_notice);
    draw_set_color(c_yellow);
    draw_text(8, yy, global.coop_notice);
}
draw_set_color(c_white);

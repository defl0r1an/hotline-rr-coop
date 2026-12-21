// The climb actor sets fade in Step after the normal client exit guard has run.
// Only the host may enter that animation. A guest can start it after leaving the spawn.
if (global.coop_role == 2 && global.coop_client_floor)
{
    if (!place_meeting(x - 8,y,objPlayerBiker) && !place_meeting(x,y + 8,objPlayerMouseHouse) && !place_meeting(x,y + 8,objPlayerMouse) && !place_meeting(x - 8,y,objPlayerBikerHouse))
    {
        global.coop_ladder_ready = 1;
    }
    else if (global.done == 1 && global.coop_ladder_ready && global.coop_active)
    {
        scrCoopSendReqExit(id);
    }
    exit;
}

if (global.coop_role == 2 && global.coop_client_floor && room == rmJanitors)
{
    if (global.coop_active && global.done == 0 && enter == 0 && place_meeting(x + 4,y,objPlayerBikerHouse) && abs(objPlayerBikerHouse.y - y - 78) < 4)
    {
        scrCoopSendReqExit(id);
    }
    exit;
}

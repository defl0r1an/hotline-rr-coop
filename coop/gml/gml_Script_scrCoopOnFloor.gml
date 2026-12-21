// The reset walk must finish before announcing a room. Only chapter controllers count here.
// No var locals inside with() and no variable_global_exists: both crash this runner build.
var coop_i, coop_n, coop_inst;
if (global.PauseRestart != 0 || room == rmPause)
{
    return 0;
}
coop_n = instance_number(objEffector);
for (coop_i = 0; coop_i < coop_n; coop_i += 1)
{
    coop_inst = instance_find(objEffector, coop_i);
    if (!instance_exists(coop_inst))
    {
        continue;
    }
    if (coop_inst.object_index == objEffector)
    {
        return 1;
    }
    if (coop_inst.object_index == objEffectorHouse && (room == rmAlley || room == rmPoliceHQFloor3 || room == rmPoliceHQFloor3TigerHard || room == rmMansionBalcony || room == rmJanitors || room == rmHideout || room == rmHospitalCutscene))
    {
        return 1;
    }
    if (coop_inst.object_index == objEffectorHospital && (room == rmHospitalTopFloor || room == rmHospitalEntrance || room == rmMorgue || room == rmMadnessMorgue))
    {
        return 1;
    }
    if (coop_inst.object_index == objEffectorHouse && (room == rmSecretSewer || room == rmPhoneHomUpstairs || room == rmMansionMainHall || room == rmPhoneHomUpstairsBiker))
    {
        return 1;
    }
    // The game swaps the controller in place at the ringing phone and the two return encounters.
    if (coop_inst.object_index == objEffectorHouse && (room == rmBuildingFloor4 || room == rmOfficeEntrance || room == rmHouse1Downstairs || room == rmHighballer || room == rmEurogamer || room == rmNoodleShop || room == rmArcadeDownstairs || room == rmPhoneHomEntranceBiker || room == rmBossClubFloor3 || room == rmHotel3))
    {
        return 1;
    }
}
return 0;

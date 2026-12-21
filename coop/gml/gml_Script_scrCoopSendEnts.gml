// Host, from objCoopNet's End Step every 3rd frame on a co-op floor: the look of every enemy, knocked-out
// enemy, corpse, floor weapon and flying throw (ENT, unreliable), plus DESPAWN (65: room i, nid i, reliable) for the ones gone since the
// last pass. Corpses do not move, so they are only re-sent every 15th pass (about once a second).
var coop_i, coop_n, coop_nid, coop_tmp;
coop_ent_pass += 1;
coop_ent_refresh = coop_snapshot || (coop_ent_pass mod 15) == 1;
ds_map_clear(coop_ent_now);
ds_list_clear(coop_ent_list_now);
with (objEnemy)
{
    scrCoopEntSend(1, scrCoopLegsFor(object_index, sprite_index), direction, image_index * 2);
}
with (objSwat)
{
    scrCoopEntSend(1, sprSwatLegs, direction, image_index * 2);
}
// Knocked-out enemies and floor weapons become real (frozen) instances on the client, so its own execution and
// pickup code works on them; legspr carries their object index, legimg the weapon's ammo.
with (objKnockedOut)
{
    scrCoopEntSend(2, object_index, angle, 0);
}
with (objWeapon)
{
    scrCoopEntSend(5, object_index, image_angle, ammo);
}
with (objThrowingWeapon)
{
    scrCoopEntSend(4, -1, image_angle, 0);
}
with (objSwatKnockedOut)
{
    scrCoopEntSend(4, -1, image_angle, 0);
}
with (objDeadBody)
{
    // Corpses the client created itself (CORPSE) already exist there.
    if (!ds_map_exists(other.coop_ent_skip, id))
    {
        scrCoopEntSend(3, -1, image_angle, 0);
    }
}
with (objBoss)
{
    if (object_index == objCEO)
    {
        scrCoopEntSend(1, sprEFatLegs, direction, image_index * 2);
    }
    else if (object_index == objBoss2)
    {
        if (sprite_index == sprBoss2Computer || sprite_index == sprMCBikerDodge)
        {
            scrCoopEntSend(4, -1, direction, 0);
        }
        else
        {
            scrCoopEntSend(1, sprBikerLegs, direction, image_index * 2);
        }
    }
    else if (object_index == objBodyguard)
    {
        if (speed > 0 && sprite_index != sprBodyguardKnockedOutTKnife && sprite_index != sprBodyguardGetUp)
        {
            scrCoopEntSend(1, sprBodyguardLegs, direction, legindex);
        }
        else
        {
            scrCoopEntSend(4, -1, direction, 0);
        }
    }
    else if (object_index == objJonesBoss)
    {
        if (sprite_index == sprJonesStartChainsaw)
        {
            scrCoopEntSend(4, -1, direction, 0);
        }
        else
        {
            scrCoopEntSend(1, sprJonesLegs, direction, image_index * 2);
        }
    }
    else if (object_index == objBoss1)
    {
        if (sprite_index == sprBoss1Walk)
        {
            scrCoopEntSend(1, sprEFatLegs, direction, image_index * 2);
        }
        else
        {
            scrCoopEntSend(4, -1, direction, 0);
        }
    }
    else
    {
        scrCoopEntSend(4, -1, image_angle, 0);
    }
}
if (room == rmSecretSewer)
{
    with (objJonesEnemyCrawl) { scrCoopEntSend(4, -1, image_angle, 0); }
}
if (room == rmHouse1Downstairs)
{
    with (objBoss1Die) { scrCoopEntSend(4, -1, image_angle, 0); }
    with (objBossJacket) { scrCoopEntSend(3, -1, image_angle, 0); }
}
with (objMiscEnemy)
{
    scrCoopEntSend(4, -1, image_angle, 0);
}
with (objPanther)
{
    scrCoopEntSend(4, -1, image_angle, 0);
}
// These encounters are not children of the standard boss object.
with (objPrisoner) { scrCoopEntSend(4, -1, direction, 0); }
with (objPlayerBoss) { scrCoopEntSend(1, 42, direction, legindex); }
with (objBikerKnocked) { scrCoopEntSend(4, -1, image_angle, 0); }
with (objJanitor) { scrCoopEntSend(4, -1, direction, 0); }
with (objJanitorDennisDie) { scrCoopEntSend(3, -1, image_angle, 0); }
with (objJanitorJonatanDie) { scrCoopEntSend(3, -1, image_angle, 0); }
with (objBoss1Undead) { scrCoopEntSend(4, -1, direction, 0); }
with (objClubOwner) { scrCoopEntSend(4, -1, image_angle, 0); }
with (objSushiGuy) { scrCoopEntSend(4, -1, image_angle, 0); }
with (objDoctorPatrol) { scrCoopEntSend(4, -1, direction, 0); }
with (objBodyguardCrawl) { scrCoopEntSend(4, -1, image_angle, 0); }
with (objBossgun) { scrCoopEntSend(4, -1, image_angle, 0); }
with (objPantherCrawl) { scrCoopEntSend(4, -1, image_angle, 0); }
with (objESubwayStatic)
{
    scrCoopEntSend(4, -1, image_angle, 0);
}
if (room == rmOfficeEntrance)
{
    with (objVan)
    {
        scrCoopEntSend(6, objVan, image_angle, state);
    }
    with (objVanBottom) { scrCoopEntSend(3, -1, image_angle, 0); }
    with (objBoss3) { scrCoopEntSend(1, sprBoss3Legs, direction, image_index * 2); }
    with (objBoss3Kneel) { scrCoopEntSend(4, -1, direction, 0); }
    with (objBoss3Dead) { scrCoopEntSend(4, -1, image_angle, 0); }
}
// Only the host resolves the impact. The resulting bottle explosion travels as FIRE.
with (objMolotov) { scrCoopEntSend(4, -1, image_angle, 0); }
with (objThrowingKnife) { scrCoopEntSend(4, -1, image_angle, 0); }
coop_n = ds_list_size(coop_ent_list_prev);
for (coop_i = 0; coop_i < coop_n; coop_i += 1)
{
    coop_nid = ds_list_find_value(coop_ent_list_prev, coop_i);
    if (!ds_map_exists(coop_ent_now, coop_nid))
    {
        ds_map_delete(coop_ent_sum, coop_nid);
        scrCoopBeginFloor(65);
        external_call(global.coop_f_wi, room);
        external_call(global.coop_f_wi, coop_nid);
        external_call(global.coop_f_end, 1);
    }
}
coop_tmp = coop_ent_list_prev;
coop_ent_list_prev = coop_ent_list_now;
coop_ent_list_now = coop_tmp;

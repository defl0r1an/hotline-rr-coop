// End Step: this PC's player look and new projectiles for the partner (and, on the host, the enemies every 3rd
// frame), then the projectile watermark is moved past everything created so far, and the frame is sent.
if (global.coop_frozen || coop_thaw) { external_call(global.coop_f_flush); exit; }
coop_frame += 1;
if (global.coop_state == 3 && global.coop_role == 1 && peer_hello) { scrCoopResults(); }
if (global.coop_active && global.coop_epoch > 0 && global.coop_restore == 0)
{
    scrCoopSendPState();
    scrCoopSendShots();
    if (global.coop_role == 1 && ready_room == room)
    {
        if (coop_clock >= coop_audit_at) { coop_snapshot = 1; }
        if (coop_snapshot)
        {
            coop_audit_at = coop_clock + 4200;
            scrCoopBeginFloor(123);
            external_call(global.coop_f_wi,global.coop_serial);
            external_call(global.coop_f_end,1);
        }
        if (coop_snapshot || (coop_frame mod 3) == 0)
        {
            scrCoopSendEnts();
        }
        scrCoopSendDoors();
        if (coop_snapshot)
        {
            scrCoopBeginFloor(124);
            external_call(global.coop_f_wi,global.coop_serial);
            external_call(global.coop_f_end,1);
        }
        coop_snapshot = 0;
    }
}
with (instance_create(0, 0, objCoopMarker))
{
    other.coop_mark = id;
    instance_destroy();
}
external_call(global.coop_f_flush);

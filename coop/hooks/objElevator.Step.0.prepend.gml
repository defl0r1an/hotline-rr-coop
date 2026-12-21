if (global.coop_active && room == rmMansionBalcony) { exit; }
// Stepping out must precede another request. A fresh spawn can be on the lift pad itself.
if (global.coop_active && global.coop_lift_entry == id)
{
    if (collision_circle(x, y, 14, objPlayer, false, true) != noone)
    {
        mask_index = sprElevatorFloor;
        image_index = 6;
        index = 6;
        exit;
    }
    global.coop_lift_entry = noone;
}
// Co-op client: the elevator does not run here; standing in it asks the host to take both players on.
if (global.coop_role == 2 && global.coop_active)
{
    // The elevator's own Step (skipped here) sets up its collision mask, so test the distance to its centre.
    if (valid && collision_circle(x, y, 14, objPlayer, false, true) != noone)
    {
        scrCoopSendReqExit(id);
    }
    exit;
}

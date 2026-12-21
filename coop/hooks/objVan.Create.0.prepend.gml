// Network copy: keep the original mask and collision events, never run the boss setup twice.
if (global.coop_client_floor && global.coop_role == 2)
{
    image_speed = 0;
    doorangle = 0;
    headdir = 90;
    state = 0;
    exit;
}

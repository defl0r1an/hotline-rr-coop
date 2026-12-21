// Only the authoritative crawl animation can unblock Jones.
if (global.coop_role == 2 && global.coop_state == 3 && room == rmSecretSewer)
{
    instance_destroy();
    exit;
}

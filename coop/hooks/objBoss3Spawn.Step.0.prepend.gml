// Only the host can trigger the van encounter. A dead host has no player coordinates.
if (global.coop_client_floor || !instance_exists(objPlayer))
{
    exit;
}

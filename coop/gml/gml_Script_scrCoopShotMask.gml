if (global.coop_active && global.coop_role == 1 && ds_map_exists(global.coop_net_ids,argument0))
{
    var slot;
    slot = ds_map_find_value(global.coop_net_ids,argument0);
    if (slot >= 100) { return slot - 100; }
}
return global.maskindex;

// A reliable baseline is a set. Objects newer than that baseline may already have arrived on channel 1.
var idx, key, copy_id, removed;
removed = 0;
for (idx = ds_list_size(coop_ent_list_prev) - 1; idx >= 0; idx -= 1)
{
    key = ds_list_find_value(coop_ent_list_prev,idx);
    if (!ds_map_exists(global.coop_ents,key))
    {
        ds_list_delete(coop_ent_list_prev,idx);
        continue;
    }
    if (ds_map_exists(global.coop_repair,key)) { continue; }
    if (ds_map_exists(global.coop_versions,key) && ds_map_find_value(global.coop_versions,key) > coop_audit_serial) { continue; }
    copy_id = ds_map_find_value(global.coop_ents,key);
    ds_map_delete(global.coop_ents,key);
    ds_list_delete(coop_ent_list_prev,idx);
    if (instance_exists(copy_id))
    {
        ds_map_delete(global.coop_net_ids,copy_id);
        global.coop_netdestroy = 1;
        with (copy_id) { instance_destroy(); }
        global.coop_netdestroy = 0;
        removed += 1;
    }
}
if (test_auto || removed)
{
    external_call(global.coop_f_log,"audit restored=" + string(coop_repaired) + " removed=" + string(removed));
}
coop_audit_serial = -1;
if (global.coop_syncing)
{
    global.coop_syncing = 0;
    external_call(global.coop_f_log,"floor synchronized " + string(room) + " epoch " + string(global.coop_epoch));
}

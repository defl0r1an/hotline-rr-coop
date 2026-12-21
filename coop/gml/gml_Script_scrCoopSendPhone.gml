// The original Draw events use local enemy counts, which are always zero on a client.
var device, phase;
device = instance_find(objPhone, 0);
phase = 0;
if (device != noone && instance_exists(device))
{
    phase = device.called + 2 * device.answered;
}
else
{
    device = instance_find(objBossPhone, 0);
    if (device == noone || !instance_exists(device)) { exit; }
    phase = device.on + 2 * device.talked + 4 * device.called;
}
if (phase == coop_phone_state) { exit; }
coop_phone_state = phase;
scrCoopBeginFloor(52);
external_call(global.coop_f_wi, room);
external_call(global.coop_f_wi, device.object_index);
external_call(global.coop_f_wi, phase);
external_call(global.coop_f_end, 1);

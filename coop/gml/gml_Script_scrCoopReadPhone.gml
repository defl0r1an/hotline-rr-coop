var device, phase, kind;
if (external_call(global.coop_f_ri) != room) { exit; }
kind = external_call(global.coop_f_ri);
phase = external_call(global.coop_f_ri);
if (kind != objPhone && kind != objBossPhone) { exit; }
device = instance_find(kind, 0);
if (device == noone || !instance_exists(device)) { exit; }
if (kind == objPhone)
{
    device.called = phase & 1;
    device.answered = (phase >> 1) & 1;
}
else
{
    device.on = phase & 1;
    device.talked = (phase >> 1) & 1;
    device.called = (phase >> 2) & 1;
}
if ((phase & 2) != 0 || (phase & 1) == 0)
{
    device.alarm[0] = -1;
    audio_stop_sound(sndPhoneCall);
}
else if (kind == objPhone || device.called == 1)
{
    device.alarm[0] = 1;
}
coop_phone_state = phase;

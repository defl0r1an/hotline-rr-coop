// End-to-end echo includes both runner queues and artificial delay, unlike ENet's internal ping.
var now_ms, elapsed_ms, phase, delay_ms;
now_ms = external_call(global.coop_f_time);
coop_clock = now_ms;
coop_ticks += 1;
elapsed_ms = now_ms - coop_sample;
if (elapsed_ms >= 2000)
{
    global.coop_tick_ms = clamp(elapsed_ms / coop_ticks,12,100);
    if (test_auto)
    {
        external_call(global.coop_f_log,"metrics fps=" + string(round(1000 * coop_ticks / elapsed_ms)) + " ping=" + string(round(global.coop_latency)) + " peak=" + string(round(coop_peak)) + " jitter=" + string(round(global.coop_jitter)) + " gaps=" + string(global.coop_loss));
    }
    coop_peak = 0;
    coop_sample = now_ms;
    coop_ticks = 0;
}
if (coop_qa_jitter)
{
    phase = floor(external_call(global.coop_f_wall) / 2100) mod 6;
    if (phase != coop_qa_phase)
    {
        coop_qa_phase = phase;
        delay_ms = 25;
        if (phase == 1) { delay_ms = 75; }
        if (phase == 2) { delay_ms = 175; }
        if (phase == 3) { delay_ms = 400; }
        if (phase == 4) { delay_ms = 100; }
        external_call(global.coop_f_netsim,delay_ms,sim_loss);
    }
}
if (peer_hello && now_ms >= coop_ping_at)
{
    coop_ping_at = now_ms + 240;
    external_call(global.coop_f_begin,7);
    external_call(global.coop_f_wd,now_ms);
    external_call(global.coop_f_end,0);
}

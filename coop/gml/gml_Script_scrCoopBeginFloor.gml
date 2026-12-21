// Protocol 3: every gameplay message (type >= 17) starts with the host's floor generation.
// The same room and instance IDs are reused after R, including during the restart fade.
external_call(global.coop_f_begin, argument0);
external_call(global.coop_f_wi, global.coop_epoch);

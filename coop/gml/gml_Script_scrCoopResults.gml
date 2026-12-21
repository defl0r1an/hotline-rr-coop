// Host-owned chapter counters. A new level resets totals, a floor change preserves them.
var delta, story_text, stage_name;
story_text = "";
stage_name = "";
if (global.coop_active)
{
    if (global.coop_stats_level != global.level)
    {
        global.coop_stats_level = global.level;
        global.coop_host_kills = 0;
        global.coop_guest_kills = 0;
        global.coop_prev_kills = 0;
    }
    delta = max(0,global.kills - global.coop_prev_kills);
    global.coop_prev_kills = global.kills;
    global.coop_guest_kills += global.coop_guest_delta;
    global.coop_host_kills += max(0,delta - global.coop_guest_delta);
    global.coop_guest_delta = 0;
    global.coop_score = round(global.myscore);
}
else if (room != rmMenu && global.PauseRestart == 0)
{
    stage_name = "STORY";
    if (room == rmScore || room == rmScoreDetails) { stage_name = "CHAPTER RESULTS"; }
    if (room == rmChapter) { stage_name = "NEXT CHAPTER"; }
    if (string(global.title) != "") { stage_name += "  " + string_upper(string(global.title)); }
    if (instance_exists(objPhoneConversation))
    {
        with (objPhoneConversation)
        {
            other.coop_subtitle = line1[current] + "#" + line2[current];
        }
        story_text = coop_subtitle;
    }
}
global.coop_scene = stage_name;
global.coop_story = story_text;
if (coop_clock < coop_stats_at && coop_last_story == stage_name + story_text) { exit; }
coop_stats_at = coop_clock + 950;
coop_last_story = stage_name + story_text;
external_call(global.coop_f_begin,10);
external_call(global.coop_f_wi,global.coop_host_kills);
external_call(global.coop_f_wi,global.coop_guest_kills);
external_call(global.coop_f_wi,global.coop_score);
external_call(global.coop_f_ws,stage_name);
external_call(global.coop_f_ws,story_text);
external_call(global.coop_f_end,1);

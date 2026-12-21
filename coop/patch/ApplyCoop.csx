// Injects the co-op code into a clean Super R-R data.win:
//   coop\gml\*.gml   new scripts and objCoopNet events (full code entries)
//   coop\hooks\*.gml small edits of existing game events, named <object>.<Event>.<subtype>.<mode>.gml
//                    mode = prepend | append | findreplace | replace-level0 (objTitleNew's level-0 menu drawing block)
// Run on the untouched backup and write to a new file:
//   UndertaleModCli load _backup_original\data.win -s coop\patch\ApplyCoop.csx -o _work\data.win -f < NUL
using System;
using System.IO;
using System.Linq;
using UndertaleModLib.Compiler;

string root = Path.GetFullPath(Path.Combine(Path.GetDirectoryName(FilePath), ".."));
string gmlDir = Path.Combine(root, "coop", "gml");
string hookDir = Path.Combine(root, "coop", "hooks");

if (Data.GameObjects.ByName("objCoopNet") != null)
    throw new Exception("This data.win already contains co-op code; patch the clean backup instead.");

// Create the new objects up front, so code that names them compiles against them.
var net = new UndertaleGameObject
{
    Name = Data.Strings.MakeString("objCoopNet"),
    Persistent = true,
    Visible = true,
    Depth = -1000000,
};
Data.GameObjects.Add(net);
// The partner's body. Not a child of objPlayer on purpose; drawn just under the local player (depth -3).
Data.GameObjects.Add(new UndertaleGameObject
{
    Name = Data.Strings.MakeString("objCoopPuppet"),
    Persistent = false,
    Visible = true,
    Depth = -2,
});
// Projectile watermark object: created and destroyed every frame to learn the next instance id.
Data.GameObjects.Add(new UndertaleGameObject
{
    Name = Data.Strings.MakeString("objCoopMarker"),
    Persistent = false,
    Visible = false,
    Depth = 0,
});
// Client-side ghosts of host enemies / corpses (depth is set per entity when created).
Data.GameObjects.Add(new UndertaleGameObject
{
    Name = Data.Strings.MakeString("objCoopEnt"),
    Persistent = false,
    Visible = true,
    Depth = 0,
});

var quietTest = Environment.GetEnvironmentVariable("SUPERRR_QUIET_TEST") == "1";
var files = Directory.GetFiles(gmlDir, "*.gml")
    .Concat(quietTest ? Directory.GetFiles(Path.Combine(root,"coop","tests"),"gml_Script_*.gml") : Array.Empty<string>())
    .OrderBy(f => f).ToArray();
// The GMS1 compiler silently accepts misspelled asset names as uninitialised instance fields.
var knownAssets = Data.Sprites.Select(s => s.Name.Content)
    .Concat(Data.Sounds.Select(s => s.Name.Content))
    .Concat(Data.GameObjects.Select(s => s.Name.Content))
    .Concat(Data.Rooms.Select(s => s.Name.Content))
    .Concat(Data.Scripts.Select(s => s.Name.Content))
    .Concat(files.Select(f => Path.GetFileNameWithoutExtension(f)).Where(n => n.StartsWith("gml_Script_")).Select(n => n.Substring(11)))
    .ToHashSet(StringComparer.Ordinal);
foreach (string path in files.Concat(Directory.GetFiles(hookDir, "*.gml")))
{
    var codeText = System.Text.RegularExpressions.Regex.Replace(File.ReadAllText(path),
        @"""[^""]*""|'[^']*'|//[^\r\n]*|/\*[\s\S]*?\*/", " ");
    foreach (System.Text.RegularExpressions.Match term in System.Text.RegularExpressions.Regex.Matches(codeText,
        @"\b(?:spr|snd|obj|rm|scr)[A-Z]\w*\b"))
        if (!knownAssets.Contains(term.Value)) throw new Exception($"Unknown asset {term.Value} in {path}");
}
ScriptMessage("Verified asset references in co-op scripts and hooks.");
// variable_global_exists / variable_local_exists crash this runner build ("trying to index a variable which is
// not an array"); the game only calls them from its dev console.
foreach (var f in files.Concat(Directory.GetFiles(hookDir, "*.gml")))
    foreach (var line in File.ReadAllLines(f).Where(l => !l.TrimStart().StartsWith("//")))
        if (line.Contains("variable_global_exists(") || line.Contains("variable_local_exists("))
            throw new Exception(Path.GetFileName(f) + ": do not use variable_*_exists (crashes this runner)");
var group = new CodeImportGroup(Data) { AutoCreateAssets = true };
foreach (var f in files)
{
    var codeName = Path.GetFileNameWithoutExtension(f);
    var body = File.ReadAllText(f);
    if (quietTest && codeName == "gml_Script_scrCoopReadFire")
    {
        body = body.Replace("repeat (steps)", "if (test_auto == 19) { external_call(global.coop_f_log,\"QA received moving bullet steps=\" + string(steps)); }\n    repeat (steps)");
    }
    if (quietTest && codeName == "gml_Object_objCoopNet_Step_1")
    {
        body = body.Replace("keyboard_check(ord(\"R\"))", "(keyboard_check(ord(\"R\")) || (test_auto == 19 && qa_command mod 10000000 == 180002))");
        body = body.Replace("if (global.coop_frozen) { exit; }", "if (global.coop_frozen) { if (test_auto == 19) { scrCoopCampaign(); } exit; }");
        body = body.Replace("scrCoopNetTick();", "scrCoopNetTick();\n    if (test_auto == 19 && qa_command > 0 && floor((qa_command mod 10000000) / 10000) == 12 && !global.coop_wait_restart && qa_tries == 0 && external_call(global.coop_f_wall) - qa_start >= 1900) { scrCoopProbe(12,0,2); }");
        body += "\nif (test_auto == 19 && global.coop_state == 3 && peer_hello) { scrCoopCampaign(); }\n";
    }
    if (quietTest && codeName == "gml_Object_objCoopNet_Create_0")
    {
        body += "\ns = external_call(global.coop_f_cfg, \"qa_cap\"); if (s != \"\") { global.coop_cap = clamp(real(s),15,60); } coop_qa_jitter = external_call(global.coop_f_cfg,\"qa_jitter\") == \"1\";\n";
        body += "\nqa_command = -1; qa_tick = 0; qa_seen = -1; qa_prev = -1; qa_event = 0; qa_room = -1; qa_wait = 0; qa_tries = 0; qa_before_shot = -1;\n";
    }
    group.QueueReplace(codeName, body);
}
var r1 = group.Import();
if (!r1.Successful)
    throw new Exception("Co-op code failed to compile:\n" + r1.PrintAllErrors(false));

// The code entry an object event actually runs. Event bindings, not file names, are the truth:
// this mod has orphaned entries whose names look like live events.
string BoundCode(string objName, string eventName, uint subtype)
{
    var obj = Data.GameObjects.ByName(objName) ?? throw new Exception("no object " + objName);
    var ev = obj.Events[(int)Enum.Parse<EventType>(eventName)].FirstOrDefault(e => e.EventSubtype == subtype)
        ?? throw new Exception($"{objName} has no {eventName}_{subtype} event");
    return ev.Actions[0].CodeId.Name.Content;
}

var hooks = new CodeImportGroup(Data) { ThrowOnNoOpFindReplace = true };
// Capture the original animated mask after the local Draw event has evaluated it.
foreach (var entry in new[] { "gml_Script_scrDrawRasmusMask", "gml_Script_script487", "gml_Script_script525" })
{
    var src = File.ReadAllText(Path.Combine(root,"decompiled","CodeEntries",entry + ".gml"));
    var matches = System.Text.RegularExpressions.Regex.Matches(src,@"draw_sprite_ext\((.+?), (.+?), x \+ maddx \+ 1, y \+ maddy \+ 1,");
    if (matches.Count == 0) throw new Exception("Missing special mask draw in " + entry);
    foreach (System.Text.RegularExpressions.Match m in matches)
        hooks.QueueFindReplace(entry,m.Value,"if (global.coop_active) { global.coop_face_mask = global.maskindex; global.coop_face_time = external_call(global.coop_f_time); global.coop_face = " + m.Groups[1].Value + "; global.coop_face_frame = " + m.Groups[2].Value + "; }\n" + m.Value);
}
// Restoring a spectator is not a new death. Preserve the rest of the original Create event.
hooks.QueueRegexFindReplace(BoundCode("objPlayerDead", "Create", 0),
    @"scrAchievementSet\(""First Time\?""\);[\s\S]*?ini_close\(\);",
    "if (!global.coop_restoring_dead)\n{\n$0\n}");
hooks.QueueAppend("gml_Script_script458", "\nscrCoopInit();\n");  // global_init ends by bootstrapping co-op
// Only the isolated test runner requests this variant. The stock runner goes fullscreen before any GML runs.
if (quietTest)
{
    Data.Options.Info &= ~UndertaleOptions.OptionsFlags.FullScreen;
    Data.GeneralInfo.Info &= ~UndertaleGeneralInfo.InfoFlags.Fullscreen;
    Data.GeneralInfo.DefaultWindowWidth = 848;
    Data.GeneralInfo.DefaultWindowHeight = 480;
    hooks.QueuePrepend(BoundCode("objLanguage", "Create", 0), "audio_master_gain(0);\n");
    hooks.QueueFindReplace(BoundCode("objSplashScreen", "Create", 0), "window_set_fullscreen(true);", "audio_master_gain(0);");
    hooks.QueueReplace("gml_Script_script432", "audio_master_gain(0);");
    ScriptMessage("Quiet test: windowed startup and silent master gain");
}
var hookFiles = Directory.GetFiles(hookDir, "*.gml").OrderBy(f => f).ToArray();
foreach (var f in hookFiles)
{
    var p = Path.GetFileNameWithoutExtension(f).Split('.');
    // "script.<name>.0.<mode>" hooks a script instead of an object event.
    string code = p[0] == "script" ? "gml_Script_" + p[1] : BoundCode(p[0], p[1], uint.Parse(p[2]));
    string text = File.ReadAllText(f);
    switch (p[3])
    {
        case "prepend": hooks.QueuePrepend(code, text); break;
        case "append": hooks.QueueAppend(code, text); break;
        case "replace-level0":
            // The whole "if (level == 0) { repeat (4) { ...draw item... } }" block, up to the line
            // that follows it in the original Step.
            hooks.QueueRegexFindReplace(code,
                @"if \(level == 0\)\r?\n\{\r?\n    repeat \(4\)[\s\S]*?\r?\n\}\r?\n(?=draw_set_blend_mode\(bm_normal\);\r?\ni = 10;)",
                text);
            break;
        case "findreplace":
        case "findreplace-x":
        case "findreplace-y":
            // File: <exact text from the decompiled event>, a line "//@@REPLACE@@", <replacement>.
            var parts = text.Replace("\r\n", "\n").Split(new[] { "\n//@@REPLACE@@\n" }, StringSplitOptions.None);
            if (parts.Length != 2) throw new Exception("findreplace hook needs one //@@REPLACE@@ line: " + f);
            hooks.QueueFindReplace(code, parts[0].TrimEnd('\n'), parts[1].TrimEnd('\n'));
            break;
        default: throw new Exception("unknown hook mode in " + f);
    }
    ScriptMessage($"hook {p[3]} -> {code}");
}
// Use the attacker's mask at impact and attribute only the kills confirmed by the game.
var shots = new[] { "objEnemy","objDogPatrol","objDogPatrolOld","objEHideM16","objFatmanEating",
    "objEnemyPhone","objESubwayStatic","objFatmanShit","objEnemyAmbush","objFatmanTelephone","objEnemyOld",
    "objKnockedOut","objHobo","objPolice","objWaiterStationary","objWaiter" };
foreach (var code in shots.Select(o => BoundCode(o,"Collision",208)).Distinct().Append(BoundCode("objWeaponThrow","Step",0)))
{
    var src = File.ReadAllText(Path.Combine(root,"decompiled","CodeEntries",code + ".gml"));
    var source = code == BoundCode("objWeaponThrow","Step",0) ? "global.my_id" : "other.id";
    if (src.Contains("global.maskindex"))
        hooks.QueueRegexFindReplace(code,@"\bglobal\.maskindex\b","scrCoopShotMask(" + source + ")");
    hooks.QueueFindReplace(code,"global.kills += 1;","global.kills += 1;\nif (global.coop_active && global.coop_role == 1 && ds_map_exists(global.coop_net_ids," + source + ")) { global.coop_guest_delta += 1; }");
}
// Enemy AI retargeting (see ai_retarget.txt and scrCoopTarget).
var aiScripts = File.ReadAllLines(Path.Combine(root, "coop", "patch", "ai_retarget.txt"))
    .Select(l => l.Trim()).Where(l => l.Length > 0 && !l.StartsWith("#")).ToArray();
foreach (var s in aiScripts)
{
    // "@object.Event.subtype" = an object event (resolved through the bindings), otherwise a script name.
    string code;
    if (s.StartsWith("@"))
    {
        var q = s.Substring(1).Split('.');
        code = BoundCode(q[0], q[1], uint.Parse(q[2]));
    }
    else
    {
        code = "gml_Script_" + s;
    }
    // Hooks fail on no-op replacements, so only queue what the original source (decompiled/) contains.
    string src = File.ReadAllText(Path.Combine(root, "decompiled", "CodeEntries", code + ".gml"));
    if (System.Text.RegularExpressions.Regex.IsMatch(src, @"\bobjPlayer\.x\b"))
        hooks.QueueRegexFindReplace(code, @"\bobjPlayer\.x\b", "global.coop_tx");
    if (System.Text.RegularExpressions.Regex.IsMatch(src, @"\bobjPlayer\.y\b"))
        hooks.QueueRegexFindReplace(code, @"\bobjPlayer\.y\b", "global.coop_ty");
    // Safe only because these entries use objPlayer for nothing else (checked, see ai_retarget.txt): enemies
    // keep hunting the partner while the host's player is dead.
    if (src.Contains("instance_exists(objPlayer)"))
        hooks.QueueRegexFindReplace(code, @"\binstance_exists\(objPlayer\)", "scrCoopHasTarget()");
    hooks.QueuePrepend(code, "scrCoopTarget();\n");
}
ScriptMessage($"AI retarget: {aiScripts.Length} scripts");
// Special enemies (see ai_retarget_special.txt).
var special = File.ReadAllLines(Path.Combine(root, "coop", "patch", "ai_retarget_special.txt"))
    .Select(l => l.Trim()).Where(l => l.Length > 0 && !l.StartsWith("#")).ToArray();
const string NotWrite = @"(?!\s*[-+*/]?=(?!=))";  // not followed by an assignment (== / != / <= / >= are reads)
foreach (var line in special)
{
    var parts2 = line.Split(' ');
    var q = parts2[0].Substring(1).Split('.');
    string code = BoundCode(q[0], q[1], uint.Parse(q[2]));
    string src = File.ReadAllText(Path.Combine(root, "decompiled", "CodeEntries", code + ".gml"));
    // Saving a checkpoint must always read the local body, even when the AI is targeting its peer.
    const string NotCheckpoint = @"(?<!global\.checkpointx = )(?<!global\.checkpointy = )(?<!global\.weaponsprite = )(?<!global\.ammoweapon = )";
    string rx = NotCheckpoint + @"\bobjPlayer\.x\b" + NotWrite, ry = NotCheckpoint + @"\bobjPlayer\.y\b" + NotWrite;
    // At 12 px the guard's finish replaces the host body. Only a local approach can commit it.
    if (q[0] == "objBodyguard")
    {
        rx += @"(?!, objPlayer\.y\) < 12)";
        ry += @"(?!\) < 12)";
    }
    if (q[0] == "objPanther")
    {
        // Both reach offsets and the actual contact test belong to the attacking player.
        hooks.QueueFindReplace(code, "with (objPlayer)", "with (global.coop_tinst)");
        hooks.QueueRegexFindReplace(code, @"\bobjPlayer\)(?= \|\| \(place_meeting| && sprite_index != sprPantherHitback)", "global.coop_tinst)");
    }
    // Fields this event writes anywhere stay on the host for reads too (e.g. save/restore of persistent).
    var written = System.Text.RegularExpressions.Regex.Matches(src, @"\bobjPlayer\.([A-Za-z_][A-Za-z0-9_]*)\s*[-+*/]?=(?!=)")
        .Cast<System.Text.RegularExpressions.Match>().Select(m => m.Groups[1].Value).Distinct().ToList();
    string keep = string.Join("", written.Select(w => "|" + w + @"\b"));
    string rf = NotCheckpoint + @"\bobjPlayer\.(?!x\b|y\b" + keep + @")([A-Za-z_][A-Za-z0-9_]*)\b" + NotWrite;
    if (System.Text.RegularExpressions.Regex.IsMatch(src, rx)) hooks.QueueRegexFindReplace(code, rx, "global.coop_tx");
    if (System.Text.RegularExpressions.Regex.IsMatch(src, ry)) hooks.QueueRegexFindReplace(code, ry, "global.coop_ty");
    if (System.Text.RegularExpressions.Regex.IsMatch(src, rf)) hooks.QueueRegexFindReplace(code, rf, "global.coop_tinst.$1");
    if (parts2[1] == "full" && src.Contains("instance_exists(objPlayer)"))
        hooks.QueueRegexFindReplace(code, @"\binstance_exists\(objPlayer\)", "scrCoopHasTarget()");
    var waitForActor = parts2[1] == "keepguards" ?
        "if (global.coop_active && global.coop_role == 1 && !instance_exists(objPlayer) && instance_exists(objPlayerDead)) { speed = 0; exit; }\n" : "";
    if (q[0] == "objBoss2")
    {
        // Only the intro needs the real player for the checkpoint and dialogue.
        // Combat states 3 and 4 can use the live guest while the host spectates.
        waitForActor = "if (global.coop_active && global.coop_role == 1 && !instance_exists(objPlayer) && instance_exists(objPlayerDead) && ((state != 3 && state != 4) || !scrCoopHasTarget())) { speed = 0; exit; }\n";
        hooks.QueueFindReplace(code, "if (!instance_exists(objPlayer))", "if (!scrCoopHasTarget())");
        hooks.QueueFindReplace(code, "scrPlayerDieMelee();", "scrPlayerDieMelee();\n        if (global.coop_active && scrCoopPartnerAlive()) { speed = 0; exit; }");
        hooks.QueuePrepend(code,"if (global.coop_active && (sprite_index == sprBoss2AttackCleaver || sprite_index == sprBikerAttackCleaver2)) { scrCoopMeleePuppet(6); }\n");
    }
    hooks.QueuePrepend(code, waitForActor + "scrCoopTarget();\n");
}
ScriptMessage($"AI retarget (special): {special.Length} events");

var r2 = hooks.Import();
if (!r2.Successful)
    throw new Exception("Hooks failed to compile:\n" + r2.PrintAllErrors(false));

// This runner build (GMS 1.0.0.1763) crashes on var locals used inside with() ("trying to index a variable
// which is not an array"); the game's own code never does it. Refuse to build co-op code that does.
foreach (var f in files)
{
    var code = Data.Code.ByName(Path.GetFileNameWithoutExtension(f));
    int depth = 0;
    foreach (var l in code.Disassemble(Data.Variables, Data.CodeLocals?.For(code)).Split('\n').Select(s => s.Trim()))
    {
        if (l.StartsWith("pushenv")) depth++;
        else if (l.StartsWith("popenv")) depth = Math.Max(0, depth - 1);
        else if (depth > 0 && l.Contains("local.") && !l.Contains("local.arguments"))
            throw new Exception($"{code.Name.Content}: var local used inside with(): {l}");
    }
}

// Report what was created.
ScriptMessage($"Imported {files.Length} co-op code files and {hookFiles.Length + 1} hooks.");
foreach (var s in files.Select(Path.GetFileNameWithoutExtension).Where(n => n.StartsWith("gml_Script_")))
    ScriptMessage("script " + s.Substring(11) + ": " + (Data.Scripts.ByName(s.Substring(11)) != null));
net = Data.GameObjects.ByName("objCoopNet");
for (int t = 0; t < net.Events.Count; t++)
    foreach (var e in net.Events[t])
        ScriptMessage($"objCoopNet {(EventType)t}_{e.EventSubtype} -> {e.Actions.FirstOrDefault()?.CodeId?.Name?.Content}");
ScriptMessage($"objCoopNet persistent={net.Persistent} visible={net.Visible} depth={net.Depth}");

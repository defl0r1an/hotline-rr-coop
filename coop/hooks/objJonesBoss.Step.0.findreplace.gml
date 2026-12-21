if (place_meeting(x + lengthdir_x(8, image_angle), y + lengthdir_y(8, image_angle), objPlayer) && sprite_index == sprJonesSprintChainsaw)
//@@REPLACE@@
if (sprite_index == sprJonesSprintChainsaw && global.coop_active) { scrCoopMeleePuppet(8); }
if (place_meeting(x + lengthdir_x(8, image_angle), y + lengthdir_y(8, image_angle), objPlayer) && sprite_index == sprJonesSprintChainsaw)

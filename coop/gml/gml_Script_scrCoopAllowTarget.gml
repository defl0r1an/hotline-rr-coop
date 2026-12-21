if (!global.coop_active) { return 1; }
if (global.coop_role == 1) { return id != global.coop_claim; }
return global.coop_grant == noone || global.coop_grant == id;

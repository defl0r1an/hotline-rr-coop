if ((instance_number(objEnemy) + instance_number(objKnockedOut)) == 0 && instance_exists(objPlayer))
//@@REPLACE@@
if (!(global.coop_role == 2 && global.coop_client_floor) && (instance_number(objEnemy) + instance_number(objKnockedOut)) == 0 && instance_exists(objPlayer))

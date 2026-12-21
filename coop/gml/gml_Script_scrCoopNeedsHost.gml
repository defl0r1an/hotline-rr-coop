// Certain cutscenes move the host body. Let the survivor retry these encounters explicitly.
if (global.coop_role != 1 || !global.coop_active || instance_exists(objPlayer) || !instance_exists(objPlayerDead)) { return 0; }
if (!instance_exists(objEffector) || objEffector.next || objEffector.fade || global.coop_restart_sent == global.coop_epoch) { return 0; }
if (instance_exists(objEffectorHouse) && room != rmAlley && room != rmHouse1Downstairs && room != rmSecretSewer && room != rmPhoneHomUpstairs && room != rmMansionMainHall && room != rmOfficeEntrance) { return 0; }
if (instance_exists(objBoss2) && (objBoss2.state == 3 || objBoss2.state == 4)) { return 0; }
return instance_exists(objBoss) || instance_exists(objPlayerBoss) || instance_exists(objBoss1Down) || instance_exists(objBoss2Crawl) || instance_exists(objBoss3) || instance_exists(objBoss3Kneel) || instance_exists(objBodyguardCrawl) || instance_exists(objJonesEnemyCrawl) || instance_exists(objJonesKnocked) || instance_exists(objChief) || instance_exists(objWaiter) || instance_exists(objWaiterStationary) || instance_exists(objPrisoner);

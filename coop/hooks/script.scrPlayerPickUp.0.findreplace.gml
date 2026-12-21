with (objWeapon)
{
    maxammo = scrGunIndexGetMaxAmmo();
    if (global.test == 0)
//@@REPLACE@@
if (scrCoopRequestAction(1)) { exit; }
with (objWeapon)
{
    maxammo = scrGunIndexGetMaxAmmo();
    if (global.test == 0 && scrCoopAllowTarget())

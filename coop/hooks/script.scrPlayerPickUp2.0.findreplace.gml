with (objWeapon)
{
    maxammo = scrGunIndexGetMaxAmmo();
    if (global.test == 0)
//@@REPLACE@@
with (objWeapon)
{
    maxammo = scrGunIndexGetMaxAmmo();
    if (global.test == 0 && scrCoopAllowTarget())

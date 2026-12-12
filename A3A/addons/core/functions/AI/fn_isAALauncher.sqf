/*
Maintainer: Shoter
    Tells whether a launcher class is an anti-air launcher, meaning its missile can lock on aircraft
    (ammo airLock == 2). Same test as the "AA" category in A3A_fnc_equipmentClassToCategories.
    Results are cached per class, on the machine that asked.

Arguments:
    <STRING> Launcher class name, "" for no launcher

Return Value:
    <BOOL> True if the class is an anti-air launcher

Scope: Any
Environment: Any
Public: Yes

Example:
    if (secondaryWeapon _unit call A3A_fnc_isAALauncher) then { ... };
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_class", "", [""]]];
if (_class == "") exitWith { false };

if (isNil "A3A_AALauncherCache") then { A3A_AALauncherCache = createHashMap };
private _cached = A3A_AALauncherCache get _class;
if (!isNil "_cached") exitWith { _cached };

private _config = configFile >> "CfgWeapons" >> _class;
private _magazines = getArray (_config >> "magazines");
private _isAA = false;
if (_magazines isNotEqualTo []) then {
    private _mainMag = _magazines # 0;
    // CBA disposables carry a fake magazine, the real one is in the CBA lookup table
    if (_mainMag == "CBA_fakeLauncherMagazine" and !isNil "cba_disposable_normalLaunchers" and {cba_disposable_normalLaunchers isEqualType createHashMap}) then {
        private _real = cba_disposable_normalLaunchers get _class;            // format is [realLauncher, magazine]
        if (!isNil "_real") then { _mainMag = _real # 1 };
    };
    private _ammo = getText (configFile >> "CfgMagazines" >> _mainMag >> "ammo");
    _isAA = getNumber (configFile >> "CfgAmmo" >> _ammo >> "airLock") == 2;
};

A3A_AALauncherCache set [_class, _isAA];
_isAA

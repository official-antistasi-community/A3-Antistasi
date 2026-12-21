/*
Maintainer: Shoter
    Gives a soldier the magazines bought by A3A_fnc_hcSquadRearm. Runs where the soldier is local.
    For every magazine type the spare magazines are replaced by full ones (plus one partly filled when the
    rounds do not divide evenly), so that the soldier ends up with the given number of rounds in total.
    Magazines loaded in his weapons stay as they are and count towards that total.

Arguments:
    <OBJECT> Soldier
    <ARRAY> [[magazine class, rounds he should have in total], ...]

Return Value:
    Nothing

Scope: Machine where the soldier is local
Environment: Unscheduled
Public: No
Dependencies: None

Example:
    [_unit, [["30Rnd_65x39_caseless_mag", 210]]] remoteExecCall ["A3A_fnc_rearmUnitApply", _unit];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_unit", objNull, [objNull]], ["_targets", [], [[]]]];
if (!alive _unit or {!local _unit}) exitWith {};

private _carried = magazinesAmmoFull _unit;
{
    _x params ["_mag", "_total"];
    private _loaded = 0;
    { if (_x # 0 == _mag and {_x # 2}) then { _loaded = _loaded + (_x # 1) } } forEach _carried;

    private _spare = _total - _loaded;
    if (_spare <= 0) then { continue };
    private _perMag = getNumber (configFile >> "CfgMagazines" >> _mag >> "count") max 1;

    // removeMagazines takes the spare magazines only, the loaded ones stay in the weapons
    _unit removeMagazines _mag;
    private _full = floor (_spare / _perMag);
    if (_full > 0) then { _unit addMagazines [_mag, _full] };
    private _rest = _spare % _perMag;
    if (_rest > 0) then { _unit addMagazine [_mag, _rest] };
} forEach _targets;

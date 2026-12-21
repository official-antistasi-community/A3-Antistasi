/*
Maintainer: Shoter
    Works out what a rearm of a High Command squad from the faction munitions reserve would buy and cost.
    Used by the Rearm button of the squad view on the Commander tab for the price in the confirmation, and by
    A3A_fnc_hcSquadRearm on the server to do the rearm.

    Only soldiers and vehicles within A3A_HQ_SERVICE_RANGE (100 m) of the HQ are counted.
    Soldiers: every magazine type is filled back up to the rounds the soldier was recruited with
    ("A3A_rearmLoadout", stored by A3A_fnc_FIAinit), and at least to full magazines for what he carries now.
    Magazines that fit none of his current weapons are left out.
    Vehicles: the squad's own vehicle (A3A_fnc_addSquadVeh) and every vehicle or static its soldiers sit in,
    topped up to their default turret magazines. Pylons are left as they are, like A3A_fnc_garageServiceVehicle.
    A round costs its rearm point price: A3A_GUI_fnc_calculateItemPrice of the magazine x A3A_REARM_PRICE_MUL
    divided by the rounds in it, the same price as at an ammo truck.

Arguments:
    <GROUP> High Command squad

Return Value:
    <ARRAY> [
        <ARRAY> soldiers that need ammunition: [unit, [[magazine, rounds he has, rounds missing, price per round], ...]],
        <SCALAR> munitions for all soldiers (not rounded),
        <ARRAY<OBJECT>> vehicles that need ammunition,
        <SCALAR> munitions for all vehicles (not rounded)
    ]

Scope: Any
Environment: Any
Public: No
Dependencies: respawnTeamPlayer, HR_GRG_fnc_getDefaultMags, A3A_GUI_fnc_calculateItemPrice

Example:
    ([_group] call A3A_fnc_hcSquadRearmPlan) params ["_infantry", "_infantryCost", "_vehicles", "_vehicleCost"];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_group", grpNull, [grpNull]]];
if (isNull _group) exitWith { [[], 0, [], 0] };

private _hqPos = getMarkerPos respawnTeamPlayer;
private _cfgMagazines = configFile >> "CfgMagazines";

// ---- Soldiers
private _infantry = [];
private _infantryCost = 0;
{
    private _unit = _x;

    // What he carries now, loaded magazines included: magazine -> [rounds, magazines]
    private _current = createHashMap;
    {
        _x params ["_mag", "_rounds"];
        private _val = _current getOrDefault [_mag, [0, 0], true];
        _val set [0, (_val # 0) + _rounds];
        _val set [1, (_val # 1) + 1];
    } forEach magazinesAmmoFull _unit;

    // Target: the rounds he was recruited with, and no less than full magazines for what he carries
    private _target = +(_unit getVariable ["A3A_rearmLoadout", createHashMap]);
    {
        private _perMag = getNumber (_cfgMagazines >> _x >> "count") max 1;
        _target set [_x, (_target getOrDefault [_x, 0]) max ((_y # 1) * _perMag)];
    } forEach _current;

    // Magazines for a weapon he no longer has are not bought. Throw and Put cover grenades and charges
    private _usable = [];
    {
        if (_x != "") then { _usable append ((compatibleMagazines _x) apply { toLower _x }) };
    } forEach [primaryWeapon _unit, handgunWeapon _unit, secondaryWeapon _unit, "Throw", "Put"];

    private _mags = [];
    {
        if !(toLower _x in _usable) then { continue };
        private _have = (_current getOrDefault [_x, [0, 0]]) # 0;
        private _missing = _y - _have;
        if (_missing <= 0) then { continue };
        private _perMag = getNumber (_cfgMagazines >> _x >> "count") max 1;
        // The item price is for a whole magazine
        private _price = ([_x, "mag"] call A3A_GUI_fnc_calculateItemPrice) * A3A_REARM_PRICE_MUL / _perMag;
        _mags pushBack [_x, _have, _missing, _price];
        _infantryCost = _infantryCost + _missing * _price;
    } forEach _target;

    if (_mags isNotEqualTo []) then { _infantry pushBack [_unit, _mags] };
} forEach ((units _group) select { alive _x and {_x distance2D _hqPos <= A3A_HQ_SERVICE_RANGE} });

// ---- Vehicles
private _candidates = vehicles select { (_x getVariable ["owner", objNull]) isEqualTo _group };
{
    if (!isNull objectParent _x) then { _candidates pushBackUnique (objectParent _x) };
} forEach units _group;

private _blacklistMags = ["FakeWeapon", "FakeMagazine"];
private _vehicles = [];
private _vehicleCost = 0;
{
    private _veh = _x;
    if (!alive _veh or {_veh distance2D _hqPos > A3A_HQ_SERVICE_RANGE}) then { continue };

    // Default loadout combined per magazine type and turret: key -> [missing rounds, price per round]
    private _slots = createHashMap;
    {
        _x params ["_mag", "_turret", "_rounds"];
        if (_mag in _blacklistMags) then { continue };
        private _val = _slots getOrDefault [toLower _mag + str _turret, [0, -1], true];
        _val set [0, (_val # 0) + _rounds];
        if (_val # 1 < 0) then {
            private _perMag = getNumber (_cfgMagazines >> _mag >> "count") max 1;
            _val set [1, ([_mag, "mag"] call A3A_GUI_fnc_calculateItemPrice) * A3A_REARM_PRICE_MUL / _perMag];
        };
    } forEach ([typeOf _veh] call HR_GRG_fnc_getDefaultMags);
    {
        _x params ["_mag", "_turret", "_rounds"];
        private _key = toLower _mag + str _turret;
        if (_key in _slots) then { private _val = _slots get _key; _val set [0, (_val # 0) - _rounds] };
    } forEach magazinesAllTurrets _veh;

    private _cost = 0;
    { if (_y # 0 > 0) then { _cost = _cost + (_y # 0) * (_y # 1) } } forEach _slots;
    if (_cost > 0) then {
        _vehicles pushBack _veh;
        _vehicleCost = _vehicleCost + _cost;
    };
} forEach _candidates;

[_infantry, _infantryCost, _vehicles, _vehicleCost]

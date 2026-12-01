/*
Maintainer: Shoter
    Loads the site upgrade save keys. Called from A3A_fnc_loadStat after the garrisons and sides are loaded.
    Markers that no longer exist (map template changed) and levels out of range are skipped.
    Enemy-held sites keep their level, unlike town upgrades.
    Version 1 saves also hold the positions of the old level 3, 5 and 7 buildings: those are dropped, sites no longer get buildings.
    Upgrade trucks that were on their way (version 2) start again from HQ once the server init is done, without a new charge.
    Site kit crates of old saves ("siteKits") are not created any more, their price paid goes back to the faction money.
    A save without these keys never calls this, every site then stays at level 0.

Arguments:
    <STRING> Save key, "siteUpgrades", "siteKits" or "factoryBuilds"
    <ARRAY> Saved value, see A3A_fnc_siteUpgradeSaveData

Return Value:
    <nil>

Scope: Server
Environment: Unscheduled
Public: No
Dependencies: A3A_fnc_siteType, A3A_fnc_siteLevelSet, A3A_fnc_siteTruckRun, A3A_fnc_resourcesFIA, A3A_siteUpgradeTrucks

Example:
    ["siteUpgrades", _varValue] call A3A_fnc_siteUpgradeLoad;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server") };
params [["_varName", "", [""]], ["_varValue", [], [[]]]];

if (_varName == "siteUpgrades") exitWith {
    _varValue params [["_version", 0, [0]], ["_levels", [], [[]]], ["_trucks", [], [[]]]];
    if !(_version in [1, 2]) exitWith { Error_1("Unknown site upgrade save version %1, site levels not loaded", _version) };
    if (_version == 1) then { _trucks = [] };          // building positions, not loaded

    {
        _x params [["_marker", "", [""]], ["_level", 0, [0]]];
        if ([_marker] call A3A_fnc_siteType == "" or {_level < 0} or {_level > A3A_siteUpgradeMaxLevel}) then { Error_2("Skipping saved site level %1 for %2", _level, _marker); continue };
        [_marker, _level, false] call A3A_fnc_siteLevelSet;
    } forEach _levels;
    publicVariable "A3A_siteLevels";

    // Trucks on their way: registered now so nobody orders the same site again, sent once the server is up
    private _resumed = [];
    {
        _x params [["_marker", "", [""]], ["_level", 0, [0]], ["_price", 0, [0]]];
        if ([_marker] call A3A_fnc_siteType == "" or {_level != ([_marker, false] call A3A_fnc_siteLevel) + 1}) then { Error_2("Skipping saved site upgrade truck %1 for %2", _level, _marker); continue };
        A3A_siteUpgradeTrucks set [_marker, [_level, _price, objNull]];
        _resumed pushBack [_marker, _level, _price];
    } forEach _trucks;
    publicVariable "A3A_siteUpgradeTrucks";
    if (_resumed isNotEqualTo []) then {
        _resumed spawn {
            waitUntil { sleep 1; !isNil "serverInitDone" };
            { _x spawn A3A_fnc_siteTruckRun; sleep 5 } forEach _this;
        };
    };

    { [_x] call A3A_fnc_mrkUpdate } forEach keys A3A_siteLevels;
    Info_2("Site upgrade levels loaded: %1, trucks sent again: %2", A3A_siteLevels, _resumed);
};

if (_varName == "siteKits") exitWith {
    private _refund = 0;
    {
        _x params ["_level", "_marker", ["_paid", 0]];
        if (_paid isEqualType 0) then { _refund = _refund + (0 max _paid) };
    } forEach _varValue;
    if (_refund > 0) then {
        [0, _refund, true] call A3A_fnc_resourcesFIA;
        Info_2("Refunded %1 for %2 site kit crates of an old save", _refund, count _varValue);
    };
};

if (_varName == "factoryBuilds") exitWith {
    _varValue params [["_version", 0, [0]], ["_builds", [], [[]]], ["_queue", [], [[]]]];
    if (_version != 1) exitWith { Error_1("Unknown factory build save version %1, builds not loaded", _version) };
    {
        _x params [["_marker", "", [""]], ["_class", "", [""]], ["_ticksLeft", 1, [0]], ["_ticksTotal", 1, [0]]];
        // A build at a factory the rebels no longer hold was lost with it
        if !(_marker in factories) then { continue };
        if (sidesX getVariable [_marker, sideUnknown] != teamPlayer or {!isClass (configFile >> "CfgVehicles" >> _class)}) then {
            Info_2("Dropping saved factory build %1 at %2", _class, _marker); continue
        };
        A3A_factoryBuilds set [_marker, [_class, _ticksLeft max 1, _ticksTotal max 1]];
    } forEach _builds;
    publicVariable "A3A_factoryBuilds";
    A3A_factoryDeliveryQueue = _queue select { _x isEqualType "" and {isClass (configFile >> "CfgVehicles" >> _x)} };
    Info_2("Factory builds loaded: %1, waiting for the garage: %2", A3A_factoryBuilds, A3A_factoryDeliveryQueue);
};

Error_1("Unknown site upgrade save key %1", _varName);

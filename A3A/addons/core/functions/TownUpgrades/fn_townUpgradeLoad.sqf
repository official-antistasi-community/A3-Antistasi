/*
Maintainer: Shoter
    Loads the town upgrade keys of a save. Called from A3A_fnc_loadStat.

    "cityInvest": upgrades installed per town. Saves written before 2026-12 hold a building position per upgrade:
    the town keeps the upgrade, the building is not created again. Entries that no longer make sense (map change,
    town lost or destroyed) are skipped.
    "townKits": kit crates of old saves are not created any more, their price paid goes back to the faction money.
    "townTrucks": upgrade trucks that were on their way, a new truck leaves HQ for each once the server is up.

Arguments:
    <STRING> Save key, "cityInvest", "townKits" or "townTrucks"
    <ANY> Saved value

Return Value:
    <nil>

Scope: Server
Environment: Any, runs while the save is loading
Public: No
Dependencies: A3A_fnc_townUpgradeMigrate, A3A_fnc_townUpgradeSet, A3A_fnc_townUpgradeRefusal, A3A_fnc_siteTruckRun

Example:
    ["cityInvest", _varValue] call A3A_fnc_townUpgradeLoad;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server") };
params [["_varName", "", [""]], ["_varValue", []]];

if (_varName == "cityInvest") exitWith {
    if !(_varValue isEqualType createHashMap) exitWith { Error_1("Saved town upgrades are not a hashmap: %1", _varValue) };
    _varValue = ["cityInvest", _varValue] call A3A_fnc_townUpgradeMigrate;      // pre 2026-11 saves: six upgrades merged into three
    private _militiaTowns = [];
    {
        private _city = _x;
        {
            // _y is 1, or the building position of an older save: not needed either way
            if !(_city in citiesX and {_x in A3A_townUpgradeHM} and {sidesX getVariable [_city, sideUnknown] == teamPlayer} and {!(_city in destroyedSites)}) then {
                Error_2("Skipping saved town upgrade %1 in %2", _x, _city);
                continue;
            };
            [_city, _x, false] call A3A_fnc_townUpgradeSet;
            if (_x == "militia") then { _militiaTowns pushBack _city };
        } forEach _y;
    } forEach _varValue;
    publicVariable "A3A_cityInvest";
    { [_x] call A3A_fnc_mrkUpdate } forEach _militiaTowns;
    Info_1("Town upgrades loaded: %1", A3A_cityInvest);
};

if (_varName == "townKits") exitWith {
    if !(_varValue isEqualType []) exitWith {};
    private _refund = 0;
    {
        if !(_x isEqualType []) then { continue };
        _x params ["", "", ["_paid", 0]];
        if (_paid isEqualType 0) then { _refund = _refund + (0 max _paid) };
    } forEach _varValue;
    if (_refund > 0) then {
        [0, _refund, true] call A3A_fnc_resourcesFIA;
        Info_2("Refunded %1 for %2 town kit crates of an old save", _refund, count _varValue);
    };
};

if (_varName == "townTrucks") exitWith {
    if !(_varValue isEqualType []) exitWith {};
    // Registered now so nobody orders the same upgrade again, sent once the server is up
    private _resumed = [];
    {
        if !(_x isEqualType []) then { continue };
        _x params [["_city", "", [""]], ["_id", "", [""]], ["_price", 0, [0]]];
        if ([_city, _id, false] call A3A_fnc_townUpgradeRefusal != "" or {(_city + "|" + _id) in A3A_townUpgradeTrucks}) then { Error_2("Skipping saved town upgrade truck %1 for %2", _id, _city); continue };
        A3A_townUpgradeTrucks set [_city + "|" + _id, [_price, objNull]];
        _resumed pushBack [_city, 0, _price, _id];
    } forEach _varValue;
    publicVariable "A3A_townUpgradeTrucks";
    if (_resumed isNotEqualTo []) then {
        _resumed spawn {
            waitUntil { sleep 1; !isNil "serverInitDone" };
            { _x spawn A3A_fnc_siteTruckRun; sleep 5 } forEach _this;
        };
    };
    Info_1("Town upgrade trucks sent again: %1", _resumed);
};

Error_1("Unknown town upgrade save key %1", _varName);

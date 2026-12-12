/*
Maintainer: Shoter
    Gives a town an upgrade: registers it in A3A_cityInvest (broadcast). There is no building, marker or action.
    Does no permission or payment checks, player orders go through A3A_fnc_townUpgradeOrder and its upgrade truck.
    Removal goes through A3A_fnc_townUpgradeRemove.

Arguments:
    <STRING> City marker name
    <STRING> Upgrade id, key of A3A_townUpgradeHM
    <BOOL> Broadcast A3A_cityInvest and refresh the town marker, false while a save is loading [DEFAULT = true]

Return Value:
    <BOOL> True when the town got the upgrade

Scope: Server
Environment: Unscheduled
Public: No
Dependencies:
    <HASHMAP> A3A_townUpgradeHM, A3A_cityInvest

Example:
    ["Kavala", "clinic"] call A3A_fnc_townUpgradeSet;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); false };
params [["_city", "", [""]], ["_id", "", [""]], ["_broadcast", true, [true]]];

if !(_id in A3A_townUpgradeHM) exitWith { Error_1("Unknown town upgrade %1", _id); false };
if !(_city in citiesX) exitWith { Error_1("Town upgrade for %1, which is not a town", _city); false };
if ([_city, _id] call A3A_fnc_townUpgradeHas) exitWith { Error_2("Town %1 already has a %2", _city, _id); false };

// Published so clients can read it (Towns tab, Site Upgrades tab, garrison limit, fast travel)
private _cityUpgrades = A3A_cityInvest getOrDefault [_city, createHashMap];
_cityUpgrades set [_id, 1];          // a number, the save holds no booleans
A3A_cityInvest set [_city, _cityUpgrades];

if (_broadcast) then {
    publicVariable "A3A_cityInvest";
    // The garrison limit is part of the town marker text
    if (_id == "militia") then { [_city] call A3A_fnc_mrkUpdate };
};

Info_2("Town upgrade %1 set in %2", _id, _city);
true;

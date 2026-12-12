/*
Maintainer: Shoter
    Why a town upgrade cannot be ordered for a town, "" when it can. Shared by the Site Upgrades tab, the order
    and the upgrade truck when it is done. Does not check the player, the money or the HR.

Arguments:
    <STRING> City marker name
    <STRING> Upgrade id, key of A3A_townUpgradeHM
    <BOOL> Refuse while a truck with this upgrade is on its way to the town [DEFAULT = true]

Return Value:
    <STRING> Localised reason, "" when the upgrade can be ordered

Scope: Any
Environment: Any
Public: No
Dependencies:
    <HASHMAP> A3A_townUpgradeHM, A3A_cityInvest, A3A_townUpgradeTrucks

Example:
    if (["Kavala", "clinic"] call A3A_fnc_townUpgradeRefusal == "") then { ... };
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_city", "", [""]], ["_id", "", [""]], ["_checkTransit", true, [true]]];

if (isNil "A3A_townUpgradeHM" or {!(_id in A3A_townUpgradeHM)} or {!(_city in citiesX)}) exitWith { localize "STR_A3A_fn_townUpgrades_unknown" };
private _name = localize format ["STR_A3A_fn_townUpgrades_name_%1", _id];

call {
    if (sidesX getVariable [_city, sideUnknown] != teamPlayer or {_city in destroyedSites}) exitWith { format [localize "STR_A3A_fn_townUpgrades_townNotRebel", _city] };
    if ([_city, _id] call A3A_fnc_townUpgradeHas) exitWith { format [localize "STR_A3A_fn_townUpgrades_alreadyInstalled", _city, _name] };
    if (_checkTransit and {(_city + "|" + _id) in A3A_townUpgradeTrucks}) exitWith { format [localize "STR_A3A_fn_townUpgrades_truckInTransit", _city, _name] };
    "";
};

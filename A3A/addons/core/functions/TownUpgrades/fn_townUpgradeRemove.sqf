/*
Maintainer: Shoter
    Removes a town upgrade from the registry (broadcast).
    This is the only removal path, sabotage and town loss both end here.
    Notifies the rebels unless the reason is "silent".

Arguments:
    <STRING> City marker name
    <STRING> Upgrade id
    <STRING> Reason, used for the notification key STR_A3A_fn_townUpgrades_lost_<reason>: "sabotage" or "silent" [DEFAULT = "sabotage"]

Return Value:
    <BOOL> True when something was removed

Scope: Server
Environment: Unscheduled
Public: No
Dependencies:
    <HASHMAP> A3A_cityInvest

Example:
    ["Kavala", "clinic", "sabotage"] call A3A_fnc_townUpgradeRemove;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); false };
params [["_city", "", [""]], ["_id", "", [""]], ["_reason", "sabotage", [""]]];

private _cityUpgrades = A3A_cityInvest getOrDefault [_city, createHashMap];
if !(_id in _cityUpgrades) exitWith { false };

_cityUpgrades deleteAt _id;
if (count _cityUpgrades == 0) then { A3A_cityInvest deleteAt _city } else { A3A_cityInvest set [_city, _cityUpgrades] };
publicVariable "A3A_cityInvest";

if (_id == "militia") then { [_city] call A3A_fnc_mrkUpdate };

if (_reason != "silent") then {
    private _name = localize format ["STR_A3A_fn_townUpgrades_name_%1", _id];
    [localize "STR_A3A_fn_townUpgrades_title", format [localize ("STR_A3A_fn_townUpgrades_lost_" + _reason), _name, _city]] remoteExec ["A3A_fnc_customHint", teamPlayer];
};

Info_3("Town upgrade %1 in %2 removed (%3)", _id, _city, _reason);
true;

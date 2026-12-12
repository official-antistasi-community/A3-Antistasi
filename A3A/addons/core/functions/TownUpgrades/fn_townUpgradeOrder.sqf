/*
Maintainer: Shoter
    Server side of ordering a town upgrade from the Site Upgrades tab of the Battle Menu.
    Charges the upgrade's price and A3A_siteUpgradeTruckHR HR, nothing of it comes back once the truck is on its way,
    then sends an AI upgrade truck from HQ to the town (A3A_fnc_siteTruckRun). One truck per town and upgrade at a time,
    trucks with different upgrades may drive to the same town together.

Arguments:
    <STRING> City marker name
    <STRING> Upgrade id, key of A3A_townUpgradeHM
    <OBJECT> Player who ordered, gets the feedback

Return Value:
    <BOOL> True when the truck was sent

Scope: Server
Environment: Unscheduled, called with remoteExecCall from the Site Upgrades tab
Public: No
Dependencies: A3A_fnc_upgradeKitAllowed, A3A_fnc_townUpgradeRefusal, A3A_fnc_townUpgradePrice, A3A_fnc_siteTruckRun, A3A_townUpgradeTrucks

Example:
    ["Kavala", "clinic", player] remoteExecCall ["A3A_fnc_townUpgradeOrder", 2];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); false };
params [["_city", "", [""]], ["_id", "", [""]], ["_player", objNull, [objNull]]];
if (isNull _player) exitWith { false };

private _titleStr = localize "STR_A3A_fn_townUpgrades_title";
private _fnc_fail = {
    params ["_text"];
    [_titleStr, _text] remoteExecCall ["A3A_fnc_customHint", _player];
    Info_4("Town upgrade order of %1 for %2 by %3 refused: %4", _id, _city, name _player, _text);
    false;
};

if !([_player] call A3A_fnc_upgradeKitAllowed) exitWith { [localize "STR_A3A_fn_upgradeKits_membersOnly"] call _fnc_fail };
private _refusal = [_city, _id] call A3A_fnc_townUpgradeRefusal;
if (_refusal != "") exitWith { [_refusal] call _fnc_fail };

private _price = [_id, _city] call A3A_fnc_townUpgradePrice;
if (server getVariable ["resourcesFIA", 0] < _price) exitWith { [format [localize "STR_A3A_fn_upgradeKits_noMoney", _price]] call _fnc_fail };
if (server getVariable ["hr", 0] < A3A_siteUpgradeTruckHR) exitWith { [format [localize "STR_A3A_fn_siteUpgrades_noHR", A3A_siteUpgradeTruckHR]] call _fnc_fail };

[-A3A_siteUpgradeTruckHR, -_price, true] call A3A_fnc_resourcesFIA;

// Registered before the truck exists, so a second order of the same upgrade is refused right away
A3A_townUpgradeTrucks set [_city + "|" + _id, [_price, objNull]];
publicVariable "A3A_townUpgradeTrucks";
[_city, 0, _price, _id] spawn A3A_fnc_siteTruckRun;

private _name = localize format ["STR_A3A_fn_townUpgrades_name_%1", _id];
[_titleStr, format [localize "STR_A3A_fn_townUpgrades_truckSent", _name, _city, name _player, _price, A3A_siteUpgradeTruckHR]] remoteExecCall ["A3A_fnc_customHint", [teamPlayer, civilian]];
Info_4("Town upgrade truck with %1 for %2 ordered by %3 for %4", _id, _city, name _player, _price);
true;

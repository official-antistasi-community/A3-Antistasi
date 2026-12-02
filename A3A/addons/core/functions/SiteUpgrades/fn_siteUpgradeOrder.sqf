/*
Maintainer: Shoter
    Server side of ordering a site upgrade from the Sites tab of the Battle Menu.
    Charges the level's price and A3A_siteUpgradeTruckHR HR, nothing of it comes back once the truck is on its way,
    then sends an AI upgrade truck from HQ to the site (A3A_fnc_siteTruckRun). One truck per site at a time.

Arguments:
    <STRING> Site marker
    <SCALAR> Level ordered, the site's next level
    <OBJECT> Player who ordered, gets the feedback

Return Value:
    <BOOL> True when the truck was sent

Scope: Server
Environment: Unscheduled, called with remoteExecCall from the Sites tab
Public: No
Dependencies: A3A_fnc_upgradeKitAllowed, A3A_fnc_siteUpgradeRefusal, A3A_fnc_siteUpgradePrice, A3A_fnc_siteTruckRun, A3A_siteUpgradeTrucks

Example:
    [_marker, _level, player] remoteExecCall ["A3A_fnc_siteUpgradeOrder", 2];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); false };
params [["_marker", "", [""]], ["_level", 0, [0]], ["_player", objNull, [objNull]]];
if (isNull _player) exitWith { false };

private _titleStr = localize "STR_A3A_fn_siteUpgrades_title";
private _fnc_fail = {
    params ["_text"];
    [_titleStr, _text] remoteExecCall ["A3A_fnc_customHint", _player];
    Info_4("Site upgrade order of level %1 for %2 by %3 refused: %4", _level, _marker, name _player, _text);
    false;
};

if !([_player] call A3A_fnc_upgradeKitAllowed) exitWith { [localize "STR_A3A_fn_upgradeKits_membersOnly"] call _fnc_fail };
private _refusal = [_marker, _level] call A3A_fnc_siteUpgradeRefusal;
if (_refusal != "") exitWith { [_refusal] call _fnc_fail };

private _price = [_marker, _level] call A3A_fnc_siteUpgradePrice;
if (server getVariable ["resourcesFIA", 0] < _price) exitWith { [format [localize "STR_A3A_fn_upgradeKits_noMoney", _price]] call _fnc_fail };
if (server getVariable ["hr", 0] < A3A_siteUpgradeTruckHR) exitWith { [format [localize "STR_A3A_fn_siteUpgrades_noHR", A3A_siteUpgradeTruckHR]] call _fnc_fail };

[-A3A_siteUpgradeTruckHR, -_price, true] call A3A_fnc_resourcesFIA;

// Registered before the truck exists, so a second order for the site is refused right away
A3A_siteUpgradeTrucks set [_marker, [_level, _price, objNull]];
publicVariable "A3A_siteUpgradeTrucks";
[_marker, _level, _price] spawn A3A_fnc_siteTruckRun;

private _siteName = [_marker] call A3A_fnc_siteName;
[_titleStr, format [localize "STR_A3A_fn_siteUpgrades_truckSent", _level, _siteName, name _player, _price, A3A_siteUpgradeTruckHR]] remoteExecCall ["A3A_fnc_customHint", [teamPlayer, civilian]];
Info_4("Site upgrade truck for level %1 of %2 ordered by %3 for %4", _level, _marker, name _player, _price);
true;

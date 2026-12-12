/*
Maintainer: Shoter
    Sabotage loop for a town under an invader punishment attack. Spawned by invaderPunish and terminated with it.
    Every 15 s the town centre is checked: an attacker within A3A_townUpgradeSabotageRaiderDist and no rebel within
    A3A_townUpgradeSabotageRebelDist adds exposure, A3A_townUpgradeSabotageTime seconds of exposure destroy one random
    upgrade of the town. The count then starts again for the next upgrade.
    Deterministic, the upgrades have no building the AI could attack.

Arguments:
    <STRING> City marker name
    <ARRAY<OBJECT>> Attacking soldiers

Return Value:
    <nil>

Scope: Server
Environment: Scheduled
Public: No
Dependencies:
    <HASHMAP> A3A_cityInvest

Example:
    private _handle = [_mrkDest, _soldiers] spawn A3A_fnc_townUpgradeSabotage;
    terminate _handle;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server") };
params [["_city", "", [""]], ["_soldiers", [], [[]]]];

private _centre = markerPos _city;
private _exposure = 0;
while {true} do {
    sleep 15;
    private _ids = keys (A3A_cityInvest getOrDefault [_city, createHashMap]);
    if (_ids isEqualTo []) exitWith {};
    private _raiders = _soldiers select { alive _x };
    if (_raiders isEqualTo []) exitWith {};

    if ((_raiders inAreaArray [_centre, A3A_townUpgradeSabotageRaiderDist, A3A_townUpgradeSabotageRaiderDist]) isEqualTo []) then { _exposure = 0; continue };
    private _defenders = (allUnits inAreaArray [_centre, A3A_townUpgradeSabotageRebelDist, A3A_townUpgradeSabotageRebelDist]) select { alive _x and {side group _x == teamPlayer} };
    if (_defenders isNotEqualTo []) then { continue };

    _exposure = _exposure + 15;
    if (_exposure >= A3A_townUpgradeSabotageTime) then {
        private _id = selectRandom _ids;
        Info_2("Town upgrade %1 in %2 sabotaged by raiders", _id, _city);
        [_city, _id, "sabotage"] call A3A_fnc_townUpgradeRemove;
        _exposure = 0;
    };
};

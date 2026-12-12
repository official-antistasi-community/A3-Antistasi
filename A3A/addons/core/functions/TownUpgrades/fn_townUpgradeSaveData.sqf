/*
Maintainer: Shoter
    Collects the town upgrade state for the save: installed upgrades per town and upgrade trucks still on their way.
    Everything returned is JSON safe (strings, numbers, arrays, string keyed hashmaps).

Arguments:
    None

Return Value:
    <ARRAY>
        0: <HASHMAP> cityInvest value: copy of A3A_cityInvest, city -> (id -> 1).
           Saves written before 2026-12 hold the building's [posWorld, vectorDir, vectorUp] instead of 1
        1: <ARRAY> townKits value: always [], town kits are gone. Written so that an old save's kits are refunded only once
        2: <ARRAY> townTrucks value: [[city, id, pricePaid], ...], the load sends a new truck from HQ for each

Scope: Server
Environment: Any
Public: No
Dependencies:
    <HASHMAP> A3A_cityInvest, A3A_townUpgradeTrucks

Example:
    ([] call A3A_fnc_townUpgradeSaveData) params ["_cityInvest", "_townKits", "_townTrucks"];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

private _trucks = [];
{
    (_x splitString "|") params [["_city", ""], ["_id", ""]];
    _trucks pushBack [_city, _id, _y # 0];
} forEach A3A_townUpgradeTrucks;

[+A3A_cityInvest, [], _trucks];

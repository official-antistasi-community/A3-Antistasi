/*
Maintainer: Shoter
    Collects the site upgrade state for the save. Levels are saved for every site whichever side holds it.
    Everything returned is JSON safe (strings, numbers, arrays).

Arguments:
    None

Return Value:
    <ARRAY>
        0: <ARRAY> siteUpgrades value: [2, levels [[marker, level], ...], trucks on their way [[marker, level, pricePaid], ...]]
        1: <ARRAY> siteKits value: always [], site kits are gone. Written so that an old save's kits are refunded only once
        2: <ARRAY> factoryBuilds value: [version, builds [[marker, class, ticksLeft, ticksTotal], ...], delivery queue [class, ...]]

Scope: Server
Environment: Any
Public: No
Dependencies:
    A3A_siteLevels, A3A_siteUpgradeTrucks, A3A_factoryBuilds, A3A_factoryDeliveryQueue

Example:
    ([] call A3A_fnc_siteUpgradeSaveData) params ["_siteUpgrades", "_siteKits", "_factoryBuilds"];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

private _levels = [];
{ _levels pushBack [_x, _y] } forEach A3A_siteLevels;

// A truck on its way is saved as its order, the load sends a new truck from HQ
private _trucks = [];
{
    _y params ["_level", "_price"];
    _trucks pushBack [_x, _level, _price];
} forEach A3A_siteUpgradeTrucks;

private _builds = [];
{ _builds pushBack ([_x] + _y) } forEach A3A_factoryBuilds;

[[2, _levels, _trucks], [], [1, _builds, +A3A_factoryDeliveryQueue]];

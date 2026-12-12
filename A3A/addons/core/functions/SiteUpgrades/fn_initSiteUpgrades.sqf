/*
Maintainer: Shoter
    Sets up site upgrades: levels 0 to 7 for resources, factories and seaports, each level ordered from the Sites tab
    of the Battle Menu and delivered by an AI upgrade truck from HQ (A3A_fnc_siteUpgradeOrder, A3A_fnc_siteTruckRun).
    Called from initVarServer after A3A_fnc_initTownUpgrades, needs the initZones site lists and income constants.
    The constants, A3A_siteLevels and A3A_siteUpgradeTrucks are broadcast with the other server variables.

    A3A_siteLevels: marker -> stored level (missing = 0), for every site whichever side holds it.
        Effects read A3A_fnc_siteLevel, which gives 0 while the site is enemy-held or destroyed.
    A3A_siteUpgradeTrucks: marker -> [level, price paid, truck] of the upgrade truck on its way there (broadcast).
    Price of a level: round(typeBase x mapScale x weight(level) / 100) x 100.

Arguments:
    None

Return Value:
    <nil>

Scope: Server
Environment: Unscheduled
Public: No
Dependencies:
    <ARRAY> resourcesX, factories, seaports

Example:
    call A3A_fnc_initSiteUpgrades;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

A3A_siteUpgradeMaxLevel = 7;
A3A_siteUpgradeTypeBase = createHashMapFromArray [["resource", 1000], ["factory", 1500], ["seaport", 1000]];
A3A_siteUpgradeWeights = [1, 1.5, 3, 2, 4, 2.5, 6];          // level 1 to 7

// Fewer sites of a type means each one earns more, so its levels cost more. Clamped so very small or large maps stay sane
private _fnc_scale = {
    params ["_reference", "_count"];
    if (_count == 0) exitWith { 1 };
    0.5 max (_reference / _count) min 2;
};
A3A_siteUpgradeMapScale = createHashMapFromArray [
    ["resource", [20, count resourcesX] call _fnc_scale],
    ["factory", [10, count factories] call _fnc_scale],
    ["seaport", 1]
];

// An upgrade truck within this distance of the site marker centre has arrived. Town upgrade trucks use it with the town centre
A3A_siteUpgradeRadius = 250;
A3A_siteUpgradeTruckHR = 1;                // HR the truck costs on top of the level price, never refunded
A3A_siteUpgradeTruckWait = 120;            // seconds the truck unloads at the site, paused while enemies are near

// Highest level sold per type. Raised release by release, the save keeps any level up to 7
A3A_siteUpgradeLevelCap = createHashMapFromArray [["resource", 7], ["factory", 7], ["seaport", 7]];

// Level bonuses. Resources: 3 Local workers, 5 Income boost, 7 Company town.
// Seaports: 3 Smugglers, 5 Foreign volunteers, 7 Landing point. Factories: 3 Workshop, 5 and 7 more vehicles to build
A3A_siteUpgradeResHRPool = 3;               // Local workers: this HR per tick shared over all resources of the map
A3A_siteUpgradeSeaHR = 0.5;                 // Foreign volunteers: HR per tick per seaport
A3A_siteUpgradeHRCap = 5;                   // Most HR per tick from site upgrades
A3A_siteUpgradeResMoneyPool = 2000;         // Income boost: this money per tick shared over all resources of the map
A3A_siteUpgradeCompanyTownRange = 2000;     // Company town: the nearest rebel town within this range
A3A_siteUpgradeSmugglerMags = 5;            // Smugglers: magazines per seaport every second tick
A3A_siteUpgradeLandingDiscount = 0.1;       // Landing point: off rebel AI unit prices per level 7 seaport
A3A_siteUpgradeLandingCap = 0.5;            // Landing point: most it takes off
A3A_siteUpgradeWorkshopDiscount = 0.1;      // Workshop: off vehicle prices while a level 3 factory is held
A3A_siteUpgradeVehicleDiscountCap = 0.4;    // Workshop plus the seaport or war tier vehicle discount
A3A_siteCompanyTowns = [];                  // Towns that got Company town support last tick (server)
// [type, level] of the level 3, 5 and 7 bonuses that work in this version, the tab marks the others as coming later
A3A_siteUpgradeBonusesActive = [["resource", 3], ["resource", 5], ["resource", 7], ["seaport", 3], ["seaport", 5], ["seaport", 7], ["factory", 3], ["factory", 5], ["factory", 7]];

// Factory production. Bands of A3A_factoryBuildList a factory level can build, index = level
A3A_factoryLevelBands = [0, 1, 1, 1, 1, 2, 2, 3];
A3A_factoryLightArmor = 150;                // cars below this config armor are band 1, the rest band 2
A3A_factoryBuildMinHours = 2;
A3A_factoryBuildMaxHours = [24, 24, 24, 24, 18, 14, 10, 8];    // build time of the most complex vehicle, index = factory level
A3A_factoryBuilds = createHashMap;          // factory marker -> [class, ticks left, ticks total] (broadcast)
A3A_factoryDeliveryQueue = [];              // finished classes waiting for a garage slot (server)
// A3A_factoryBuildList is built by A3A_fnc_factoryBuildable after the server init and broadcast


A3A_siteLevels = createHashMap;
A3A_siteUpgradeTrucks = createHashMap;

Info_1("Site upgrades initialised: scale %1", A3A_siteUpgradeMapScale);

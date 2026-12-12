/*
Maintainer: Shoter
    Builds the town upgrade catalogue and the constants used by the bonus hooks.
    Called from initVarServer before A3A_fnc_initSiteUpgrades, the catalogue variables are broadcast with the other server variables.

    Town upgrades have no building: they are ordered from the Site Upgrades subtab of the Commander tab and delivered
    by an AI upgrade truck (A3A_fnc_townUpgradeOrder, A3A_fnc_siteTruckRun), like the levels of resources, factories and seaports.
    A town loses them when it leaves rebel hands or is destroyed (A3A_fnc_townUpgradeClearCity) and to raiders during an
    invader punishment (A3A_fnc_townUpgradeSabotage).

    A3A_townUpgradeHM: id -> [unused, basePrice, unused, letterCode, bonusValue, bonusValue2]
    Slots 0 and 2 held the building class and its marker type until 2026-12, they stay so the other indices keep their meaning.
    bonusValue, bonusValue2 per id:
        clinic     support added to the town every income tick (civilian death losses are halved separately),
                   positive support multiplier, the town counts as having a rebel radio tower
        militia    multiplier on the town's garrison limit,
                   fast travel time divisor, travel to the town is also free
        office     multiplier on the town's money income, multiplier on the town's HR income
    Until 2026-11 there were six upgrades, A3A_fnc_townUpgradeMigrate converts saves that still hold the old ids.

Arguments:
    None

Return Value:
    <nil>

Scope: Server
Environment: Unscheduled
Public: No
Dependencies:

Example:
    call A3A_fnc_initTownUpgrades;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

A3A_townUpgradeHM = createHashMapFromArray [
    // Prices are the sums of the two upgrades each one replaced (clinic 2500 + radio relay 3500, and so on)
    ["clinic",  ["", 6000, "", "C", 0.1, 2]],
    ["militia", ["", 3500, "", "P", 3, 2]],
    ["office",  ["", 5500, "", "O", 1.5, 1.5]]
];

// Display order, hashmap keys are unordered
A3A_townUpgradeOrder = ["clinic", "militia", "office"];

// Installed upgrades live in A3A_cityInvest: city -> (id -> 1), declared in initVarServer.
// Upgrade trucks on their way: "city|id" -> [price paid, truck object] (broadcast). One truck per town and upgrade
A3A_townUpgradeTrucks = createHashMap;

// Civilian deaths in a town with a clinic cost this fraction of the normal support loss (server only)
A3A_townUpgradeClinicDeathMult = 0.5;

// Sabotage during an invader punishment (server only): raiders within the first distance of the town centre and
// no rebel within the second one for this many seconds destroy one upgrade
A3A_townUpgradeSabotageRaiderDist = 100;
A3A_townUpgradeSabotageRebelDist = 150;
A3A_townUpgradeSabotageTime = 30;

Info_1("Town upgrades initialised: %1", A3A_townUpgradeHM);

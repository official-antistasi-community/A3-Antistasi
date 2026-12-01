// @description: Site upgrade levels: prices, truck orders (charge, one per site, lost truck), income, garrison limit, capture drop, save and load
// @timeout: 150
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

private _res = resourcesX select { !(_x in destroyedSites) } select 0;
private _fact = factories select { !(_x in destroyedSites) } select 0;
private _oldResSide = sidesX getVariable [_res, sideUnknown];
private _oldFactSide = sidesX getVariable [_fact, sideUnknown];
private _oldFunds = server getVariable ["resourcesFIA", 0];
private _oldHR = server getVariable ["hr", 0];
private _oldMembership = membershipEnabled;
membershipEnabled = false;          // everyone may order, the member rule has its own test
server setVariable ["resourcesFIA", 1000000, true];
server setVariable ["hr", 100, true];

// Truck registered for a site, objNull before it is spawned or when there is none
private _fnc_truck = { (A3A_siteUpgradeTrucks getOrDefault [_this, [0, 0, objNull]]) # 2 };

// Both sites to the rebels through the normal scripted capture, which also converts their garrisons
private _fnc_despawned = { (spawner getVariable [_this, 0]) == 2 };
private _resRebel = WAIT_UNTIL(_res call _fnc_despawned, 20);
ASSERT(_resRebel, "resource despawned before the side change");
[teamPlayer, _res, true] call A3A_fnc_markerChange;
[teamPlayer, _fact, true] call A3A_fnc_markerChange;
ASSERT_EQ(sidesX getVariable _res, teamPlayer, "resource is rebel");
ASSERT_EQ(sidesX getVariable _fact, teamPlayer, "factory is rebel");
// The side changes spawn faction money updates, A3A_fnc_resourcesFIA is not atomic in scheduled code: let them finish
sleep 3;
private _settled = WAIT_UNTIL(!resourcesIsChanging, 10);
ASSERT(_settled, "faction money settled");

// Prices: round(typeBase x mapScale x weight / 100) x 100
private _resScale = 0.5 max (20 / count resourcesX) min 2;
private _factScale = 0.5 max (10 / count factories) min 2;
private _expectedRes1 = 100 * round (1000 * _resScale * 1 / 100);
private _expectedRes2 = 100 * round (1000 * _resScale * 1.5 / 100);
private _expectedFact7 = 100 * round (1500 * _factScale * 6 / 100);
private _priceRes1 = [_res, 1] call A3A_fnc_siteUpgradePrice;
private _priceRes2 = [_res, 2] call A3A_fnc_siteUpgradePrice;
private _priceFact7 = [_fact, 7] call A3A_fnc_siteUpgradePrice;
private _priceHQ = ["Synd_HQ", 1] call A3A_fnc_siteUpgradePrice;
ASSERT_EQ(_priceRes1, _expectedRes1, "resource level 1 price");
ASSERT_EQ(_priceRes2, _expectedRes2, "resource level 2 price");
ASSERT_EQ(_priceFact7, _expectedFact7, "factory level 7 price");
ASSERT_EQ(_priceHQ, 0, "no price for a marker that is not a site");

private _group = createGroup teamPlayer;
private _buyer = _group createUnit [typeOf petros, markerPos "Synd_HQ", [], 0, "NONE"];

private _income0 = [] call A3A_fnc_siteUpgradeIncome;
private _limit0 = [_res] call A3A_fnc_getGarrisonLimit;

// Order: charges the price and the truck HR, registers the truck before it exists
private _fundsBefore = server getVariable "resourcesFIA";
private _hrBefore = server getVariable "hr";
private _ordered = [_res, 1, _buyer] call A3A_fnc_siteUpgradeOrder;
ASSERT(_ordered, "level 1 truck ordered");
ASSERT_EQ(_fundsBefore - (server getVariable "resourcesFIA"), _expectedRes1, "order charged the level price");
ASSERT_EQ(_hrBefore - (server getVariable "hr"), A3A_siteUpgradeTruckHR, "order charged the truck HR");
ASSERT(_res in A3A_siteUpgradeTrucks, "truck registered for the resource");

// One truck per site
private _fundsAfterOrder = server getVariable "resourcesFIA";
private _second = [_res, 1, _buyer] call A3A_fnc_siteUpgradeOrder;
ASSERT(!_second, "second truck for the same site refused");
ASSERT_EQ(server getVariable "resourcesFIA", _fundsAfterOrder, "refused order charged nothing");
private _transitRefusal = [_res, 1] call A3A_fnc_siteUpgradeRefusal;
ASSERT(_transitRefusal != "", "refusal names the truck on its way");
private _wrongLevel = [_fact, 2, _buyer] call A3A_fnc_siteUpgradeOrder;
ASSERT(!_wrongLevel, "a level that is not the next one is refused");

// The truck spawns at HQ with a driver. Destroyed on the way: the order is lost, nothing comes back
private _spawned = WAIT_UNTIL(!isNull (_res call _fnc_truck), 30);
ASSERT(_spawned, "upgrade truck spawned");
private _truck = _res call _fnc_truck;
ASSERT(_truck distance2D markerPos "Synd_HQ" < 300, "truck starts at HQ");
ASSERT(!isNull driver _truck, "truck has a driver");
ASSERT(!(_truck isNil "A3A_siteUpgradeTruck"), "truck is exempt from the garbage cleaner");
_truck setDamage 1;
private _unregistered = WAIT_UNTIL(!(_res in A3A_siteUpgradeTrucks), 15);
ASSERT(_unregistered, "lost truck unregistered");
private _resAfterLoss = [_res, false] call A3A_fnc_siteLevel;
ASSERT_EQ(_resAfterLoss, 0, "lost truck installs nothing");
ASSERT_EQ(server getVariable "resourcesFIA", _fundsAfterOrder, "lost truck refunds nothing");

// Levels 1 and 2 set directly, the drive itself needs a long run on the map
[_res, 1] call A3A_fnc_siteLevelSet;
[_res, 2] call A3A_fnc_siteLevelSet;
private _resLevel = [_res] call A3A_fnc_siteLevel;
ASSERT_EQ(_resLevel, 2, "resource at level 2");
ASSERT_EQ(A3A_siteLevels get _res, 2, "level stored in A3A_siteLevels");
private _again = [_res, 1] call A3A_fnc_siteUpgradeRefusal;
ASSERT(_again != "", "an old level cannot be ordered again");

// Income: the resource adds 20% of its share, factories unchanged
private _income2 = [] call A3A_fnc_siteUpgradeIncome;
private _resGain = (_income2 # 0) - (_income0 # 0);
private _expectedGain = A3A_rebelCashResMult * 0.2;
ASSERT(abs (_resGain - _expectedGain) < 0.01, "resource level 2 adds 20% of its money");
ASSERT_EQ(_income2 # 4, _income0 # 4, "level 0 resource sum unchanged");
ASSERT_EQ(_income2 # 1, _income0 # 1, "factory multiplier unchanged");

// Garrison limit: +20% of the base per level
if (A3A_rebelGarrisonLimit != -1) then {
    private _limit2 = [_res] call A3A_fnc_getGarrisonLimit;
    private _expectedLimit = round (A3A_rebelGarrisonLimit * 0.5 * 1.4);
    ASSERT_EQ(_limit2, _expectedLimit, "garrison limit at level 2");
    ASSERT(_limit2 >= _limit0, "garrison limit did not shrink");
};

// Capture drop through the scripted side change: 3 -> 2
[_fact, 3] call A3A_fnc_siteLevelSet;
private _factDespawned = WAIT_UNTIL(_fact call _fnc_despawned, 20);
ASSERT(_factDespawned, "factory despawned before the capture");
[Occupants, _fact, true] call A3A_fnc_markerChange;
private _factStored = [_fact, false] call A3A_fnc_siteLevel;
private _factEffective = [_fact] call A3A_fnc_siteLevel;
ASSERT_EQ(_factStored, 2, "capture drops the factory to level 2");
ASSERT_EQ(_factEffective, 0, "enemy-held factory has effective level 0");
private _staleRefusal = [_fact, 3] call A3A_fnc_siteUpgradeRefusal;
ASSERT(_staleRefusal != "", "no order for an enemy-held site");

// Save: a truck on its way is kept as its order, site kits are always written empty
private _priceFact3 = [_fact, 3] call A3A_fnc_siteUpgradePrice;
A3A_siteUpgradeTrucks set [_fact, [3, _priceFact3, objNull]];
private _saved = [] call A3A_fnc_siteUpgradeSaveData;
A3A_siteUpgradeTrucks deleteAt _fact;
private _savedVersion = _saved # 0 # 0;
private _savedTrucks = _saved # 0 # 2;
ASSERT_EQ(_savedVersion, 2, "site upgrade save version 2");
ASSERT_EQ(count _savedTrucks, 1, "truck order written to the save");
ASSERT_EQ(_savedTrucks # 0 # 2, _priceFact3, "saved truck keeps its price paid");
ASSERT_EQ(count (_saved # 1), 0, "no site kits written");

// Round trip: wipe the state, load the save taken after the drop
A3A_siteLevels = createHashMap;
private _resWiped = [_res, false] call A3A_fnc_siteLevel;
ASSERT_EQ(_resWiped, 0, "without the save keys every site is level 0");
["siteUpgrades", _saved # 0] call A3A_fnc_loadStat;
private _resLoaded = [_res, false] call A3A_fnc_siteLevel;
private _factLoaded = [_fact, false] call A3A_fnc_siteLevel;
ASSERT_EQ(_resLoaded, 2, "resource level loaded");
ASSERT_EQ(_factLoaded, 2, "enemy-held factory keeps its level through save and load");
ASSERT(_fact in A3A_siteUpgradeTrucks, "saved truck registered again on load");
// It is sent again, sees the factory in enemy hands and gives up
private _resumedGone = WAIT_UNTIL(!(_fact in A3A_siteUpgradeTrucks), 45);
ASSERT(_resumedGone, "resumed truck for an enemy-held site gives up");
private _factAfterResume = [_fact, false] call A3A_fnc_siteLevel;
ASSERT_EQ(_factAfterResume, 2, "resumed truck installed nothing at an enemy-held site");

// Version 1 save with a building entry: levels load, the building is dropped
A3A_siteLevels = createHashMap;
private _v1 = [1, [[_res, 2]], [[_res, 3, [0, 0, 0], [0, 1, 0], [0, 0, 1]]]];
["siteUpgrades", _v1] call A3A_fnc_loadStat;
private _resV1 = [_res, false] call A3A_fnc_siteLevel;
ASSERT_EQ(_resV1, 2, "version 1 save levels loaded");
ASSERT(!(_res in A3A_siteUpgradeTrucks), "version 1 building entries start no truck");

// Site kits of an old save are refunded, not created
private _fundsBeforeKits = server getVariable "resourcesFIA";
["siteKits", [[1, _res, 700, [0, 0, 0], 0], [2, _fact, 300, [0, 0, 0], 0]]] call A3A_fnc_loadStat;
ASSERT_EQ((server getVariable "resourcesFIA") - _fundsBeforeKits, 1000, "old site kits refunded");

// Restore
A3A_siteLevels = createHashMap;
publicVariable "A3A_siteLevels";
A3A_siteUpgradeTrucks = createHashMap;
publicVariable "A3A_siteUpgradeTrucks";
deleteVehicle _buyer;
deleteGroup _group;
if (_oldResSide != teamPlayer) then { [_oldResSide, _res, true] call A3A_fnc_markerChange };
if (sidesX getVariable _fact != _oldFactSide) then { [_oldFactSide, _fact, true] call A3A_fnc_markerChange };
membershipEnabled = _oldMembership;
sleep 3;
server setVariable ["resourcesFIA", _oldFunds, true];
server setVariable ["hr", _oldHR, true];

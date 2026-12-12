// @description: Town upgrades by truck: order (charge, one per upgrade, lost truck), bonuses without a building, sabotage, town loss, save and load of old saves
// @timeout: 200
// @start: new
// @world: Altis
#include "\x\A3A_autotest\test.hpp"

// Side changes in earlier tests spawn faction money updates, let them finish before this test measures money
sleep 3;

private _city = citiesX select { !(_x in destroyedSites) } select 0;
private _oldSide = sidesX getVariable [_city, sideUnknown];
private _oldFunds = server getVariable ["resourcesFIA", 0];
private _oldHR = server getVariable ["hr", 0];
private _oldMembership = membershipEnabled;
membershipEnabled = false;          // everyone may order
sidesX setVariable [_city, teamPlayer, true];
server setVariable ["resourcesFIA", 1000000, true];
server setVariable ["hr", 100, true];
A3A_cityInvest = createHashMap;
A3A_townUpgradeTrucks = createHashMap;
// The money, HR and town side were just set, a later write would fall back to them for a frame
SETTLE;

private _group = createGroup teamPlayer;
private _buyer = _group createUnit [typeOf petros, markerPos "Synd_HQ", [], 0, "NONE"];
private _fnc_truck = { (A3A_townUpgradeTrucks getOrDefault [_this, [0, objNull]]) # 1 };
private _clinicKey = _city + "|clinic";

// The catalogue has no building classes left
private _classes = (values A3A_townUpgradeHM) apply { _x # 0 };
private _noClasses = ["", "", ""];
ASSERT_EQ(_classes, _noClasses, "no upgrade has a building class");

// Order: charges the price and the truck HR, registers the truck before it exists
private _price = ["clinic", _city] call A3A_fnc_townUpgradePrice;
private _fundsBefore = 0;
private _hrBefore = 0;
private _ordered = false;
isNil {
    _fundsBefore = server getVariable "resourcesFIA";
    _hrBefore = server getVariable "hr";
    _ordered = [_city, "clinic", _buyer] call A3A_fnc_townUpgradeOrder;
};
ASSERT(_ordered, "clinic truck ordered");
sleep 1;
private _settled = WAIT_UNTIL(!resourcesIsChanging, 10);
ASSERT(_settled, "faction money settled");
private _fundsAfterOrder = server getVariable "resourcesFIA";
ASSERT_EQ(_fundsBefore - _fundsAfterOrder, _price, "order charged the town upgrade price");
ASSERT_EQ(_hrBefore - (server getVariable "hr"), A3A_siteUpgradeTruckHR, "order charged the truck HR");
ASSERT(_clinicKey in A3A_townUpgradeTrucks, "truck registered for the clinic");

// One truck per town and upgrade, another upgrade of the same town may be on its way too
private _second = [_city, "clinic", _buyer] call A3A_fnc_townUpgradeOrder;
ASSERT(!_second, "second clinic truck for the same town refused");
private _officeRefusal = [_city, "office"] call A3A_fnc_townUpgradeRefusal;
ASSERT_EQ(_officeRefusal, "", "office can be ordered while the clinic truck drives");
private _unknownRefusal = [_city, "market"] call A3A_fnc_townUpgradeRefusal;
ASSERT(_unknownRefusal != "", "unknown upgrade refused");

// The truck spawns at HQ with a driver. Destroyed on the way: the order is lost, nothing comes back
private _spawned = WAIT_UNTIL(!isNull (_clinicKey call _fnc_truck), 30);
ASSERT(_spawned, "upgrade truck spawned");
private _truck = _clinicKey call _fnc_truck;
ASSERT(_truck distance2D markerPos "Synd_HQ" < 300, "truck starts at HQ");
ASSERT(!isNull driver _truck, "truck has a driver");
ASSERT(!(_truck isNil "A3A_siteUpgradeTruck"), "truck is exempt from the garbage cleaner");
_truck setDamage 1;
private _unregistered = WAIT_UNTIL(!(_clinicKey in A3A_townUpgradeTrucks), 15);
ASSERT(_unregistered, "lost truck unregistered");
private _hasAfterLoss = [_city, "clinic"] call A3A_fnc_townUpgradeHas;
ASSERT(!_hasAfterLoss, "lost truck installs nothing");
ASSERT_EQ(server getVariable "resourcesFIA", _fundsAfterOrder, "lost truck refunds nothing");

// What a truck does when it is done: the upgrade is set, no object is created for it
private _limit0 = [_city] call A3A_fnc_getGarrisonLimit;
private _set = [_city, "militia"] call A3A_fnc_townUpgradeSet;
ASSERT(_set, "militia post set");
private _hasMilitia = [_city, "militia"] call A3A_fnc_townUpgradeHas;
ASSERT(_hasMilitia, "town has the militia post");
private _limit1 = [_city] call A3A_fnc_getGarrisonLimit;
ASSERT_EQ(_limit1, round (_limit0 * ((A3A_townUpgradeHM get "militia") # 4)), "militia post raises the garrison limit");
private _setTwice = [_city, "militia"] call A3A_fnc_townUpgradeSet;
ASSERT(!_setTwice, "an installed upgrade is not set twice");
private _installedRefusal = [_city, "militia"] call A3A_fnc_townUpgradeRefusal;
ASSERT(_installedRefusal != "", "installed upgrade cannot be ordered again");

// Sabotage: a raider at the town centre and no rebel near it destroys one upgrade after the exposure time
private _raiderGroup = createGroup Invaders;
private _raider = _raiderGroup createUnit [typeOf petros, markerPos _city, [], 0, "NONE"];
_raider allowDamage false;
private _sabotage = [_city, [_raider]] spawn A3A_fnc_townUpgradeSabotage;
private _fnc_hasMilitia = { [_city, "militia"] call A3A_fnc_townUpgradeHas };
private _sabotaged = WAIT_UNTIL(!(call _fnc_hasMilitia), 60);
ASSERT(_sabotaged, "unopposed raiders at the town centre destroy the upgrade");
terminate _sabotage;
deleteVehicle _raider;
deleteGroup _raiderGroup;

// Town loss clears every upgrade
[_city, "clinic"] call A3A_fnc_townUpgradeSet;
[_city, "office"] call A3A_fnc_townUpgradeSet;
[_city, "flipped"] call A3A_fnc_townUpgradeClearCity;
ASSERT(!(_city in A3A_cityInvest), "a lost town keeps no upgrade");

// Save: upgrades as plain values, a truck on its way as its order, town kits always written empty
[_city, "office"] call A3A_fnc_townUpgradeSet;
A3A_townUpgradeTrucks set [_clinicKey, [_price, objNull]];
private _saved = [] call A3A_fnc_townUpgradeSaveData;
A3A_townUpgradeTrucks deleteAt _clinicKey;
private _savedIds = keys ((_saved # 0) get _city);
private _officeOnly = ["office"];
ASSERT_EQ(_savedIds, _officeOnly, "installed upgrade written to the save");
ASSERT_EQ(count (_saved # 1), 0, "no town kits written");
private _expectedTrucks = [[_city, "clinic", _price]];
ASSERT_EQ(_saved # 2, _expectedTrucks, "truck order written to the save");

// Round trip. The truck is registered again and sent once more
A3A_cityInvest = createHashMap;
["cityInvest", _saved # 0] call A3A_fnc_loadStat;
["townTrucks", _saved # 2] call A3A_fnc_loadStat;
private _officeLoaded = [_city, "office"] call A3A_fnc_townUpgradeHas;
ASSERT(_officeLoaded, "upgrade loaded");
ASSERT(_clinicKey in A3A_townUpgradeTrucks, "saved truck registered again on load");
private _resumed = WAIT_UNTIL(!isNull (_clinicKey call _fnc_truck), 45);
ASSERT(_resumed, "saved truck sent again");
(_clinicKey call _fnc_truck) setDamage 1;
private _resumedGone = WAIT_UNTIL(!(_clinicKey in A3A_townUpgradeTrucks), 15);
ASSERT(_resumedGone, "resumed truck unregistered when lost");

// Save written before 2026-12: building positions and kit crates. The upgrades stay, nothing is built, the kits are refunded
A3A_cityInvest = createHashMap;
private _oldTown = createHashMapFromArray [["clinic", [[1, 1, 1], [0, 1, 0], [0, 0, 1]]], ["militia", [[2, 2, 2], [0, 1, 0], [0, 0, 1]]]];
["cityInvest", createHashMapFromArray [[_city, _oldTown]]] call A3A_fnc_loadStat;
private _oldKeys = keys (A3A_cityInvest getOrDefault [_city, createHashMap]);
_oldKeys sort true;
private _clinicMilitia = ["clinic", "militia"];
ASSERT_EQ(_oldKeys, _clinicMilitia, "old save keeps its upgrades");
private _oldMarkerType = getMarkerType format ["A3A_townUpg_%1_clinic", _city];
ASSERT_EQ(_oldMarkerType, "", "old save creates no building marker");
private _fundsBeforeKits = 0;
private _refunded = 0;
isNil {
    _fundsBeforeKits = server getVariable "resourcesFIA";
    ["townKits", [["clinic", _city, 700, [0, 0, 0], 0], ["office", _city, 300, [0, 0, 0], 0]]] call A3A_fnc_loadStat;
    _refunded = (server getVariable "resourcesFIA") - _fundsBeforeKits;
};
ASSERT_EQ(_refunded, 1000, "old town kits refunded");

// Restore
A3A_cityInvest = createHashMap;
publicVariable "A3A_cityInvest";
A3A_townUpgradeTrucks = createHashMap;
publicVariable "A3A_townUpgradeTrucks";
deleteVehicle _buyer;
deleteGroup _group;
sidesX setVariable [_city, _oldSide, true];
[_city] call A3A_fnc_mrkUpdate;
membershipEnabled = _oldMembership;
sleep 3;
server setVariable ["resourcesFIA", _oldFunds, true];
server setVariable ["hr", _oldHR, true];

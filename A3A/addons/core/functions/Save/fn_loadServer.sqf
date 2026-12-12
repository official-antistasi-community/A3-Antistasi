#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()
Info("loadServer Starting.");
if (isServer) then {
    Info("Starting Persistent Load.");
	petros allowdamage false;

	// Set all main markers to occupant control by default, overridden by mrkSDK & mrkCSAT
	{ 
		if (sidesX getVariable _x != Occupants) then { sidesX setVariable [_x, Occupants, true] };
	} forEach (airportsX + resourcesX + factories + outposts + seaports);

	A3A_saveVersion = 0;
	["version"] call A3A_fnc_getStatVariable;
	["outpostsFIA"] call A3A_fnc_getStatVariable;
	["mrkSDK"] call A3A_fnc_getStatVariable;
	["mrkCSAT"] call A3A_fnc_getStatVariable;
	["destroyedSites"] call A3A_fnc_getStatVariable;
	["minesX"] call A3A_fnc_getStatVariable;
	["antennas"] call A3A_fnc_getStatVariable;
	["hr"] call A3A_fnc_getStatVariable;
	["dateX"] call A3A_fnc_getStatVariable;
	["weather"] call A3A_fnc_getStatVariable;
	["prestigeBLUFOR"] call A3A_fnc_getStatVariable;		// backwards compat, overwritten by cityData
	["cityData"] call A3A_fnc_getStatVariable;
	["radioKeys"] call A3A_fnc_getStatVariable;
	["resourcesFIA"] call A3A_fnc_getStatVariable;
//	["garrison"] call A3A_fnc_getStatVariable;			// loaded later if it's an old save
	["skillFIA"] call A3A_fnc_getStatVariable;
	["membersX"] call A3A_fnc_getStatVariable;
	["vehInGarage"] call A3A_fnc_getStatVariable;			// backwards compat, overwritten by HR_Garage
    ["HR_Garage"] call A3A_fnc_getStatVariable;
    ["A3A_fuelAmountleftArray"] call A3A_fnc_getStatVariable;
	["destroyedBuildings"] call A3A_fnc_getStatVariable;
	["enemyResources"] call A3A_fnc_getStatVariable;
	["HQKnowledge"] call A3A_fnc_getStatVariable;
//	["idlebases"] call A3A_fnc_getStatVariable;			// Might bring this back at some point
	["killZones"] call A3A_fnc_getStatVariable;
	["bombRuns"] call A3A_fnc_getStatVariable;
	["arsenalLimits"] call A3A_fnc_getStatVariable;
	["rebelLoadouts"] call A3A_fnc_getStatVariable;
	["jna_datalist"] call A3A_fnc_getStatVariable;
	["minorSites"] call A3A_fnc_getStatVariable;
	//===========================================================================

	//RESTORE THE STATE OF THE 'UNLOCKED' VARIABLES USING JNA_DATALIST
	private _categoriesToPublish = createHashMap;
	{
		private _arsenalTabDataArray = _x;
		private _unlockedItemsInTab = _arsenalTabDataArray select { _x select 1 == -1 } apply { _x select 0 };
		{
			private _categories = [_x, true, true] call A3A_fnc_unlockEquipment;
			_categoriesToPublish insert [true, _categories, []];
		} forEach _unlockedItemsInTab;
	} forEach jna_dataList;

	Info_1("Categories to publish: %1", keys _categoriesToPublish);

	// Publish the unlocked categories (once each)
	{ publicVariable ("unlocked" + _x) } forEach keys _categoriesToPublish;

	if !(unlockedNVGs isEqualTo []) then {
		haveNV = true; publicVariable "haveNV"
	};

	//Check if we have radios unlocked and update haveRadio.
	call A3A_fnc_checkRadiosUnlocked;

	{
		if (_x in destroyedSites) then {
			sidesX setVariable [_x, Invaders, true];
			[_x] call A3A_fnc_destroyCity
		};
	} forEach citiesX;

	// update war tier silently, calls updatePreference if changed
	// Needed for garrison sanity checks
	[true] call A3A_fnc_tierCheck;

	// ****************************************************************************************************
	// Garrison backwards compatibility & update
	A3A_garrison = +(["newGarrison"] call A3A_fnc_returnSavedStat);

	// Copy old garrison data into new garrisons
	private _garrisonCompat = isNil "A3A_garrison";
	if (_garrisonCompat) then { call A3A_fnc_convertSavedGarrisons };		// Creates & fills A3A_garrison

	if (!_garrisonCompat) then {
		// Garrisons might become orphaned with map changes
		private _deadGarrisons = keys A3A_garrison select { !("_civ" in _x) and markerShape _x == "" };
		if (_deadGarrisons isNotEqualTo []) then {
			{ A3A_garrison deleteAt _x; A3A_garrison deleteAt (_x + "_civ") } forEach _deadGarrisons;
			Info_1("Cleared out obsolete garrisons %1", _deadGarrisons);
		};

		// If version < 031004 then convert to newer vehicle save format
		if !("vehicles2" in (A3A_garrison get "Synd_HQ")) then { call A3A_fnc_convert310Vehicles };

		// Then convert to current internal format
		call A3A_fnc_convertVehiclesToInternal;
	};

	// Fill out any garrison that hasn't already been filled
	// This might happen with map changes so we do it here rather than convertSavedGarrisons
	private _emptyGarrison = createHashMapFromArray [ ["troops", []], ["vehicles", []], ["buildings", []] ];
	{
		if (_x in A3A_garrison) then { continue };
		private _side = sidesX getVariable _x;
		if (_side == teamPlayer) then { A3A_garrison set [_x, +_emptyGarrison]; continue };		// should be impossible?
		[_x] call A3A_fnc_buildEnemyGarrison;		// cities, or markers added to map
	} forEach markersX;

	// outpostsFIA should be fully handled by convertSavedGarrisons

	// Need to get Synd_HQ position now, so roadblocks aren't generated nearby and compat statics go into the right garrison
	private _posHQ = ["posHQ"] call A3A_fnc_returnSavedStat;
	if (count _posHQ > 3) then { _posHQ = _posHQ select 0 };
	"Synd_HQ" setMarkerPos _posHQ;

	// Sync minor site data & generate if missing
	call A3A_fnc_initMinorSites;

	// Add police stations if missing
	call A3A_fnc_initPoliceStations;

	// Fill out city civ component if missing (should be done after police stations because they share vehicle places)
	{ [_x] call A3A_fnc_buildCity } forEach citiesX;

	// Move saved statics & buildings into the correct garrisons
	if (_garrisonCompat) then { call A3A_fnc_convertSavedStatics };

	// Add type info to markers (also some spawn place stuff apparently)
	call A3A_fnc_initMarkerTypes;


	// **********************************************************************************************

	// Validate garrison vehicles (in case of faction or logic change)
	Debug("Starting garrison vehicle validation");
	private _civMarkers = citiesX apply { _x + "_civ" };
	{
		[_x, true, false] call A3A_fnc_garrisonServer_cleanup;
	} forEach (markersX + _civMarkers);
	Debug("Completed garrison vehicle validation");

	// Should have garrison data for this now
	{
		[_x] call A3A_fnc_mrkUpdate
	} forEach (markersX + outpostsFIA);


	// Spawn in HQ buildings before we potentially place HQ objects on them
	private _spawnedBuildings = [];
	{
		_x params ["_typeVeh", "_posVeh", "_vecDir", "_vecUp"];
		isNil {
			private _veh = createVehicle [_typeVeh, _posVeh, [], 0, "CAN_COLLIDE"];
			_veh setPosWorld _posVeh;
			_veh setVectorDirAndUp [_vecDir, _vecUp];
			_veh setVariable ["A3A_building", true, true];
			_veh setVariable ["markerX", "Synd_HQ"];
			_spawnedBuildings pushBack _veh;
		};
	} forEach (A3A_garrison get "Synd_HQ" get "buildings");
	A3A_garrison get "Synd_HQ" set ["spawnedBuildings", _spawnedBuildings];


    //Load aggro stacks and level and calculate current level
    ["aggressionOccupants"] call A3A_fnc_getStatVariable;
	["aggressionInvaders"] call A3A_fnc_getStatVariable;
    [true] call A3A_fnc_calculateAggression;

	["chopForest"] call A3A_fnc_getStatVariable;

	["posHQ"] call A3A_fnc_getStatVariable;				// second call, this one after buildings compat
	["nextTick"] call A3A_fnc_getStatVariable;
	["deployedFlag"] call A3A_fnc_getStatVariable;
	["junkyard"] call A3A_fnc_getStatVariable;
	// Town upgrades after destroyed cities, garrisons and city markers are settled
	["cityInvest"] call A3A_fnc_getStatVariable;
	["townKits"] call A3A_fnc_getStatVariable;
	["townTrucks"] call A3A_fnc_getStatVariable;
	// Site upgrade levels before their kits, saves without them leave every site at level 0
	["siteUpgrades"] call A3A_fnc_getStatVariable;
	["siteKits"] call A3A_fnc_getStatVariable;
	["factoryBuilds"] call A3A_fnc_getStatVariable;
	["rewardShares"] call A3A_fnc_getStatVariable;
	["subCommanders"] call A3A_fnc_getStatVariable;
	["missionArea"] call A3A_fnc_getStatVariable;
	["customSquads"] call A3A_fnc_getStatVariable;
	["campaignLog"] call A3A_fnc_getStatVariable;

	{_x setPosATL getMarkerPos respawnTeamPlayer} forEach ((call A3A_fnc_playableUnits) select {side _x == teamPlayer});

	// Move headless client logic objects near HQ so that firedNear EH etc. work more reliably
	private _hcpos = markerPos respawnTeamPlayer vectorAdd [-100, -100, 0];
	{ _x setPosATL _hcpos } forEach (entities "HeadlessClient_F");


    //Load state of testing timer
    ["testingTimerIsActive"] call A3A_fnc_getStatVariable;

	// Load all player data into A3A_playerSaveData hashmap
	private _savedPlayers = "savedPlayers" call A3A_fnc_returnSavedStat;
	if (isNil "_savedPlayers") then { _savedPlayers = [] };
	if (_savedPlayers isEqualType createHashMap) then {
		A3A_playerSaveData = _savedPlayers;
	} else {
		// backwards compat with old array + separate vars format
		// chuck this code after a couple of versions
		{
			private _uid = _x;
			private _playerData = createHashMap;
			{
				_playerData set [_x, [_uid, _x] call A3A_fnc_retrievePlayerStat];
			} forEach ["moneyX", "loadoutPlayer", "scorePlayer", "rankPlayer", "personalGarage","missionsCompleted"];

			if (isNil {_playerData get "moneyX"}) then { Error_1("Saved player %1 has no money var", _uid); continue };
			A3A_playerSaveData set [_uid, _playerData];
		} forEach _savedPlayers;
	};

	// Player statistics (Players tab), kept apart from the personal saves so that stats never fake one
	private _savedStats = "playerStats" call A3A_fnc_returnSavedStat;
	if (!isNil "_savedStats" && { _savedStats isEqualType createHashMap }) then {
		{ if (_y isEqualType createHashMap) then { A3A_playerStats set [_x, _y] } } forEach _savedStats;
	};

	// Mission board, put back by A3A_tasks_fnc_boardLoop once the map objects are in place
	private _savedBoard = "missionBoard" call A3A_fnc_returnSavedStat;
	if (!isNil "_savedBoard" && { _savedBoard isEqualType [] }) then { A3A_missionBoardSaved = _savedBoard };

    Info("Persistent Load Completed.");

	// uh, why here?
	["tasks"] call A3A_fnc_getStatVariable;

	statsLoaded = 0; publicVariable "statsLoaded";
	petros allowdamage true;
};
Info("loadServer Completed.");

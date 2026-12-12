/*
Maintainer: John Jordan
    Create invader city punishment attack

Scope: Server, although written to work on HCs
Environment: Scheduled, should be spawned

Arguments:
    <STRING> Destination marker (should be town)
    <STRING> Origin marker (should be airbase)
    <SCALAR> Optional, delay in seconds before sending vehicles (Default: Auto-calculated)
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if (!isServer) exitWith { Error("Server-only function miscalled") };

params ["_mrkDest", "_mrkOrigin", "_delay"];

ServerInfo_2("Launching CSAT Punishment Against %1 from %2", _mrkDest, _mrkOrigin);

forcedSpawn pushBack _mrkDest; publicVariable "forcedSpawn";

private _posDest = getMarkerPos _mrkDest;
private _posOrigin = getMarkerPos _mrkOrigin;
private _size = [_mrkDest] call A3A_fnc_sizeMarker;

private _nameDest = [_mrkDest] call A3A_fnc_localizar;
private _taskId = "invaderPunish" + str A3A_taskCount;
[[teamPlayer,civilian,Occupants],_taskId,[format [localize "STR_A3A_fn_base_invaderPunish_long",_nameDest,FactionGet(inv,"name")],format [localize "STR_A3A_fn_base_invaderPunish_title",FactionGet(inv,"name")],_mrkDest],_posDest,false,0,true,"Defend",true] call BIS_fnc_taskCreate;
[_taskId, "invaderPunish", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];
["punishmentStarted", _mrkDest, [Invaders, _mrkOrigin]] call A3A_fnc_campaignLogAdd;


if (isNil "_delay") then {
    _delay = 300 + 60 * (markerPos "Synd_HQ" distance2d _posDest) / 2000;            // +1 min per 2km
};

// Create the attacking force
// probably doesn't make much sense to aggro-scale this one as it's not a response
private _vehCount = round (2 + random 1 + A3A_balancePlayerScale);

//params ["_side", "_airbase", "_target", "_resPool", "_vehCount", "_delay", "_modifiers", "_attackType", "_reveal"];
private _data = [Invaders, _mrkOrigin, _mrkDest, "attack", _vehCount, _delay, ["airboost", "specops"]] call A3A_fnc_createAttackForceMixed;
_data params ["_resources", "_vehicles", "_crewGroups", "_cargoGroups"];

// May as well do it properly here
A3A_supportStrikes pushBack [Invaders, "TROOPS", markerPos _mrkDest, time + 1800, 1800, _resources];


// Call up some artillery
private _artyTargPos = _posDest getPos [_size/3, random 360];
// ["_side", "_target", "_resPool", "_precision", "_reveal", "_delay"];
[Invaders, _artyTargPos, "attack", 0, 0, 0] call A3A_fnc_requestArtillery;


// Spawn in the "civilians" (rebel defenders)
private _numCiv = 4 + round sqrt (A3A_cityPop get _mrkDest);
if (_numCiv > 30) then {_numCiv = 30};

private _civilians = [];
private _civGroups = [];
private _civWeapons = unlockedsniperrifles + unlockedmachineguns + unlockedshotguns + unlockedrifles + unlockedsmgs + unlockedhandguns;
private _unitType = FactionGet(reb, "unitUnarmed");

while {count _civilians < _numCiv} do
{
    private _groupCivil = createGroup teamPlayer;
    _civGroups pushBack _groupCivil;
    private _pos = while {true} do {
        private _pos = _posDest getPos [random _size / 2,random 360];
        if (!surfaceIsWater _pos) exitWith { _pos };
    };
    for "_i" from 1 to (4 min (_numCiv - count _civilians)) do {
        private _identity = [A3A_faction_civ, _unitType] call A3A_fnc_createRandomIdentity;
        private _civ = [_groupCivil, _unitType, _pos, [], 0, "NONE", _identity] call A3A_fnc_createUnit;
        _civ forceAddUniform selectRandom (A3A_faction_civ get "uniforms");
        _civ addHeadgear selectRandom (A3A_faction_civ get "headgear");
        [_civ, selectRandom _civWeapons, 5, 0] call BIS_fnc_addWeapon;
        _civ setSkill 0.5;
        _civilians pushBack _civ;
    };
    [_groupCivil, "Patrol_Defend", 0, 100, -1, true, _pos, false] call A3A_fnc_patrolLoop;
};


// Termination conditions
private _missionExpireTime = time + 3600;
private _missionMinTime = time + 600;
private _soldiers = [];
{ _soldiers append units _x } forEach _cargoGroups;

// Town upgrades get sabotaged while raiders hold the town centre with no rebel near it
private _sabotage = [_mrkDest, _soldiers] spawn A3A_fnc_townUpgradeSabotage;

waitUntil {
    sleep 10;
//    Debug_4("Soldiers %1 initial, %2 active. Civs %3 initial, %4 active", count _soldiers, {_x call A3A_fnc_canFight} count _soldiers, count _civilians, {alive _x} count _civilians);
    ({_x call A3A_fnc_canFight} count _soldiers < count _soldiers / 3)
    or (time > _missionMinTime and ({alive _x} count _civilians < count _civilians / 4))
    or (time > _missionExpireTime)
};

terminate _sabotage;

private _fnc_adjustNearCities = {
    params ["_position", "_maxSupport", "_maxDist"];
    {
        private _dist = getMarkerPos _x distance2d _position;
        if (_dist > _maxDist) then { continue };
        private _suppChange = linearConversion [0, _maxDist, _dist, _maxSupport, 0, true];
        [_suppChange, _x, false] remoteExecCall ["A3A_fnc_citySupportChange", 2];		// don't scale this by pop
    } forEach citiesX;
};

if (({_x call A3A_fnc_canFight} count _soldiers < count _soldiers / 3) or (time > _missionExpireTime)) then {
    Info_1("Rebels defeated a punishment attack against %1", _mrkDest);
    [_taskId, "invaderPunish", "SUCCEEDED"] call A3A_fnc_taskSetState;
    ["punishmentRepelled", _mrkDest, [Invaders], _posDest] call A3A_fnc_campaignLogAdd;
    [_posDest, 20, 3000] call _fnc_adjustNearCities;

    A3A_punishmentDefBuff = A3A_punishmentDefBuff + 1;
    [Occupants, -10, 90] remoteExec ["A3A_fnc_addAggression",2];
    [30, false, markerPos _mrkDest, 500] call A3A_tasks_fnc_rewardPlayers;
} else {
    Info_1("Rebels lost a punishment attack against %1", _mrkDest);

    // Vehicles that get home refund their full cost, damage ignored
    {
        if (!alive _x) then { continue };
        _x setVariable ["A3A_fixedRefund", A3A_vehicleResourceCosts getOrDefault [typeOf _x, 0], true];
    } forEach _vehicles;
    [_taskId, "invaderPunish", "FAILED"] call A3A_fnc_taskSetState;
    [_posDest, -20, 3000] call _fnc_adjustNearCities;

    // Invaders pay extra to destroy a city
    private _citypop = A3A_cityPop get _mrkDest;
    [-50 * sqrt _citypop * A3A_balancePlayerScale, Invaders, "attack"] remoteExec ["A3A_fnc_addEnemyResources", 2];

    destroyedSites = destroyedSites + [_mrkDest];
    publicVariable "destroyedSites";
    ["townDestroyed", _mrkDest, [Invaders]] call A3A_fnc_campaignLogAdd;
    private _mineTypes = A3A_faction_inv get "minefieldAPERS";
    for "_i" from 1 to 60 do {
        private _mineX = createMine [selectRandom _mineTypes,_posDest,[],_size];
        Invaders revealMine _mineX;
    };
    [_mrkDest] call A3A_fnc_destroyCity;
    [_mrkDest, Invaders] remoteExecCall ["A3A_fnc_citySideChange", 2];
    [] spawn A3A_fnc_checkCampaignEnd; // If a town is destroyed, check for loss
};

sleep 60;
[_taskId, "invaderPunish", 0] spawn A3A_fnc_taskDelete;

bigAttackInProgress = false; publicVariable "bigAttackInProgress";
forcedSpawn = forcedSpawn - [_mrkDest]; publicVariable "forcedSpawn";


// Order remaining aggressor units back to base, hand them to the group despawner
{ [_x] spawn A3A_fnc_VEHDespawner } forEach _vehicles;
{ [_x] spawn A3A_fnc_enemyReturnToBase } forEach (_crewGroups + _cargoGroups);

// When the city marker is despawned, get rid of the civilians
waitUntil {sleep 5; (spawner getVariable _mrkDest == 2)};
{deleteVehicle _x} forEach _civilians;
{deleteGroup _x} forEach _civGroups;

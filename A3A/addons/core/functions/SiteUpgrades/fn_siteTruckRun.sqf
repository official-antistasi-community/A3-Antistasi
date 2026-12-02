/*
Maintainer: Shoter
    Runs one site upgrade truck: spawns a rebel truck with an AI driver at HQ, drives it to the site, waits
    A3A_siteUpgradeTruckWait seconds there and raises the site to the ordered level.

    The countdown only runs while no enemy is near the truck (A3A_fnc_enemyNearCheck). The order is lost, with
    nothing refunded, when the truck or its driver dies, the truck gets stuck away from the site, or the site
    leaves rebel hands. Only a truck that cannot be spawned at all gives the money and HR back.
    The truck and driver are deleted when the run ends, a wreck or a body is left to the garbage cleaner.
    A3A_siteUpgradeTrucks holds the order from A3A_fnc_siteUpgradeOrder until this function ends.

Arguments:
    <STRING> Site marker
    <SCALAR> Level ordered
    <SCALAR> Price paid, refunded only when the truck cannot be spawned

Return Value:
    <BOOL> True when the site got the level

Scope: Server
Environment: Scheduled
Public: No
Dependencies: A3A_fnc_findHQVehicleSlot, A3A_fnc_findPath, A3A_fnc_vehicleConvoyTravel, A3A_fnc_enemyNearCheck,
    A3A_fnc_siteUpgradeRefusal, A3A_fnc_siteLevelSet, A3A_siteUpgradeTrucks

Example:
    [_marker, _level, _price] spawn A3A_fnc_siteTruckRun;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Speed limit on the road in km/h
#define TRUCK_MAX_SPEED 50
// Road search radius around the site for the end of the road leg
#define TRUCK_ROAD_SEARCH 300
// Close enough to the site centre to stop driving
#define TRUCK_PARK_DIST 40

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); false };
params [["_marker", "", [""]], ["_level", 0, [0]], ["_price", 0, [0]]];

private _titleStr = localize "STR_A3A_fn_siteUpgrades_title";
private _siteName = [_marker] call A3A_fnc_siteName;
private _sitePos = markerPos _marker;
private _fnc_hint = {
    params ["_text"];
    [_titleStr, _text] remoteExecCall ["A3A_fnc_customHint", [teamPlayer, civilian]];
};
private _fnc_unregister = {
    A3A_siteUpgradeTrucks deleteAt _marker;
    publicVariable "A3A_siteUpgradeTrucks";
};

///////////
// Spawn //
///////////

private _classes = (FactionGet(reb,"vehiclesTruck")) + (FactionGet(reb,"vehiclesCivTruck")) + (FactionGet(reb,"vehiclesLightUnarmed"));
private _classIndex = _classes findIf { isClass (configFile >> "CfgVehicles" >> _x) };
private _veh = if (_classIndex == -1) then { objNull } else { createVehicle [_classes # _classIndex, [0, 0, -1000], [], 0, "CAN_COLLIDE"] };
if (isNull _veh) exitWith {
    Error_2("No upgrade truck could be spawned for %1, tried %2", _marker, _classes);
    [A3A_siteUpgradeTruckHR, _price, true] call A3A_fnc_resourcesFIA;
    call _fnc_unregister;
    [format [localize "STR_A3A_fn_siteUpgrades_truckNoSpawn", _siteName]] call _fnc_hint;
    false;
};
_veh enableSimulation false;

([_veh] call A3A_fnc_findHQVehicleSlot) params [["_spawnPos", []], ["_spawnDir", []]];
if (_spawnPos isEqualTo []) then {
    _spawnPos = (getMarkerPos respawnTeamPlayer) findEmptyPosition [10, 120, typeOf _veh];
    if (_spawnPos isEqualTo []) then { _spawnPos = (getMarkerPos respawnTeamPlayer) getPos [30, random 360] };
    isNil {
        _veh setVehiclePosition [_spawnPos, [], 0, "NONE"];
        _veh setDir (_veh getDir _sitePos);
    };
} else {
    isNil {
        _veh setVehiclePosition [_spawnPos, [], 0, "CAN_COLLIDE"];
        _veh setVectorDir _spawnDir;
    };
};
_veh enableSimulation true;

[_veh, teamPlayer] call A3A_fnc_AIVEHinit;
_veh setVariable ["A3A_siteUpgradeTruck", _marker, true];         // exempts it from the garbage cleaner

// Driver only, no FIAinit (the truck should not become a High Command squad)
private _crewGroup = createGroup [teamPlayer, true];
private _driver = [_crewGroup, FactionGet(reb,"unitCrew"), getPos _veh, [], 0, "NONE"] call A3A_fnc_createUnit;
_driver assignAsDriver _veh;
_driver moveInDriver _veh;
_crewGroup addVehicle _veh;
_crewGroup selectLeader _driver;
{ _driver disableAI _x } forEach ["TARGET", "AUTOTARGET", "AUTOCOMBAT"];
_driver allowFleeing 0;
_driver setBehaviour "CARELESS";
_crewGroup setBehaviourStrong "CARELESS";
_driver setVariable ["spawner", true, true];            // sites along the road spawn around the truck, so it can be intercepted
_crewGroup setVariable ["A3A_AIScriptHandle", _thisScript];

// Nobody else drives it
_veh lockDriver true;
_veh lockCargo true;
{ _veh lockTurret [_x, true] } forEach allTurrets [_veh, false];
_driver action ["engineOn", _veh];

A3A_siteUpgradeTrucks set [_marker, [_level, _price, _veh]];
publicVariable "A3A_siteUpgradeTrucks";

// Map marker for everyone, moved by the loops below
private _mapMarker = createMarker [format ["A3A_siteTruck_%1", _marker], getPos _veh];
_mapMarker setMarkerShape "ICON";
_mapMarker setMarkerType "n_motor_inf";
_mapMarker setMarkerColor colorTeamPlayer;
_mapMarker setMarkerText format [localize "STR_A3A_fn_siteUpgrades_truckMarker", _level];

Info_4("Site upgrade truck %1 for level %2 of %3 spawned at %4", typeOf _veh, _level, _marker, _spawnPos);

/////////////
// Helpers //
/////////////

private _fnc_driveOK = {
    alive _veh && { canMove _veh } && { alive _driver } && { vehicle _driver == _veh } && { !(_driver getVariable ["incapacitated", false]) }
};
private _fnc_siteOK = {
    sidesX getVariable [_marker, sideUnknown] == teamPlayer && { !(_marker in destroyedSites) }
};
// Key of the failure string, "" while the run can go on
private _fnc_failReason = {
    switch (true) do {
        case (isNull _veh || { !alive _veh }): { "destroyed" };
        case (!alive _driver || { _driver getVariable ["incapacitated", false] } || { vehicle _driver != _veh }): { "driverKilled" };
        case !(call _fnc_siteOK): { "siteLost" };
        case !(canMove _veh): { "stuck" };
        default { "" };
    };
};
private _fnc_atSite = { _veh distance2D _sitePos < A3A_siteUpgradeRadius };

//////////
// Road //
//////////

private _outcome = "";
private _roadEnd = _sitePos;
private _roads = (_sitePos nearRoads TRUCK_ROAD_SEARCH) apply { [_x distance2D _sitePos, _x] };
if (_roads isNotEqualTo []) then {
    _roads sort true;
    _roadEnd = getPosATL (_roads # 0 # 1);
};

private _route = [getPosATL _veh, _roadEnd] call A3A_fnc_findPath;
_route = _route apply { _x select 0 };
if (_route isEqualTo []) then { _route = [getPosATL _veh, _roadEnd] };

private _length = 0;
for "_i" from 1 to (count _route - 1) do { _length = _length + ((_route # (_i - 1)) distance2D (_route # _i)) };
private _deadline = time + 120 + _length / 4;          // generous: about a third of the speed limit
private _convoy = [_veh];
private _travel = [_veh, _route, _convoy, TRUCK_MAX_SPEED, false] spawn A3A_fnc_vehicleConvoyTravel;
waitUntil {
    sleep 2;
    _mapMarker setMarkerPos getPos _veh;
    _outcome = call _fnc_failReason;
    scriptDone _travel || { _outcome != "" } || { time > _deadline }
};
if (_veh in _convoy) then { _convoy deleteAt (_convoy find _veh) };      // stops the travel script if it is still running

//////////////
// Off-road //
//////////////

if (_outcome == "" && { _veh distance2D _sitePos > TRUCK_PARK_DIST }) then {
    { deleteWaypoint _x } forEachReversed waypoints _crewGroup;
    _driver doMove _sitePos;
    private _start = time;
    _deadline = time + 60 + (_veh distance2D _sitePos) / 3;
    waitUntil {
        sleep 2;
        _mapMarker setMarkerPos getPos _veh;
        _outcome = call _fnc_failReason;
        _veh distance2D _sitePos < TRUCK_PARK_DIST || { _outcome != "" } || { time > _deadline }
            || { time > _start + 10 && { unitReady _driver } }
    };
};
// Arrived means anywhere within the site radius, also for a truck that got stuck on the last stretch
if (_outcome == "stuck" && { call _fnc_atSite }) then { _outcome = "" };
if (_outcome == "" && { !(call _fnc_atSite) }) then { _outcome = "stuck" };

/////////////
// Upgrade //
/////////////

if (_outcome == "") then {
    if (alive _driver && { vehicle _driver == _veh }) then {
        doStop _driver;
        private _stopEnd = time + 10;
        waitUntil { sleep 0.5; abs speed _veh < 1 || { time > _stopEnd } || { !alive _veh } };
        _veh engineOn false;
    };
    [format [localize "STR_A3A_fn_siteUpgrades_truckArrived", _siteName, A3A_siteUpgradeTruckWait, _level]] call _fnc_hint;
    Info_2("Site upgrade truck reached %1 for level %2", _marker, _level);

    private _left = A3A_siteUpgradeTruckWait;
    private _paused = false;
    while { _left > 0 } do {
        sleep 1;
        _outcome = call _fnc_failReason;
        if (_outcome == "stuck") then { _outcome = "" };          // a parked truck needs no wheels to unload
        if (_outcome != "") exitWith {};
        _mapMarker setMarkerPos getPos _veh;
        private _enemyNear = [getPosATL _veh] call A3A_fnc_enemyNearCheck;
        if (_enemyNear isNotEqualTo _paused) then {
            _paused = _enemyNear;
            [format [localize (["STR_A3A_fn_siteUpgrades_truckResumed", "STR_A3A_fn_siteUpgrades_truckPaused"] select _paused), _siteName, _left]] call _fnc_hint;
        };
        if (!_paused) then { _left = _left - 1 };
    };
};

// The site may have changed under the truck (admin, another source of levels): only the ordered next level is installed
if (_outcome == "" && { [_marker, _level, false] call A3A_fnc_siteUpgradeRefusal != "" }) then { _outcome = "siteChanged" };

if (_outcome == "") then {
    [_marker, _level] call A3A_fnc_siteLevelSet;
    [format [localize "STR_A3A_fn_siteUpgrades_truckDone", _siteName, _level]] call _fnc_hint;
    Info_2("Site %1 raised to level %2 by its upgrade truck", _marker, _level);
} else {
    [format [localize ("STR_A3A_fn_siteUpgrades_truckLost_" + _outcome), _siteName, _level]] call _fnc_hint;
    Info_3("Site upgrade truck for level %1 of %2 lost: %3", _level, _marker, _outcome);
};

/////////////
// Cleanup //
/////////////

deleteMarker _mapMarker;
call _fnc_unregister;
if (alive _driver) then { deleteVehicle _driver };
if (alive _veh) then { { moveOut _x } forEach crew _veh; deleteVehicle _veh } else { _veh setVariable ["A3A_siteUpgradeTruck", nil, true] };
_outcome == "";

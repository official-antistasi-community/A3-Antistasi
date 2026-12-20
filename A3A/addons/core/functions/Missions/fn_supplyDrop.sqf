/*  "Mission" that uses an enemy plane to airdrop supplies

Scope: Server or HC
Environment: Spawned

Arguments:
    <POSITION> Attempted drop position
    <ARRAY> Contains [classname, amount] pairs of items to put in crate
    <GROUP> Patrol group to move towards the drop after the chute deploys
    <SIDE> Side to generate plane for
*/

#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params ["_targPos", "_gear", "_patrolGroup", "_side"];

// Not a real mission but we should have a task so everyone knows about it
private _taskText = localize "STR_A3A_fn_mission_supplydrop_text";
private _taskTitle = localize "STR_A3A_fn_mission_supplydrop_title";
private _taskIcon = "container";

private _taskId = "SupplyDrop" + str floor random 1000;
while { [_taskId] call BIS_fnc_taskExists } do { _taskId = "SupplyDrop" + str floor random 1000 };

[[teamPlayer,civilian],_taskId,[_taskText,_taskTitle,""],_targPos,false,0,true,_taskIcon,true] call BIS_fnc_taskCreate;

// Use a transport plane if possible
private _planeType = selectRandom (Faction(_side) get "vehiclesPlanesTransport");
if (isNil "_planeType") then { _planeType = selectRandom (Faction(_side) get "vehiclesHelisTransport") };
private _isHeli = _planeType isKindOf "Helicopter";
private _flightAlt = [500, 500] select _isHeli;         // too much drift above 500...

// Adjust drop position *partially* for current wind & drop altitude
// real drop speed is ~4.3m/s but the wind isn't reliable, so this is a better worst-case
// Removed for now, x/y velocity constrained instead
private _dropPos = _targPos;        //_targPos vectorAdd (wind vectorMultiply -_flightAlt / 10);

// Spawn transport plane or heli at airfield with usual crew (but no cargo)
private _airport = [_side, _dropPos] call A3A_fnc_availableBasesAir;
private _spawnPos = if (isNil "_airport") then { 
    Error("No airport found for supply drop");
    _dropPos getPos [5000, random 360];
} else {
    markerPos _airport;
};
_spawnPos set [2, _flightAlt];

private _plane = createVehicle [_planeType, _spawnPos, [], 0, "FLY"];     // FLY forces 100m alt
private _targDir = _spawnPos getDir _dropPos;
_plane setDir _targDir;
_plane setPosATL _spawnPos;                                           // setPosATL kills velocity
_plane setVelocityModelSpace [0, [100, 50] select _isHeli, 0];
_plane flyInHeight _flightAlt;
[_plane, _side, "legacy"] call A3A_fnc_AIVEHInit;

private _group = [_side, _plane] call A3A_fnc_createVehicleCrew;
_group deleteGroupWhenEmpty true;
{
    [_x, nil, false, "legacy"] call A3A_fnc_NATOinit; 
    _x disableAI "TARGET";
    _x disableAI "AUTOTARGET";
    _x setBehaviour "CARELESS";
} forEach units _group;

private _entryPos = _dropPos getPos [-100, _targDir];
private _exitPos = _dropPos getPos [300, _targDir];
{ _x set [2, _flightAlt] } forEach [_entryPos, _exitPos];

{ deleteWaypoint _x } forEachReversed waypoints _group;

private _wp = _group addWaypoint [_entryPos, 0];
_wp setWaypointSpeed "NORMAL";          // Blackfish cannot turn at limited?
private _wp1 = _group addWaypoint [_exitPos, 0];
_wp1 setWaypointSpeed "NORMAL";
private _wp2 = _group addWaypoint [_spawnPos, 0];
_wp2 setWaypointSpeed "FULL";
_wp2 setWaypointStatements ["true", "if !(local this) exitWith {}; deleteVehicle (vehicle this); {deleteVehicle _x} forEach thisList"];

private _createCrate = {
    params ["_spawnPosition", "_spawnVelocity", "_crashPenalty"];

    private _crate = createVehicle [A3A_faction_occ get "ammobox", _spawnPosition, [], 0, "CAN_COLLIDE"];
    _crate setVelocity _spawnVelocity;
    _crate allowDamage false;
    _crate setMass 1000;            // twice normal, just to increase fall rate and land closer to target

    // Add items. Might take a while, spawn to avoid fucking up the timings
    [_crate, _gear, _crashPenalty] spawn A3A_fnc_setCargoItems;

    _crate;
};

private _onCrateLanding = {
    params ["_crate"];
	private _smoke = "SmokeShellYellow_Infinite" createVehicle getPosATL _crate;
    _crate setVariable ["A3A_smoke", _smoke];

    // Get rid of the task and smoke if the box is deleted or loaded into a vehicle
    private _fnc_cleanup = {
        [(_this#0) getVariable "A3A_taskId", true, true] call BIS_fnc_deleteTask;
        deleteVehicle ((_this#0) getVariable "A3A_smoke");
    };
    _crate setVariable ["A3A_taskId", _taskId];
    _crate addEventHandler ["Attached", _fnc_cleanup];
    _crate addEventHandler ["Deleted", _fnc_cleanup];

    // Get rid of the task and smoke if items are removed from the box
    [_crate, load _crate, _fnc_cleanup] spawn {
        params ["_crate", "_initLoad", "_fnc_cleanup"];
        while {!isNull _crate} do {
            sleep 10;
            if (load _crate != _initLoad) then {
                [_crate] call _fnc_cleanup;
                break;
            };
        };
    };

	// Otherwise when destroyed, ammoboxes sink 100m underground and are never cleared up
	_crate addEventHandler ["Killed", { [_this#0] spawn { sleep 10; deleteVehicle (_this#0) } }];
    _crate allowDamage true;
    _crate enableRopeAttach true;
    [_crate] call A3A_Logistics_fnc_addLoadAction;

    // Adjust patrol for landing position. Patrol heads home once the crate is gone
    [_patrolGroup, "Patrol_Area", 0, 100, 100, true, getPosATL _crate] call A3A_fnc_patrolLoop;
    [_patrolGroup, _crate] spawn {
        params ["_patrolGroup", "_crate"];
        private _initPos = getPosATL _crate;
        waitUntil {sleep 30; _crate distance2d _initPos > 300};
       	[_patrolGroup] spawn A3A_fnc_enemyReturnToBase;
    };
};

waitUntil {sleep 1; (currentWaypoint _group > 0) || (!alive _plane) || (!canMove _plane)};

if (currentWaypoint _group > 0) then
{
    // drop the fucking box
    private _crate = [_plane modelToWorld [0,-10,-10], (velocity _plane vectorMultiply 0.5), false] call _createCrate;

    sleep 3;

    // parachute deploy
    private _parachute = createVehicle ["B_Parachute_02_F", getPosATL _crate, [], 0, "CAN_COLLIDE"];
    _crate attachTo [_parachute, [0, 0, 0]];

    // Now the patrol can see the parachute, send them in the right direction
    [_patrolGroup, "Patrol_Area", 0, 200, -1, true, _targPos] call A3A_fnc_patrolLoop;

    // Now wait for the crate to hit the ground
    sleep 5;
    waitUntil {
        sleep 1;
        private _pvel = velocity _parachute;
        _parachute setVelocity [-1 max _pvel#0 min 1, -1 max _pvel#1 min 1, _pvel#2];          // clamp x/y velocity
        _pvel#2 > -0.1;
    };
    sleep 3;
    detach _parachute;
    deleteVehicle _parachute;

    waitUntil {sleep 1; _crate getVariable ["A3A_cargoLoaded", false]};

    // Crate has landed
    [_crate] call _onCrateLanding;
} else {
    // Patrol saw the aircraft get shot down
    [_patrolGroup, "Patrol_Area", 0, 200, -1, true, (getPosATL _plane vectorMultiply [1, 1, 0])] call A3A_fnc_patrolLoop;

    // Wait for aircraft to collide with the ground
    waitUntil {sleep 1; ((getPosATL _plane)#2 < 10 && (velocity _plane)#2 < 1)};

    sleep 1;

    private _crashedAt = getPosATL _plane;
    private _crateSpawnAt = [_crashedAt, 40, 100, 20, 20] call A3A_fnc_findEmptyPos;
    if (_crateSpawnAt isEqualTo []) then { _crateSpawnAt = _crashedAt vectorAdd [random 40, random 40, 10] };

    if (surfaceIsWater _crateSpawnAt) then {
        // Shipment lost if aircraft crashes into water
        [_taskId, "FAILED", true] call BIS_fnc_taskSetState;
        _taskId spawn { sleep 30; [_this, true, true] call BIS_fnc_deleteTask };
    } else {
        // Update task info
        private _newDescription = localize "STR_A3A_fn_mission_supplydrop_shotdown_text";
        private _newTitle = localize "STR_A3A_fn_mission_conv_gunshop_title";
        [_taskId, [_newDescription, _newTitle, ""]] call BIS_fnc_taskSetDescription;
        [_taskId, _crashedAt] call BIS_fnc_taskSetDestination;
        [_taskId, "ASSIGNED", true] call BIS_fnc_taskSetState;

        // Create crate
        private _crate = [_crateSpawnAt, [0, 0, 0], true] call _createCrate;

        waitUntil {sleep 1; _crate getVariable ["A3A_cargoLoaded", false]};

        [_crate] call _onCrateLanding;
    };
};

// Somewhat lazy plane cleanup
[_group] spawn A3A_fnc_groupDespawner;
[_plane] spawn A3A_fnc_vehDespawner;

// Sets up the vars that a new unit needs to work as a player, the "respawn-persistent" stuff that isnt actually persistent because of how we do SP respawns
// Mostly yoinked from initClient and onPlayerRespawn
// Basically includes everything that doesnt get carried over on respawn, so what we can run when a new unit is placed down

#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

player addEventHandler ["GetInMan", {
    params ["_unit", "_role", "_veh", "_turret"];
    _exit = false;
    if !([player] call A3A_fnc_isMember) then {
        if (!isNil {_veh getVariable "A3A_locked"}) then {
            _owner = _veh getVariable "ownerX";
            if ({getPlayerUID _x == _owner} count (units group player) == 0) then {
                [localize "STR_A3A_fn_init_initclient_warning", localize "STR_A3A_fn_init_initclient_vehlocked"] call A3A_fnc_customHint;
                moveOut _unit;
                _exit = true;
            };
        };
    };
    if (!_exit) then {
        if ((typeOf _veh) in undercoverVehicles) then {
            if !(_veh getVariable ["A3A_reported", false]) then {
                if !(isNil {_veh getVariable "undercoverRammingHandle"}) exitWith {};

                private _handle = _veh addEventHandler ["EpeContactStart", { 
                    if !(alive _hitObject) exitWith {};

                    private _veh = _this select 0;
                    if ((speed _veh) < 10) exitWith {};

                    private _hitObject = _this select 1;
                    private _sideOfHit = _hitObject getVariable ["ownerSide", side _hitObject];
                    if ((_sideOfHit isNotEqualTo Invaders) && (_sideOfHit isNotEqualTo Occupants)) exitWith {};

                    if !(_hitObject isKindOf "LandVehicle") exitWith {};

                    _veh setVariable ["A3A_reported", true, true];
                    _veh removeEventHandler [_thisEvent, _thisEventHandler];
                    _veh setVariable ["undercoverRammingHandle", nil];
                }];
                _veh setVariable ["undercoverRammingHandle", _handle];

                [] spawn A3A_fnc_goUndercover;
            };
        };
        if (_veh isKindOf "Air") then {
            Debug_2("Installing airspace control for player %1, vehicle %2", _unit, typeof _veh);
            private _handle = [_unit, _veh] spawn A3A_fnc_airspaceControl;
            _unit setVariable ["airspaceControlHandle", _handle];
        };
    };
}];

player addEventHandler ["GetOutMan", {
    params ["_unit", "_role", "_veh", "_turret"];
    Debug_2("Terminating airspace control for player %1, vehicle %2", _unit, typeof _veh);
    private _handle = _unit getVariable ["airspaceControlHandle", scriptNull];
    if (!isNull _handle) then { terminate _handle };
}];

player addEventHandler ["Killed", {
    [-1, 0] remoteExecCall ["A3A_fnc_resourcesFIA", 2];
}];

// Prevent players getting shot by their own AIs. EH is respawn-persistent
player addEventHandler ["HandleRating", {0}];
params ["_unit"];

if (!local _unit) exitWith {};
if (_unit getVariable "respawning") exitWith {};
if (_unit != _unit getVariable ["owner",_unit]) exitWith {};
if (!isPlayer _unit) exitWith {};

_unit setVariable ["respawning",true];
removeAllUserActionEventHandlers ["A3A_core_respawn", "Activate"];
removeAllUserActionEventHandlers ["A3A_core_selfRevive", "Activate"];
private _layer = ["A3A_infoCenter"] call BIS_fnc_rscLayer;
["Respawning",0,0,15,0,0,_layer] spawn bis_fnc_dynamicText;

if (captive _unit) then {_unit setCaptive false};
if (isMultiplayer) exitWith {_unit setVariable ["respawning",false]; _unit setDamage 1;};

_unit spawn {
    sleep 15;
    private _group = group _this;
    private _identity = createHashMapFromArray [
        ["firstName", name _this],
        ["face", face _this], 
        ["speaker", speaker _this],
        ["pitch", pitch _this]
    ];
    private _newPlayer = [_group, "a3a_unit_player", getMarkerPos "respawn_guerrila", [],0, "NONE", _identity] call A3A_fnc_createUnit;
    selectPlayer _newPlayer;
    private _tasks = _this call BIS_fnc_tasksUnit;
    { [_x, false] call BIS_fnc_taskSetCurrent } forEach _tasks;
    [_this] joinSilent grpNull;
    _newPlayer joinAsSilent [_group, 1];
    [_newPlayer] call A3A_fnc_initRevive;
    private _module = allCurators#0;
    unassignCurator _module;
    _newPlayer assignCurator _module;
    call A3A_fnc_newPlayerSetup;
    [_newPlayer, _this] call A3A_fnc_onPlayerRespawn;
    _this setDamage 1;
    _this setVariable ["respawning",false];
    [] spawn A3A_fnc_briefing;
};

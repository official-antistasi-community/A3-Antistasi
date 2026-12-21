/*
Maintainer: Shoter
    Server part of the Rearm button of the High Command squad view (Commander tab): rearms the squad's soldiers
    and vehicles that are at the HQ from the faction munitions reserve and tells the player what it cost.
    Soldiers are served first, then the vehicles. When the reserve does not cover everything the squad gets
    what the reserve has. See A3A_fnc_hcSquadRearmPlan for what is rearmed and how it is priced.

Arguments:
    <GROUP> High Command squad
    <OBJECT> Player who pressed the button, gets the result as a hint [DEFAULT = objNull]

Return Value:
    <ARRAY<SCALAR,SCALAR>> Munitions spent on soldiers and on vehicles

Scope: Server
Environment: Scheduled
Public: No
Dependencies: A3A_fnc_hcSquadRearmPlan, A3A_fnc_rearmUnitApply, A3A_fnc_garageServiceVehicle, A3A_fnc_suppliesFIA

Example:
    [_group, player] remoteExec ["A3A_fnc_hcSquadRearm", 2];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if !(isServer) exitWith { Error("Attempted to call server function as non-server"); [0, 0] };
params [["_group", grpNull, [grpNull]], ["_player", objNull, [objNull]]];
if (isNull _group or {side _group != teamPlayer}) exitWith { [0, 0] };

// The soldiers get their magazines on their owner's machine a moment later. A second request in that time
// would still see the old magazines and pay for them again
if (time - (_group getVariable ["A3A_rearmTime", -10]) < 5) exitWith { [0, 0] };
_group setVariable ["A3A_rearmTime", time];

([_group] call A3A_fnc_hcSquadRearmPlan) params ["_infantry", "_infantryCost", "_vehicles", "_vehicleCost"];
private _short = (server getVariable ["ammoFIA", 0]) < ceil (_infantryCost + _vehicleCost);

// Reading and paying in one unscheduled block, two rearms cannot spend the same munitions
private _infantrySpent = 0;
isNil {
    private _points = server getVariable ["ammoFIA", 0];
    private _pointsAtStart = _points;
    {
        _x params ["_unit", "_mags"];
        private _targets = [];
        {
            _x params ["_mag", "_have", "_missing", "_price"];
            private _affordable = if (_price <= 0) then { _missing } else { floor (_points / _price) };
            private _buy = _missing min _affordable;
            if (_buy <= 0) then { continue };
            _points = _points - _buy * _price;
            _targets pushBack [_mag, _have + _buy];
        } forEach _mags;
        // Inventory commands need the unit to be local
        if (_targets isNotEqualTo []) then { [_unit, _targets] remoteExecCall ["A3A_fnc_rearmUnitApply", _unit] };
    } forEach _infantry;

    // Whole munitions only, rounded up
    _infantrySpent = (ceil (_pointsAtStart - _points)) min _pointsAtStart;
    if (_infantrySpent > 0) then { [0, -_infantrySpent] call A3A_fnc_suppliesFIA };
};

private _vehicleSpent = 0;
{
    ([_x, false, true, objNull, 0] call A3A_fnc_garageServiceVehicle) params ["", "_ammoSpent"];
    _vehicleSpent = _vehicleSpent + _ammoSpent;
} forEach _vehicles;

if (!isNull _player) then {
    private _lines = [];
    if (_infantrySpent > 0) then { _lines pushBack format [localize "STR_A3A_fn_hcSquadRearm_infantry", _infantrySpent] };
    if (_vehicleSpent > 0) then { _lines pushBack format [localize "STR_A3A_fn_hcSquadRearm_vehicles", _vehicleSpent] };
    if (_lines isEqualTo [] and !_short) then { _lines pushBack localize "STR_A3A_fn_hcSquadRearm_nothing" };
    if (_short) then { _lines pushBack localize "STR_A3A_fn_garageService_ammoShort" };
    [localize "STR_A3A_fn_hcSquadRearm_title", _lines joinString "<br/>"] remoteExecCall ["A3A_fnc_customHint", _player];
};

Info_3("Rearm of HC squad %1: %2 munitions for soldiers, %3 for vehicles", groupId _group, _infantrySpent, _vehicleSpent);
[_infantrySpent, _vehicleSpent];

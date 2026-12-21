#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params ["_unit"];

_unit addEventHandler ["Killed", A3A_fnc_rebelUnitKilledEH];
_unit setVariable ["A3A_killedEH", true];

// Rebel AI never turn renegade: start with spare rating, then ignore every engine rating change.
// Without this a few friendly, civilian or captive kills drop the unit below -2000 and its own side shoots it.
// addRating has to run before the handler is added, the handler would zero it too.
_unit addRating 1000;
_unit addEventHandler ["HandleRating", {0}];
// TODO: delete EH needed as well? marginal

[_unit] call A3A_fnc_initRevive;
_unit setVariable ["spawner", true, true];

_unit allowFleeing 0;
private _typeX = _unit getVariable "unitType";
private _skill = (0.1 + 0.1*A3A_rebelSkillMul + 0.015 * skillFIA);
_unit setSkill _skill;

if (_typeX isEqualTo FactionGet(reb,"unitSL")) then {
	_unit setskill ["courage",_skill + 0.2];
	_unit setskill ["commanding",_skill + 0.2];
};
if (_typeX isEqualTo FactionGet(reb,"unitSniper")) then {
	_unit setskill ["aimingAccuracy",_skill + 0.2];
	_unit setskill ["aimingShake",_skill + 0.2];
};

_unit setUnitTrait ["camouflageCoef",0.8];
_unit setUnitTrait ["audibleCoef",0.8];

// FIAinit is called for liberated refugees/hostages. Don't equip them.
if !(_typeX isEqualTo FactionGet(reb,"unitUnarmed")) then {
	[_unit, [0,1] select (leader _unit != player)] call A3A_fnc_equipRebel;
};
// Rounds per magazine type the soldier starts with. The Rearm button of the High Command squad view fills him
// back up to this (A3A_fnc_hcSquadRearmPlan)
private _startAmmo = createHashMap;
{ _startAmmo set [_x # 0, (_startAmmo getOrDefault [_x # 0, 0]) + (_x # 1)] } forEach magazinesAmmoFull _unit;
_unit setVariable ["A3A_rearmLoadout", _startAmmo, true];
_unit selectWeapon (primaryWeapon _unit);

if (player == leader _unit) then {
	_unit setVariable ["owner", player, true];
	if (captive player) then {[_unit] spawn A3A_fnc_undercoverAI};
};

/*
	// move this code to initClient?
	_unit setVariable ["rearming",false];
	if ((!haveRadio) and !(A3A_hasIFA)) then {
		while {alive _unit} do {
			sleep 10;
			if (([player] call A3A_fnc_hasRadio) && (_unit call A3A_fnc_hasARadio)) exitWith {_unit groupChat format ["This is %1, radiocheck OK",name _unit]}; //TODO: Obsolete?
			if (unitReady _unit) then {
				if ((alive _unit) and (_unit distance (getMarkerPos respawnTeamPlayer) > 50) and (_unit distance leader group _unit > 500) and ((vehicle _unit == _unit) or ((typeOf (vehicle _unit)) in arrayCivVeh))) then {
					["", format [localize "STR_A3A_fn_reinf_FIAinit_lost", name _unit]] call A3A_fnc_customHint;
					[_unit] join stragglers;
					if ((vehicle _unit isKindOf "StaticWeapon") or (isNull (driver (vehicle _unit)))) then {unassignVehicle _unit; [_unit] orderGetIn false};
					_unit doMove position player;
					private _timeX = time + 900;
					waitUntil {sleep 1;(!alive _unit) or (_unit distance player < 500) or (time > _timeX)};
					if ((_unit distance player >= 500) and (alive _unit)) then {_unit setPos (getMarkerPos respawnTeamPlayer)};
					[_unit] join group player;
				};
			};
		};
	};
*/
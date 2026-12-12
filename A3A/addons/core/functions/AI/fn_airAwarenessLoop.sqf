/*
Maintainer: Shoter
    Keeps anti-air AI informed about hostile aircraft. Every 10 seconds each local AA unit is told
    about every hostile, crewed aircraft within 5 km at full knowledge, for all three sides.

    AA units are AI carrying an anti-air launcher, and AI gunners of AA statics and AA vehicles
    (the staticAA and vehiclesAA lists of all factions). Knowledge is shared inside the group by the engine.

    Only hostile aircraft are revealed. An empty aircraft or one flown by an undercover (captive) crew
    counts as civilian and is skipped, so this never raises knowsAbout on an undercover player.

    The current aircraft list is kept in A3A_airUnits (machine-local, refreshed every pass, parachutes excluded).
    reveal only works where the unit is local, so the loop runs on the server, on headless clients
    and on player machines (for the player's own AI).

Arguments:
    None

Return Value:
    Nothing, never returns

Scope: Server, HCs and clients, once per machine
Environment: Scheduled
Public: No

Example:
    [] spawn A3A_fnc_airAwarenessLoop;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

#define AIR_AWARENESS_RANGE 5000
#define AIR_AWARENESS_INTERVAL 10
#define AIR_AWARENESS_KNOWLEDGE 4

if (!isNil "A3A_airAwarenessRunning") exitWith {};
A3A_airAwarenessRunning = true;
A3A_airUnits = [];

waitUntil { sleep 1; !isNil "A3A_faction_all" and !isNil "teamPlayer" };

private _aaVehicleTypes = createHashMap;
{ _aaVehicleTypes set [_x, true] } forEach (FactionGet(all,"staticAA") + FactionGet(all,"vehiclesAA"));

Info_1("Air awareness loop started, %1 AA vehicle types", count _aaVehicleTypes);

while {true} do
{
    sleep AIR_AWARENESS_INTERVAL;

    // [include, exclude, includeCrews, excludeDead]
    A3A_airUnits = entities [["Air"], ["ParachuteBase"], false, true];
    private _crewedAir = A3A_airUnits select { crew _x findIf { alive _x } != -1 };
    if (_crewedAir isEqualTo []) then { continue };

    private _aaUnits = allUnits select {
        local _x and { !isPlayer _x } and {
            private _veh = objectParent _x;
            (!isNull _veh and { _x == gunner _veh } and { typeOf _veh in _aaVehicleTypes })
            or { secondaryWeapon _x call A3A_fnc_isAALauncher }
        }
    };
    if (_aaUnits isEqualTo []) then { continue };

    // Hostile aircraft per side, built once per pass
    private _hostileAirBySide = createHashMap;
    {
        private _unit = _x;
        private _side = side group _unit;
        private _hostileAir = _hostileAirBySide get _side;
        if (isNil "_hostileAir") then {
            _hostileAir = _crewedAir select { _side getFriend side _x < 0.6 };
            _hostileAirBySide set [_side, _hostileAir];
        };
        {
            _unit reveal [_x, AIR_AWARENESS_KNOWLEDGE];
        } forEach (_hostileAir inAreaArray [getPosATL _unit, AIR_AWARENESS_RANGE, AIR_AWARENESS_RANGE]);
    } forEach _aaUnits;
};

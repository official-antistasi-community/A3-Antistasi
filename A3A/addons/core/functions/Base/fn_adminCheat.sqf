/*
Maintainer: Shoter
    Admin cheats of the Cheat Menu subtab of the Admin tab (Battle Menu). One action per call:
    - "money": sets the faction money to the value, clamped to 0 to 1 000 000.
    - "hr": sets the faction HR to the value, clamped to 0 to 1000.
    - "factories": finishes the build at every working factory and delivers what fits into the garage.
      It runs one production tick (A3A_fnc_factoryBuildTick) with every build one tick from done, so the
      rules of a tick hold: a destroyed factory keeps its build (it finishes on the first tick after the
      repair) and vehicles wait in the delivery queue while the garage is full.
    - "junkyard": finishes every running repair in the junkyard repair shop, like A3A_fnc_junkyardRepairAdminFinish.
      The repaired vehicles get the normal buy window from now on.
    The admin who asked gets the result as a hint.

Arguments:
    <STRING> Action: "money", "hr", "factories" or "junkyard"
    <SCALAR> New amount for "money" and "hr", unused otherwise [DEFAULT = 0]

Return Value:
    Nothing

Scope: Server, Global Effect
Environment: Unscheduled
Public: No
Dependencies:
    A3A_fnc_factoryBuildTick, A3A_fnc_junkyardClock, A3A_fnc_statistics, A3A_fnc_customHint

Example:
    ["money", 50000] remoteExecCall ["A3A_fnc_adminCheat", 2];

License: APL-ND
*/

#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if (!isServer) exitWith { Error("Miscalled server-only function") };

params [["_action", "", [""]], ["_value", 0, [0]]];

// Only logged-in or voted admins, plus the player of a hosted or singleplayer game (see A3A_fnc_adminTakeOverSite)
private _client = [clientOwner, remoteExecutedOwner] select (isRemoteExecuted && {remoteExecutedOwner > 0});
private _isAdmin = (hasInterface && {_client == clientOwner}) || {admin _client != 0};
if (!_isAdmin) exitWith { Error_2("Cheat %1 requested by non-admin machine %2", _action, _client) };

private _result = "";
switch (_action) do
{
    case ("money"):
    {
        _value = ((round _value) max 0) min 1000000;
        server setVariable ["resourcesFIA", _value, true];
        [] remoteExec ["A3A_fnc_statistics", [teamPlayer, civilian]];
        _result = format [localize "STR_antistasi_dialogs_main_admin_cheat_money_done", _value toFixed 0];
    };

    case ("hr"):
    {
        _value = ((round _value) max 0) min 1000;
        server setVariable ["hr", _value, true];
        [] remoteExec ["A3A_fnc_statistics", [teamPlayer, civilian]];
        _result = format [localize "STR_antistasi_dialogs_main_admin_cheat_hr_done", _value toFixed 0];
    };

    case ("factories"):
    {
        if (isNil "A3A_factoryBuilds") exitWith { _result = localize "STR_antistasi_dialogs_main_admin_cheat_not_ready" };
        private _before = count A3A_factoryBuilds;
        { (A3A_factoryBuilds get _x) set [1, 1] } forEach keys A3A_factoryBuilds;
        private _delivered = [] call A3A_fnc_factoryBuildTick;
        _result = format [localize "STR_antistasi_dialogs_main_admin_cheat_factories_done",
            _before - count A3A_factoryBuilds, count A3A_factoryBuilds, count _delivered, count A3A_factoryDeliveryQueue];
    };

    case ("junkyard"):
    {
        if (isNil "A3A_junkyardRepairs") exitWith { _result = localize "STR_antistasi_dialogs_main_admin_cheat_not_ready" };
        private _now = call A3A_fnc_junkyardClock;
        private _finished = 0;
        {
            if (_x#4 <= _now) then { continue };
            _x set [4, _now];
            _x set [5, _now + A3A_junkyardRepairBuyWindow];
            _finished = _finished + 1;
        } forEach A3A_junkyardRepairs;
        publicVariable "A3A_junkyardRepairs";
        _result = format [localize "STR_antistasi_dialogs_main_admin_cheat_junkyard_done", _finished];
    };

    default { Error_1("Unknown cheat: %1", _action) };
};
if (_result isEqualTo "") exitWith {};

Info_3("Admin cheat %1 by machine %2: %3", _action, _client, _result);
[localize "STR_antistasi_dialogs_main_admin_cheat_title", _result] remoteExecCall ["A3A_fnc_customHint", _client];

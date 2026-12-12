/*
Maintainer: Shoter
    Handles the Cheat Menu subtab of the Admin tab: set the faction money or HR, finish every factory build
    and finish every junkyard repair. The server does the work and checks the admin again (A3A_fnc_adminCheat).

Arguments:
    <STRING> Mode
    <ARRAY<ANY>> Array of params for the mode when applicable.

Return Value:
    Nothing

Scope: Clients, Local Arguments, Local Effect
Environment: Unscheduled
Public: No
Dependencies:
    A3A_fnc_adminCheat

Example:
    ["update"] call FUNC(adminCheatTab);

License: APL-ND

*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\dialogues\textures.inc"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_mode","update"], ["_params",[]]];

private _display = findDisplay A3A_IDD_MAINDIALOG;
if (isNull _display) exitWith {};

// Reads an edit box as a whole number within the limits and writes the cleaned up number back
private _fnc_amount = {
    params ["_idc", "_max"];
    private _edit = _display displayCtrl _idc;
    private _amount = ((round parseNumber ctrlText _edit) max 0) min _max;
    _edit ctrlSetText (_amount toFixed 0);
    _amount;
};

switch (_mode) do
{
    case ("update"):
    {
        Trace("Updating admin Cheat Menu tab");
        // Back button returns to the admin tab
        private _backButton = _display displayCtrl A3A_IDC_MAINDIALOGBACKBUTTON;
        _backButton ctrlRemoveAllEventHandlers "MouseButtonClick";
        _backButton ctrlAddEventHandler ["MouseButtonClick", {
            ["switchTab", ["admin"]] call FUNC(mainDialog);
        }];
        _backButton ctrlShow true;

        // Start from what the faction has now
        (_display displayCtrl A3A_IDC_ADMINCHEATMONEYEDIT) ctrlSetText ((((server getVariable ["resourcesFIA", 0]) max 0) min 1000000) toFixed 0);
        (_display displayCtrl A3A_IDC_ADMINCHEATHREDIT) ctrlSetText ((((server getVariable ["hr", 0]) max 0) min 1000) toFixed 0);
    };

    case ("setMoney"):
    {
        private _amount = [A3A_IDC_ADMINCHEATMONEYEDIT, 1000000] call _fnc_amount;
        ServerInfo_1("Admin cheat: faction money set to %1", _amount);
        ["money", _amount] remoteExecCall ["A3A_fnc_adminCheat", 2];
    };

    case ("setHr"):
    {
        private _amount = [A3A_IDC_ADMINCHEATHREDIT, 1000] call _fnc_amount;
        ServerInfo_1("Admin cheat: faction HR set to %1", _amount);
        ["hr", _amount] remoteExecCall ["A3A_fnc_adminCheat", 2];
    };

    case ("completeFactories"):
    {
        ServerInfo("Admin cheat: finish all factory builds");
        ["factories"] remoteExecCall ["A3A_fnc_adminCheat", 2];
    };

    case ("repairJunkyard"):
    {
        ServerInfo("Admin cheat: finish all junkyard repairs");
        ["junkyard"] remoteExecCall ["A3A_fnc_adminCheat", 2];
    };

    default {
        Error_1("Admin Cheat Menu tab mode does not exist: %1", _mode);
    };
};

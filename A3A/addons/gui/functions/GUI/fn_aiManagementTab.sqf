/*
Maintainer: Caleb Serafin, DoomMetal
    Handles updating and controls on the AI Management tab of the Main dialog.

Arguments:
    <STRING> Mode
    <ARRAY<ANY>> Array of params for the mode when applicable. Params for specific modes are documented in the modes.

Return Value:
    Nothing

Scope: Clients, Local Arguments, Local Effect
Environment: Scheduled for control changes / Unscheduled for update
Public: No
Dependencies:
    None

Example:
    ["update"] call FUNC(aiManagementTab);

License: APL-ND

*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\dialogues\textures.inc"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params[["_mode","onLoad"], ["_params",[]]];

// The one vehicle all the given units sit in. objNull when the list is empty, someone is on foot or they are spread over several vehicles.
private _fnc_sharedVehicle = {
    params ["_units"];
    if (_units isEqualTo [] || {_units findIf {isNull objectParent _x} != -1}) exitWith {objNull};
    private _veh = objectParent (_units#0);
    if (_units findIf {objectParent _x != _veh} != -1) exitWith {objNull};
    if (alive _veh) then {_veh} else {objNull}
};

switch (_mode) do
{
    case ("update"):
    {
        Trace("Updating AI Management Tab");
        // Show back button
        private _display = findDisplay A3A_IDD_MAINDIALOG;
        if (isNull _display) exitWith {};
        private _backButton = _display displayCtrl A3A_IDC_MAINDIALOGBACKBUTTON;
        _backButton ctrlRemoveAllEventHandlers "MouseButtonClick";
        _backButton ctrlAddEventHandler ["MouseButtonClick", {
            ["switchTab", ["player"]] call FUNC(mainDialog);
        }];
        _backButton ctrlShow true;

        // Get list of AI group members
        _aisInGroup = [];
        {
            if (!isPlayer _x) then {_aisInGroup pushBackUnique _x};
        } forEach units group player;

        // Update AI listBox
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        lbClear _aiListBox;

        // If there are no AI just add a message and disable the listBox
        if (count _aisInGroup < 1) then {
            // This should not happen, the button on the playertab is disabled if you have no AI
            _aiListBox ctrlEnable false;
            _aiListBox lbAdd localize "STR_A3A_fn_GUI_aiManaagement_noAI";
        } else {
            // Else add units to the listbox
            _aiListBox ctrlEnable true;
            {
                _index = _aiListBox lbAdd name _x;
                _netId = netId _x;
                Trace_1("Adding unit: %1", _netId);
                _aiListBox lbSetData [_index, _netId];
            } forEach _aisInGroup;
        };

        // If any units are selected on the command bar select those in the list
        {
            _netId = netID _x;
            Trace_1("Selecting unit: %1", _netId);
            _lbSize = lbSize _aiListBox;
            for "_i" from 0 to (_lbSize - 1) do
            {
                _listNetId = _aiListBox lbData _i;
                Trace_2("LB netID: %1, Sel netId: %2", _listNetId, _netId);
                if (_listNetId isEqualTo _netId) then
                {
                    _aiListBox lbSetSelected [_i, true];
                };
            };
        } forEach groupSelectedUnits player;

        ["aiListBoxSelectionChanged"] call FUNC(aiManagementTab);
    };

    case ("clearAIListboxSelection"):
    {
        private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        _lbSize = lbSize _aiListBox;
        for "_i" from 0 to _lbSize - 1 do
        {
            _aiListBox lbSetSelected [_i, false];
        };

        // Update Selection
        ["aiListBoxSelectionChanged"] spawn FUNC(aiManagementTab);
    };

    case ("aiListBoxSelectionChanged"):
    {
        // Needs scheduled environment

        private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;

        // Disable remote control button if more than 1 AI is selected
        private _aiControlButton = _display displayCtrl A3A_IDC_AICONTROLBUTTON;
        private _aiControlIcon = _display displayCtrl A3A_IDC_AICONTROLICON;
        private _aiDismissButton = _display displayCtrl A3A_IDC_AIDISMISSBUTTON;
        private _aiDismissIcon = _display displayCtrl A3A_IDC_AIDISMISSICON;
        private _convertToSquadButton = _display displayCtrl A3A_IDC_AICONVERTTOSQUADBUTTON;
        private _convertToSquadIcon = _display displayCtrl A3A_IDC_AICONVERTTOSQUADICON;
        _lbSelection = lbSelection _aiListBox;
        Trace_1("AI LB selection changed: %1", _lbSelection);
        private _unitList = _lbSelection apply {objectFromNetId (_aiListBox lbData _x)};
        private _hasPetros = (petros in _unitList);
        if (count _lbSelection == 1 && !(_hasPetros)) then
        {
            _aiControlButton ctrlEnable true;
            _aiControlButton ctrlSetTooltip "";
            _aiControlIcon ctrlSetTextColor ([A3A_COLOR_WHITE] call FUNC(configColorToArray));
            _aiDismissButton ctrlSetTooltip "";
            _aiDismissButton ctrlEnable true;
            _convertToSquadButton ctrlSetTooltip "";
            _convertToSquadButton ctrlEnable true;
            _aiDismissIcon ctrlSetTextColor ([A3A_COLOR_WHITE] call FUNC(configColorToArray));
            _convertToSquadIcon ctrlSetTextColor ([A3A_COLOR_WHITE] call FUNC(configColorToArray));
        } else {
            _aiControlButton ctrlEnable false;
            if (_hasPetros) then {
                private _noPetrosText = localize "STR_antistasi_dialogs_main_ai_management_no_ai_control_tooltip_petros";
                _aiControlButton ctrlSetTooltip _noPetrosText;

                _aiDismissButton ctrlEnable false;
                _aiDismissButton ctrlSetTooltip _noPetrosText;

                _convertToSquadButton ctrlEnable false;
                _convertToSquadButton ctrlSetTooltip _noPetrosText;

                _aiDismissIcon ctrlSetTextColor ([A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray));
                _convertToSquadIcon ctrlSetTextColor ([A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray));
            } else {
                _aiControlButton ctrlSetTooltip localize "STR_antistasi_dialogs_main_ai_management_no_ai_control_tooltip";
            };
            _aiControlIcon ctrlSetTextColor ([A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray));
        };

        // Scrap / retrieve nearest wreck: any number of selected AI, but not Petros
        private _canScrap = count _lbSelection > 0 && !_hasPetros;
        {
            _x params ["_button", "_icon", "_tooltipKey"];
            _button ctrlEnable _canScrap;
            _button ctrlSetTooltip localize (if (_canScrap) then { _tooltipKey } else {
                ["STR_antistasi_dialogs_main_ai_management_select_ai_tooltip", "STR_antistasi_dialogs_main_ai_management_no_ai_control_tooltip_petros"] select _hasPetros
            });
            _icon ctrlSetTextColor ([[A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray), [A3A_COLOR_WHITE] call FUNC(configColorToArray)] select _canScrap);
        } forEach [
            [_display displayCtrl A3A_IDC_AISCRAPBUTTON, _display displayCtrl A3A_IDC_AISCRAPICON, "STR_antistasi_dialogs_main_ai_management_scrap_tooltip"],
            [_display displayCtrl A3A_IDC_AIRETRIEVEBUTTON, _display displayCtrl A3A_IDC_AIRETRIEVEICON, "STR_antistasi_dialogs_main_ai_management_retrieve_tooltip"]
        ];

        // Rearm vehicle: the selected AI (driver, gunner, ...) must all sit in the same vehicle
        private _rearmVehButton = _display displayCtrl A3A_IDC_AIREARMVEHBUTTON;
        private _canRearmVeh = !isNull ([_unitList] call _fnc_sharedVehicle);
        _rearmVehButton ctrlEnable _canRearmVeh;
        _rearmVehButton ctrlSetTooltip localize (["STR_antistasi_dialogs_main_ai_management_rearm_vehicle_select_tooltip", "STR_antistasi_dialogs_main_ai_management_rearm_vehicle_tooltip"] select _canRearmVeh);
        (_display displayCtrl A3A_IDC_AIREARMVEHICON) ctrlSetTextColor ([[A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray), [A3A_COLOR_WHITE] call FUNC(configColorToArray)] select _canRearmVeh);

        // If none are selected, disable all the other buttons
        private _aiAutoLootButton = _display displayCtrl A3A_IDC_AIAUTOLOOTBUTTON;
        private _aiAutoLootIcon = _display displayCtrl A3A_IDC_AIAUTOLOOTICON;
        private _aiAutoHealButton = _display displayCtrl A3A_IDC_AIAUTOHEALBUTTON;
        private _aiAutoHealIcon = _display displayCtrl A3A_IDC_AIAUTOHEALICON;
        if (count _lbSelection > 0) then {
            _aiAutoLootButton ctrlEnable true;
            _aiAutoLootButton ctrlSetTooltip "";
            _aiAutoLootIcon ctrlSetTextColor ([A3A_COLOR_WHITE] call FUNC(configColorToArray));
            _aiAutoHealButton ctrlEnable true;
            _aiAutoHealButton ctrlSetTooltip "";
            _aiAutoHealIcon ctrlSetTextColor ([A3A_COLOR_WHITE] call FUNC(configColorToArray));
            if (player isNotEqualTo theBoss) then {
                _convertToSquadButton ctrlEnable false;
                _convertToSquadButton ctrlSetTooltip "You must be command to convert units to squads";
                _convertToSquadIcon ctrlSetTextColor ([A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray));
            };
        } else {
            _aiDismissButton ctrlEnable false;
            _aiDismissButton ctrlSetTooltip localize "STR_antistasi_dialogs_main_ai_management_select_ai_tooltip";
            _aiDismissIcon ctrlSetTextColor ([A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray));
            _aiAutoLootButton ctrlEnable false;
            _aiAutoLootButton ctrlSetTooltip localize "STR_antistasi_dialogs_main_ai_management_select_ai_tooltip";
            _aiAutoLootIcon ctrlSetTextColor ([A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray));
            _aiAutoHealButton ctrlEnable false;
            _aiAutoHealButton ctrlSetTooltip localize "STR_antistasi_dialogs_main_ai_management_select_ai_tooltip";
            _aiAutoHealIcon ctrlSetTextColor ([A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray));
            _convertToSquadButton ctrlEnable false;
            _convertToSquadButton ctrlSetTooltip localize "STR_antistasi_dialogs_main_ai_management_select_ai_tooltip";
            _convertToSquadIcon ctrlSetTextColor ([A3A_COLOR_BUTTON_BACKGROUND_DISABLED] call FUNC(configColorToArray));
        };
    };

    case ("aiControlButtonClicked"):
    {
        private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        private _unit = objectFromNetId (_aiListBox lbData ((lbSelection _aiListBox) # 0));

        closeDialog 1;
        [[_unit]] spawn A3A_fnc_controlUnit;
    };

    case ("dismissButtonClicked"):
    {
        private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        private _units = [];
        {
            _units pushBack (objectFromNetId (_aiListBox lbData _x));
        } forEach lbSelection _aiListBox;
        [_units] spawn A3A_fnc_dismissPlayerGroup;
    };

    case ("autoLootButtonClicked"):
    {
        private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        private _units = [];
        {
            _units pushBack (objectFromNetId (_aiListBox lbData _x));
        } forEach lbSelection _aiListBox;
        _units spawn A3A_fnc_rearmCall;
    };

    case ("rearmVehicleButtonClicked"):
    {
        // Opens the vehicle service dialog (the REARM button of the player tab) for the vehicle the selected AI sit in.
        // Ammo sources are searched around that vehicle instead of around the player, see fn_vehServiceDialog
        private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        private _units = (lbSelection _aiListBox) apply {objectFromNetId (_aiListBox lbData _x)};
        private _veh = [_units] call _fnc_sharedVehicle;
        if (isNull _veh) exitWith {};

        closeDialog 0;
        A3A_GUI_vehServiceTarget = _veh;
        if !(createDialog "A3A_vehServiceDialog") then {A3A_GUI_vehServiceTarget = nil};
    };

    case ("autoHealButtonClicked"):
    {
        // This one needs some more shit to work, see unstable branch
        /* private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        private _units = [];
        {
            _units pushBack (objectFromNetId (_aiListBox lbData _x));
        } forEach lbSelection _aiListBox;
        [_units] call A3A_fnc_autoHealFnc; */
    };

    case ("scrapWreckButtonClicked"):
    {
        // Params: [<STRING> "scrap" or "retrieve"]. Each selected AI works on the nearest free wreck, see A3A_fnc_scrapWorkAI
        _params params [["_scrapMode", "scrap", [""]]];
        private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        {
            private _unit = objectFromNetId (_aiListBox lbData _x);
            if (_unit != petros) then { [_unit, _scrapMode] spawn A3A_fnc_scrapWorkAI };
        } forEach lbSelection _aiListBox;
    };

    case ("convertSquadButtonClicked"):
    {
        private _display = findDisplay A3A_IDD_MAINDIALOG;
        private _aiListBox = _display displayCtrl A3A_IDC_AILISTBOX;
        private _units = [];
        {
            _units pushBack (objectFromNetId (_aiListBox lbData _x));
        } forEach lbSelection _aiListBox;
        [_units] spawn A3A_fnc_convertToSquad;
    };

    default
    {
        // Log error if attempting to call a mode that doesn't exist
        Error_1("AI Management tab mode does not exist: %1", _mode);
    };
};

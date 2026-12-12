/*
Maintainer: Caleb Serafin, DoomMetal
    Handles the initialization and tab switching on the Main Dialog (aka the Y-Menu).
    This function should only be called from MainDialog onLoad and control activation EHs.

Arguments:
    <STRING> Mode, e.g. "onLoad", "switchTab"
    <ARRAY<ANY>> Array of params for the mode when applicable. Params for specific modes are documented in the modes.

Return Value:
    Nothing

Scope: Clients, Local Arguments, Local Effect
Environment: Scheduled for onLoad mode / Unscheduled for everything else unless specified
Public: No
Dependencies:
    None

Example:
    ["onLoad"] spawn FUNC(mainDialog); // initialization
    ["switchTab", ["player"]] call FUNC(mainDialog); // switching to the player tab

License: APL-ND

*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\dialogues\textures.inc"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Tabs of the tab strip. The last one shown is kept in the player's profile and the dialog opens on it again,
// sub tabs (fast travel, AI management, ...) are not kept: closing the dialog from one reopens its parent tab.
#define MAIN_TABS ["player", "commander", "admin", "towns", "garrisons", "chronicle", "playerstats", "factiondebug"]
#define LAST_TAB_PROFILE_VAR "A3A_GUI_mainDialogLastTab"

params[
    ["_mode","onLoad"],
    ["_params", []]
];

// Get display
private _display = findDisplay A3A_IDD_MAINDIALOG;

switch (_mode) do
{
    case ("onLoad"):
    {
        Debug("MainDialog onLoad starting...");

        // Disable/hide unavailable tab buttons
        // Sub-commanders get the commander tab too, cut down to their high command squads by the tab itself
        private _commanderTabButton = _display displayCtrl A3A_IDC_COMMANDERTABBUTTON;
        if !([player] call FUNCMAIN(isCommandStaff)) then {
            _commanderTabButton ctrlEnable false;
            _commanderTabButton ctrlSetTooltip localize "STR_antistasi_dialogs_main_commander_tab_disabled_tooltip";
        } else {
            if (player isNotEqualTo theBoss) then {
                _commanderTabButton ctrlSetTooltip localize "STR_antistasi_dialogs_main_commander_tab_subcommander_tooltip";
            };
        };

        if !([] call FUNCMAIN(isLocalAdmin)) then {
            private _adminTabButton = _display displayCtrl A3A_IDC_ADMINTABBUTTON;
            _adminTabButton ctrlEnable false;
            _adminTabButton ctrlshow false;

            private _factionDebugTabButton = _display displayCtrl A3A_IDC_FACTIONDEBUGTABBUTTON;
            _factionDebugTabButton ctrlEnable false;
            _factionDebugTabButton ctrlShow false;

            // Close the gap of the hidden Admin button: every tab button after it moves one slot left, into the
            // position of the button before it. Positions are relative to the TabButtons controls group.
            // Factions is the last slot and is hidden too, so nothing has to move into it.
            private _shiftedButtons = [A3A_IDC_ADMINTABBUTTON, A3A_IDC_TOWNSTABBUTTON, A3A_IDC_GARRISONSTABBUTTON, A3A_IDC_CHRONICLETABBUTTON, A3A_IDC_PLAYERSTATSTABBUTTON] apply { _display displayCtrl _x };
            private _slots = _shiftedButtons apply { ctrlPosition _x };
            for "_i" from 1 to (count _shiftedButtons - 1) do {
                (_shiftedButtons # _i) ctrlSetPosition (_slots # (_i - 1));
                (_shiftedButtons # _i) ctrlCommit 0;
            };
        };

        // Hide HC group icons to stop them from interfering with map controls
        _display setVariable ["HCgroupIcons", groupIconsVisible];
        setGroupIconsVisible [false, false];
        setGroupIconsSelectable false;

        // Cache group info in map control
        Debug("Caching group info");

        private _autoSwitchGroups = player getVariable ["autoSwitchGroups", [[], false]];
        private _doAutoSwitch = (_autoSwitchGroups#0) isNotEqualTo [];
        private _commanderMap = _display displayCtrl A3A_IDC_COMMANDERMAP;
        private _selHCGroups = if (_doAutoSwitch) then {
            _autoSwitchGroups#0;
        } else {
            hcSelected player;
        };
        _hcGroupData = [];
        if ([player] call FUNCMAIN(isCommandStaff)) then
        {
            {
                private _groupData = [_x] call FUNC(getGroupInfo);
                _hcGroupData pushBack _groupData;
            } forEach hcallGroups player;
        };
        _commanderMap setVariable ["hcGroupData", _hcGroupData];
        Debug_1("%1 Groups cached", count (_commanderMap getVariable "hcGroupData"));

        // Init selected group
        private _selectedGroup = grpNull;

        if (count _selHCGroups == 1) then
        {
            _selectedGroup = _selHCgroups # 0;
        };
        _commanderMap setVariable ["selectedGroup", _selectedGroup];
        _commanderMap setVariable ["doAutoSwitch",(_doAutoSwitch || (_autoSwitchGroups#1))];
        _commanderMap setVariable ["doAutoSwitchArty",_autoSwitchGroups#1];


        // Commander map Draw EHs
        // Fire mission markers
        private _fireMissionEH = _commanderMap ctrlAddEventHandler ["Draw","call A3A_GUI_fnc_fireMissionEH"];
        Debug_1("Adding Fire Mission Draw EH to commander map: %1", _fireMissionEH);
        // Mission area, the commander map hides normal markers
        private _missionAreaEH = _commanderMap ctrlAddEventHandler ["Draw","_this call A3A_GUI_fnc_missionAreaEH"];
        Debug_1("Adding mission area Draw EH to commander map: %1", _missionAreaEH);
        // Select marker
        private _commanderHcSelectEH = _commanderMap ctrlAddEventHandler ["Draw","_this call A3A_GUI_fnc_mapDrawSelectEH"];
        Debug_1("Adding HC group selection Draw EH to commander map: %1", _commanderHcSelectEH);
        // High command groups
        private _commanderHcGroupsEH = _commanderMap ctrlAddEventHandler ["Draw","_this call A3A_GUI_fnc_mapDrawHcGroupsEH"];
        Debug_1("Adding HC group marker Draw EH to commander map: %1", _commanderHcGroupsEH);
        // Outposts
        private _commanderOutpostsEH = _commanderMap ctrlAddEventHandler ["Draw","_this call A3A_GUI_fnc_mapDrawOutpostsEH"];
        Debug_1("Adding outposts Draw EH to commander map: %1", _commanderOutpostsEH);
        // User Markers
        private _commanderUserMarkersEH = _commanderMap ctrlAddEventHandler ["Draw","_this call A3A_GUI_fnc_mapDrawUserMarkersEH"];
        Debug_1("Adding user markers Draw EH to commander map: %1", _commanderUserMarkersEH);

        // Fast Travel map Draw EHs
        private _fastTravelMap = _display displayCtrl A3A_IDC_FASTTRAVELMAP;
        // Select marker
        private _fastTravelSelectEH = _fastTravelMap ctrlAddEventHandler ["Draw","_this call A3A_GUI_fnc_mapDrawSelectEH"];
        Debug_1("Adding destination select marker Draw EH to Fast Travel map: %1", _fastTravelSelectEH);
        // Outposts
        private _fastTravelOutpostsEH = _fastTravelMap ctrlAddEventHandler ["Draw","_this call A3A_GUI_fnc_mapDrawOutpostsEH"];
        Debug_1("Adding outposts Draw EH to Fast Travel map: %1", _fastTravelOutpostsEH);
        // User Markers
        private _commanderUserMarkersEH = _fastTravelMap ctrlAddEventHandler ["Draw","_this call A3A_GUI_fnc_mapDrawUserMarkersEH"];
        Debug_1("Adding user markers Draw EH to Fast Travel map: %1", _commanderUserMarkersEH);

        // Site upgrades subtab map and panel, before any tab is shown: its onLoad hides the map
        ["onLoad"] call FUNC(siteUpgradesTab);
        // Factory Build subtab: category filter items and the default sort
        ["onLoad"] call FUNC(factoryBuildTab);

        // Open on the tab shown last, unless a high command selection asks for the commander tab.
        // A tab requested by whoever opened the dialog (A3A_mainDialogOpenTab, set by the HQ dialog back button) wins over both.
        // A remembered or requested tab the player may no longer use (lost command or admin) falls back to the player tab.
        private _requestedTab = player getVariable ["A3A_mainDialogOpenTab", ""];
        player setVariable ["A3A_mainDialogOpenTab", nil];
        if (_requestedTab isNotEqualTo "" || {!(_doAutoSwitch || (_autoSwitchGroups#1))}) then {
            private _lastTab = [_requestedTab, profileNamespace getVariable [LAST_TAB_PROFILE_VAR, "player"]] select (_requestedTab isEqualTo "");
            private _allowed = call {
                if !(_lastTab isEqualType "" && {_lastTab in MAIN_TABS}) exitWith { false };
                if (_lastTab == "commander") exitWith { [player] call FUNCMAIN(isCommandStaff) };
                if (_lastTab in ["admin", "factiondebug"]) exitWith { [] call FUNCMAIN(isLocalAdmin) };
                true
            };
            ["switchTab", [["player", _lastTab] select _allowed]] call FUNC(mainDialog);
        } else {
            ["switchTab", ["commander"]] call FUNC(mainDialog);
        };

        Debug("MainDialog onLoad complete.");

        // TODO UI-update: temp. map control debug stuff, remove when done
        _nul = [] spawn {
            while {dialog} do {
                _display = findDisplay 7000;
                _commanderMap = _display displayCtrl 7201;
                _mapScale = ctrlMapScale _commanderMap;
                //diag_log(format ["MAP SCALE: %1", _mapScale]);
                sleep 1;
            };
        };
    };

    case ("onUnload"):
    {
        Debug("MainDialog onUnload starting...");

        // Remove map drawing EH
        _commanderMap ctrlRemoveAllEventHandlers "Draw";

        // Restore HC group icons state
        private _groupIcons = _display getVariable ["HCgroupIcons", [false,false]];
        setGroupIconsVisible _groupIcons;
        setGroupIconsSelectable true;

        A3A_DoSendAdminData = false;
        publicVariableServer "A3A_DoSendAdminData";

        // stop admin tab if not nil
        terminate (_display getVariable ["A3A_adminTabUpdateSpawn", scriptNull]);

        Debug("MainDialog onUnload complete.");
    };

    case ("switchTab"):
    {
        // Takes 1 parameter: <STRING> name of tab

        // Get selected tab
        private _selectedTab = _params select 0;

        Debug_1("MainDialog switching tab to %1.", _selectedTab);

        // Get IDC for selected tab if user has permission to use it
        private _selectedTabIDC = -1;
        switch (_selectedTab) do
        {
            case ("player"):
            {
                // No permission check needed
                _selectedTabIDC = A3A_IDC_PLAYERTAB;
            };

            case ("commander"):
            {
                // Commander, or a sub-commander who gets the cut-down version of the tab
                if ([player] call FUNCMAIN(isCommandStaff)) then {
                    _selectedTabIDC = A3A_IDC_COMMANDERTAB;
                };
            };

            case ("admin"):
            {
                if ([] call FUNCMAIN(isLocalAdmin)) then {
                    _selectedTabIDC = A3A_IDC_ADMINTAB;
                    // tell the server to start sending the admin data over the net to the admin
                    A3A_DoSendAdminData = true;
                    publicVariableServer "A3A_DoSendAdminData";
                    [] remoteExecCall ["A3A_fnc_adminData", 2];
                };
            };

            case ("fasttravel"):
            {
                _selectedTabIDC = A3A_IDC_FASTTRAVELTAB;
            };

            case ("airtaxi"):
            {
                _selectedTabIDC = A3A_IDC_AIRTAXITAB;
            };

            case ("delivervehicle"):
            {
                _selectedTabIDC = A3A_IDC_DELIVERVEHICLETAB;
            };

            case ("admintakeover"):
            {
                // Sub tab of the Admin tab. The server checks again before it changes a site
                if ([] call FUNCMAIN(isLocalAdmin)) then {
                    _selectedTabIDC = A3A_IDC_ADMINTAKEOVERTAB;
                };
            };

            case ("admincheat"):
            {
                // Sub tab of the Admin tab. The server checks again before it runs a cheat
                if ([] call FUNCMAIN(isLocalAdmin)) then {
                    _selectedTabIDC = A3A_IDC_ADMINCHEATTAB;
                };
            };

            case ("construct"):
            {
                _selectedTabIDC = A3A_IDC_CONSTRUCTTAB;
            };

            case ("aimanagement"):
            {
                _selectedTabIDC = A3A_IDC_AIMANAGEMENTTAB;
            };

            case ("donate"):
            {
                _selectedTabIDC = A3A_IDC_DONATETAB;
            };

            case ("airsupport"):
            {
                _selectedTabIDC = A3A_IDC_AIRSUPPORTTAB;
            };

            case ("playermanagement"):
            {
                _selectedTabIDC = A3A_IDC_PLAYERMANAGEMENTTAB;
            };

            case ("warstatus"):
            {
                _selectedTabIDC = A3A_IDC_WARSTATUSTAB;
            };

            case ("towns"):
            {
                // No permission check needed
                _selectedTabIDC = A3A_IDC_TOWNSTAB;
            };

            case ("sites"):
            {
                // Sub tab of the Commander tab, opened by its Site Upgrades button. The server checks every order and build again
                if ([player] call FUNCMAIN(isCommandStaff)) then {
                    _selectedTabIDC = A3A_IDC_SITESTAB;
                };
            };

            case ("factorybuild"):
            {
                // Sub tab of the Commander tab, opened by its Build button. The server checks every build again
                if ([player] call FUNCMAIN(isCommandStaff)) then {
                    _selectedTabIDC = A3A_IDC_FACTORYBUILDTAB;
                };
            };

            case ("garrisons"):
            {
                // No permission check needed, the tab hides its commander controls itself
                _selectedTabIDC = A3A_IDC_GARRISONSTAB;
            };

            case ("chronicle"):
            {
                // No permission check needed
                _selectedTabIDC = A3A_IDC_CHRONICLETAB;
            };

            case ("playerstats"):
            {
                // No permission check needed
                _selectedTabIDC = A3A_IDC_PLAYERSTATSTAB;
            };

            case ("playerstatsdetails"):
            {
                // Sub tab of the Players tab, no permission check needed
                _selectedTabIDC = A3A_IDC_PLAYERSTATSDETAILSTAB;
            };

            case ("factiondebug"):
            {
                // The server checks again before it answers
                if ([] call FUNCMAIN(isLocalAdmin)) then {
                    _selectedTabIDC = A3A_IDC_FACTIONDEBUGTAB;
                };
            };
        };

        // Log attempt at accessing tab without permission
        if (_selectedTabIDC == -1) exitWith {
            Error("Attempted to access tab without permission : %1", _selectedTab);
        };

        if (_selectedTab in MAIN_TABS) then {
            profileNamespace setVariable [LAST_TAB_PROFILE_VAR, _selectedTab];

            // The selected tab button keeps the hover colour (the player's GUI colour, A3A_COLOR_BUTTON_ACTIVE), the rest
            // go back to the normal background; hovering any of them still highlights it. Sub tabs keep their parent lit.
            // Read like the A3A_ShortcutButton mouse-over code, the config colour is a set of expressions
            private _activeColor = [
                profileNamespace getVariable ["GUI_BCG_RGB_R", 0.13],
                profileNamespace getVariable ["GUI_BCG_RGB_G", 0.54],
                profileNamespace getVariable ["GUI_BCG_RGB_B", 0.21],
                profileNamespace getVariable ["GUI_BCG_RGB_A", 0.8]
            ];
            private _normalColor = [A3A_COLOR_BUTTON_BACKGROUND] call FUNC(configColorToArray);
            {
                _x params ["_tab", "_idc"];
                (_display displayCtrl _idc) ctrlSetBackgroundColor ([_normalColor, _activeColor] select (_tab == _selectedTab));
            } forEach [
                ["player", A3A_IDC_PLAYERTABBUTTON],
                ["commander", A3A_IDC_COMMANDERTABBUTTON],
                ["admin", A3A_IDC_ADMINTABBUTTON],
                ["towns", A3A_IDC_TOWNSTABBUTTON],
                ["garrisons", A3A_IDC_GARRISONSTABBUTTON],
                ["chronicle", A3A_IDC_CHRONICLETABBUTTON],
                ["playerstats", A3A_IDC_PLAYERSTATSTABBUTTON],
                ["factiondebug", A3A_IDC_FACTIONDEBUGTABBUTTON]
            ];
        };

        // Array of IDCs for all the tabs, including subtabs (like AI & player management)
        // Commander, fast travel and sites maps are also hidden here, and shown again by their tab below
        private _allTabs = [
            A3A_IDC_PLAYERTAB,
            A3A_IDC_COMMANDERTAB,
            A3A_IDC_COMMANDERMAP,
            A3A_IDC_ADMINTAB,
            A3A_IDC_FASTTRAVELTAB,
            A3A_IDC_FASTTRAVELMAP,
            A3A_IDC_CONSTRUCTTAB,
            A3A_IDC_AIMANAGEMENTTAB,
            A3A_IDC_DONATETAB,
            A3A_IDC_AIRSUPPORTTAB,
            A3A_IDC_PLAYERMANAGEMENTTAB,
            A3A_IDC_WARSTATUSTAB,
            A3A_IDC_TOWNSTAB,
            A3A_IDC_SITESTAB,
            A3A_IDC_SITEUPGRADESMAP,
            A3A_IDC_FACTORYBUILDTAB,
            A3A_IDC_GARRISONSTAB,
            A3A_IDC_CHRONICLETAB,
            A3A_IDC_PLAYERSTATSTAB,
            A3A_IDC_PLAYERSTATSDETAILSTAB,
            A3A_IDC_AIRTAXITAB,
            A3A_IDC_DELIVERVEHICLETAB,
            A3A_IDC_ADMINTAKEOVERTAB,
            A3A_IDC_ADMINCHEATTAB,
            A3A_IDC_FACTIONDEBUGTAB
        ];

        // Hide all tabs
        Debug("Hiding all tabs");
        {
            private _ctrl = _display displayCtrl _x;
            _ctrl ctrlShow false;
        } forEach _allTabs;

        // Hide back button, enable in update tab mode when/if needed
        private _backButton = _display displayCtrl A3A_IDC_MAINDIALOGBACKBUTTON;
        _backButton ctrlShow false;

        // Show selected tab
        Debug("Showing selected tab");
        private _selectedTabCtrl = _display displayCtrl _selectedTabIDC;
        _selectedTabCtrl ctrlShow true;

        // stop admin tab if not nil
        terminate (_display getVariable ["A3A_adminTabUpdateSpawn", scriptNull]);

        // Update tab
        Debug("Updating selected tab");
        switch (_selectedTab) do
        {
            case ("player"):
            {
                ["update"] call FUNC(playerTab);
            };

            case ("commander"):
            {
                ["update"] call FUNC(commanderTab);
            };

            case ("admin"):
            {
                ["update"] call FUNC(adminTab);
                private _updateAdminTab = [] spawn 
                {
                    while {true} do 
                    {
                        ["updateStatPanel"] call FUNC(adminTab);
                        sleep 1;
                    };
                };
                _display setVariable ["A3A_adminTabUpdateSpawn", _updateAdminTab];
            };

            case ("fasttravel"):
            {
                ["clearSelectedLocation"] call FUNC(fastTravelTab);
                ["update"] call FUNC(fastTravelTab);
            };

            case ("airtaxi"):
            {
                ["clearSelectedLocation"] call FUNC(airTaxiTab);
                ["update"] call FUNC(airTaxiTab);
            };

            case ("delivervehicle"):
            {
                ["clearSelectedLocation"] call FUNC(deliverVehicleTab);
                ["update"] call FUNC(deliverVehicleTab);
            };

            case ("admintakeover"):
            {
                ["clearSelectedLocation"] call FUNC(adminTakeOverTab);
                ["update"] call FUNC(adminTakeOverTab);
            };

            case ("admincheat"):
            {
                ["update"] call FUNC(adminCheatTab);
            };

            case ("construct"):
            {
                ["update"] call FUNC(constructTab);
            };

            case ("aimanagement"):
            {
                ["update"] call FUNC(aiManagementTab);
            };

            case ("donate"):
            {
                ["update"] call FUNC(donateTab);
            };

            case ("airsupport"):
            {
                ["update"] call FUNC(airSupportTab);
            };

            case ("playermanagement"):
            {
                ["update"] call FUNC(playerManagementTab);
            };

            case ("warstatus"):
            {
                ["update"] call FUNC(warStatusTab);
            };

            case ("towns"):
            {
                ["update"] call FUNC(townsTab);
            };

            case ("sites"):
            {
                // The map lives outside the tab group. "update" sets the factory controls after the group is shown
                (_display displayCtrl A3A_IDC_SITEUPGRADESMAP) ctrlShow true;
                ["update"] call FUNC(siteUpgradesTab);
                // Back to the Commander tab
                private _backButton = _display displayCtrl A3A_IDC_MAINDIALOGBACKBUTTON;
                _backButton ctrlRemoveAllEventHandlers "MouseButtonClick";
                _backButton ctrlAddEventHandler ["MouseButtonClick", {
                    ["switchTab", ["commander"]] call FUNC(mainDialog);
                }];
                _backButton ctrlShow true;
            };

            case ("factorybuild"):
            {
                // "update" opens the factory list and hides the picker view, which showing the tab group showed too
                ["update"] call FUNC(factoryBuildTab);
                // Back steps from the vehicle picker to the factory list, and from the list to the Commander tab
                private _backButton = _display displayCtrl A3A_IDC_MAINDIALOGBACKBUTTON;
                _backButton ctrlRemoveAllEventHandlers "MouseButtonClick";
                _backButton ctrlAddEventHandler ["MouseButtonClick", {
                    ["back"] call FUNC(factoryBuildTab);
                }];
                _backButton ctrlShow true;
            };

            case ("garrisons"):
            {
                ["update"] call FUNC(garrisonsTab);
            };

            case ("chronicle"):
            {
                ["update"] call FUNC(chronicleTab);
            };

            case ("playerstats"):
            {
                ["update"] call FUNC(playerStatsTab);
            };

            case ("playerstatsdetails"):
            {
                ["updateDetails"] call FUNC(playerStatsTab);
            };

            case ("factiondebug"):
            {
                ["update"] call FUNC(factionDebugTab);
            };
        };
    };

    case ("uiEvent_hideTopBarCheckBox_checked"):
    {
        _params params [["_isCheckedNum", 0, [0]]];
        private _isChecked = _isCheckedNum isEqualTo 1;
        ["BATTLE_MENU_CHECKBOX", _isChecked] call FUNCMAIN(disableInfoBar);
    };

    default {
    // Log error if attempting to call a mode that doesn't exist
    Error_1("Main Dialog mode does not exist: %1", _mode);
    };
};

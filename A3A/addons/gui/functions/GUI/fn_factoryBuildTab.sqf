/*
Maintainer: Shoter
    Handles the Factory Build subtab of the Commander tab in the Battle Menu (main dialog), opened by its Build button.

    Two views share the tab's rectangle, only one is shown at a time:
        list:   one row per rebel-held factory at level 1 or higher with its level, what it is building and its own
                Build button. Without such a factory FactoryListEmpty replaces the rows.
        picker: the vehicles the chosen factory can build (A3A_factoryBuildList up to the factory's level band), filtered
                by name, category and armed only, sorted by name or value. The right column shows the selected
                vehicle's preview and details and the Build button that starts the build on the server.
    Showing the tab group shows both views, so "showList" and "showPicker" hide the other view every time, after
    "switchTab" has shown the group. Back steps from the picker to the list, and from the list to the Commander tab.

    The value column is the vehicle's junkyard price. Building is free; the value only helps to compare vehicles.

Arguments:
    <STRING> Mode: "onLoad", "update", "showList", "openPicker", "showPicker", "render", "filterChanged", "sortBy",
        "vehicleSelected", "buildClicked" or "back"
    <ARRAY<ANY>> Params, "openPicker" takes [<STRING> factory marker], "sortBy" takes [<SCALAR> column, 0 name or 1 value]

Return Value:
    Nothing

Scope: Clients, Local Arguments, Local Effect
Environment: Unscheduled
Public: No
Dependencies:
    A3A_factoryBuildList, A3A_factoryBuilds, A3A_factoryLevelBands, A3A_fnc_siteLevel, A3A_fnc_siteName,
    A3A_fnc_factoryBuildRefusal, A3A_fnc_factoryBuildStart

Example:
    ["openPicker", [_marker]] call A3A_GUI_fnc_factoryBuildTab;

License: APL-ND
*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\dialogues\textures.inc"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_mode", "update"], ["_params", []]];

private _display = findDisplay A3A_IDD_MAINDIALOG;
if (isNull _display) exitWith {};
private _tab = _display displayCtrl A3A_IDC_FACTORYBUILDTAB;
private _listGroup = _display displayCtrl A3A_IDC_FACTORYLISTGROUP;
private _rowsGroup = _display displayCtrl A3A_IDC_FACTORYROWSGROUP;
private _listEmpty = _display displayCtrl A3A_IDC_FACTORYLISTEMPTY;
private _pickerGroup = _display displayCtrl A3A_IDC_FACTORYPICKERGROUP;
private _pickerTitle = _display displayCtrl A3A_IDC_FACTORYPICKERTITLE;
private _search = _display displayCtrl A3A_IDC_FACTORYPICKERSEARCH;
private _category = _display displayCtrl A3A_IDC_FACTORYPICKERCATEGORY;
private _armed = _display displayCtrl A3A_IDC_FACTORYPICKERARMED;
private _vehicleList = _display displayCtrl A3A_IDC_FACTORYPICKERLIST;
private _countText = _display displayCtrl A3A_IDC_FACTORYPICKERCOUNT;
private _preview = _display displayCtrl A3A_IDC_FACTORYPICKERPREVIEW;
private _vehicleName = _display displayCtrl A3A_IDC_FACTORYPICKERNAME;
private _vehicleInfo = _display displayCtrl A3A_IDC_FACTORYPICKERINFO;
private _buildButton = _display displayCtrl A3A_IDC_FACTORYPICKERBUILD;

private _fnc_hours = { ((_this / 6) toFixed 1) };
private _fnc_entry = {
    private _index = A3A_factoryBuildList findIf { _x # 0 == _this };
    if (_index == -1) exitWith { [] };
    A3A_factoryBuildList # _index;
};

switch (_mode) do
{
    case ("onLoad"):
    {
        // Category filter: data "" shows every category
        lbClear _category;
        {
            _x params ["_data", "_key"];
            private _index = _category lbAdd localize _key;
            _category lbSetData [_index, _data];
        } forEach [
            ["", "STR_antistasi_dialogs_main_factory_build_category_all"],
            ["land", "STR_antistasi_dialogs_main_factory_build_category_land"],
            ["air", "STR_antistasi_dialogs_main_factory_build_category_air"],
            ["sea", "STR_antistasi_dialogs_main_factory_build_category_sea"]
        ];
        _category lbSetCurSel 0;
        _tab setVariable ["marker", ""];
        _tab setVariable ["sort", [0, true]];
    };

    case ("update"):
    {
        // Called by "switchTab" after the tab group is shown: the tab always opens on the factory list
        ["showList"] call FUNC(factoryBuildTab);
    };

    case ("showList"):
    {
        _tab setVariable ["view", "list"];
        _listGroup ctrlShow true;
        _pickerGroup ctrlShow false;

        // Rows are rebuilt every time, the old ones are deleted first
        { ctrlDelete _x } forEach (_rowsGroup getVariable ["rowControls", []]);
        private _rowControls = [];

        private _factories = factories select {
            sidesX getVariable [_x, sideUnknown] == teamPlayer and {[_x, false] call A3A_fnc_siteLevel >= 1}
        };
        _factories = _factories apply { [[_x] call A3A_fnc_siteName, _x] };
        _factories sort true;

        _rowsGroup ctrlShow (_factories isNotEqualTo []);
        _listEmpty ctrlShow (_factories isEqualTo []);
        _listEmpty ctrlSetStructuredText parseText format ["<t size='0.9'>%1</t>", localize "STR_antistasi_dialogs_main_factory_build_empty"];

        {
            _x params ["_siteName", "_marker"];
            private _level = [_marker, false] call A3A_fnc_siteLevel;
            private _destroyed = _marker in destroyedSites;

            // Status text, green while the factory is free to build
            private _status = call {
                if (_marker in A3A_factoryBuilds) exitWith {
                    (A3A_factoryBuilds get _marker) params ["_class", "_ticksLeft"];
                    private _name = getText (configFile >> "CfgVehicles" >> _class >> "displayName");
                    if (_destroyed) exitWith { format [localize "STR_antistasi_dialogs_main_factory_build_status_paused", _name] };
                    format [localize "STR_antistasi_dialogs_main_factory_build_status_building", _name, _ticksLeft call _fnc_hours];
                };
                if (_destroyed) exitWith { localize "STR_antistasi_dialogs_main_factory_build_status_destroyed" };
                format ["<t color='#7fd27f'>%1</t>", localize "STR_antistasi_dialogs_main_factory_build_status_idle"];
            };
            private _refusal = [_marker, "", player] call A3A_fnc_factoryBuildRefusal;
            if (_refusal == "" and {isNil "A3A_factoryBuildList"}) then { _refusal = localize "STR_A3A_fn_siteUpgrades_buildListPending" };

            // Row: 140 x 8 inside FactoryRowsGroup, 9 apart. Offsets match the captions of FactoryListGroup
            private _row = _display ctrlCreate ["A3A_ControlsGroupNoScrollbars", -1, _rowsGroup];
            _row ctrlSetPosition [0, _forEachIndex * 9 * GRID_H, 140 * GRID_W, 8 * GRID_H];
            _row ctrlCommit 0;
            _rowControls pushBack _row;

            private _background = _display ctrlCreate ["A3A_Background", -1, _row];
            _background ctrlSetPosition [0, 0, 140 * GRID_W, 8 * GRID_H];
            _background ctrlCommit 0;

            private _nameText = _display ctrlCreate ["A3A_Text", -1, _row];
            _nameText ctrlSetPosition [1 * GRID_W, 0, 56 * GRID_W, 8 * GRID_H];
            _nameText ctrlSetText _siteName;
            _nameText ctrlCommit 0;

            private _levelText = _display ctrlCreate ["A3A_Text", -1, _row];
            _levelText ctrlSetPosition [58 * GRID_W, 0, 12 * GRID_W, 8 * GRID_H];
            _levelText ctrlSetText format ["%1 / %2", _level, A3A_siteUpgradeMaxLevel];
            _levelText ctrlCommit 0;

            private _statusText = _display ctrlCreate ["A3A_StructuredText", -1, _row];
            _statusText ctrlSetPosition [70 * GRID_W, 1 * GRID_H, 48 * GRID_W, 7 * GRID_H];
            _statusText ctrlSetStructuredText parseText format ["<t size='0.8'>%1</t>", _status];
            _statusText ctrlCommit 0;

            private _button = _display ctrlCreate ["A3A_Button", -1, _row];
            _button ctrlSetPosition [119 * GRID_W, 1 * GRID_H, 20 * GRID_W, 6 * GRID_H];
            _button ctrlSetText localize "STR_antistasi_dialogs_buy_site_upgrades_build";
            _button setVariable ["marker", _marker];
            _button ctrlAddEventHandler ["ButtonClick", {
                params ["_control"];
                ["openPicker", [_control getVariable ["marker", ""]]] call FUNC(factoryBuildTab);
            }];
            _button ctrlEnable (_refusal == "");
            _button ctrlSetTooltip ([_refusal, format [localize "STR_antistasi_dialogs_main_factory_build_row_tooltip", _siteName]] select (_refusal == ""));
            _button ctrlCommit 0;
        } forEach _factories;

        _rowsGroup setVariable ["rowControls", _rowControls];
    };

    case ("openPicker"):
    {
        _params params [["_marker", "", [""]]];
        if (_marker == "") exitWith {};
        _tab setVariable ["marker", _marker];
        _vehicleList setVariable ["selectedClass", ""];
        ["showPicker"] call FUNC(factoryBuildTab);
    };

    case ("showPicker"):
    {
        private _marker = _tab getVariable ["marker", ""];
        _tab setVariable ["view", "picker"];
        _pickerGroup ctrlShow true;
        _listGroup ctrlShow false;
        _pickerTitle ctrlSetText format [localize "STR_antistasi_dialogs_main_factory_build_picker_title", [_marker] call A3A_fnc_siteName, [_marker, false] call A3A_fnc_siteLevel];
        ["render"] call FUNC(factoryBuildTab);
    };

    case ("render"):
    {
        // Fills VehicleList from the filters and the sort choice, keeping the selected vehicle when it is still listed
        private _marker = _tab getVariable ["marker", ""];
        (_tab getVariable ["sort", [0, true]]) params ["_sortColumn", "_ascending"];
        private _level = [_marker] call A3A_fnc_siteLevel;
        private _band = A3A_factoryLevelBands # _level;
        private _filter = toLower ctrlText _search;
        private _categoryIndex = lbCurSel _category;
        private _wantCategory = if (_categoryIndex < 0) then { "" } else { _category lbData _categoryIndex };
        private _armedOnly = cbChecked _armed;

        private _rows = [];
        private _total = 0;
        if (!isNil "A3A_factoryBuildList") then {
            {
                _x params ["_class", "_classBand", "_ticks", "_name", ["_price", 0], ["_isArmed", false], ["_classCategory", "land"]];
                if (_classBand > _band) then { continue };
                _total = _total + 1;
                if (_filter != "" and {(toLower _name) find _filter == -1}) then { continue };
                if (_wantCategory != "" and {_classCategory != _wantCategory}) then { continue };
                if (_armedOnly and {!_isArmed}) then { continue };
                // [sort key, name as tie breaker, entry]
                _rows pushBack [[toLower _name, _price] select _sortColumn, toLower _name, _x];
            } forEach A3A_factoryBuildList;
        };
        _rows sort _ascending;

        private _selected = _vehicleList getVariable ["selectedClass", ""];
        lnbClear _vehicleList;
        private _reselect = -1;
        {
            (_x # 2) params ["_class", "_classBand", "_ticks", "_name", ["_price", 0], "", "", ["_ticksByLevel", []]];
            // Build time at this factory's level
            _ticks = _ticksByLevel param [_level, _ticks];
            private _row = _vehicleList lnbAddRow [
                _name,
                format [localize "STR_antistasi_dialogs_main_factory_build_price_cell", _price toFixed 0],
                format [localize "STR_antistasi_dialogs_main_factory_build_hours", _ticks call _fnc_hours]
            ];
            _vehicleList lnbSetData [[_row, 0], _class];
            if (_class == _selected) then { _reselect = _row };
        } forEach _rows;
        // Like the garage, something is always selected while the list has rows
        if (_reselect == -1 and {_rows isNotEqualTo []}) then { _reselect = 0 };
        _vehicleList lnbSetCurSelRow _reselect;

        // Header captions with the sort direction on the active column, drawn in yellow
        private _arrow = toString [[9660, 9650] select _ascending];
        {
            _x params ["_idc", "_key"];
            private _caption = localize _key;
            if (_forEachIndex == _sortColumn) then { _caption = _caption + " " + _arrow };
            private _header = _display displayCtrl _idc;
            _header ctrlSetText _caption;
            _header ctrlSetTextColor ([[1, 1, 1, 1], A3A_COLOR_BUTTON_TEXT_YELLOW_SQF] select (_forEachIndex == _sortColumn));
        } forEach [
            [A3A_IDC_FACTORYPICKERHEADER_NAME, "STR_antistasi_dialogs_main_factory_build_name_label"],
            [A3A_IDC_FACTORYPICKERHEADER_PRICE, "STR_antistasi_dialogs_main_factory_build_price_label"]
        ];

        _countText ctrlSetText (if (isNil "A3A_factoryBuildList") then {
            localize "STR_A3A_fn_siteUpgrades_buildListPending"
        } else {
            format [localize "STR_antistasi_dialogs_main_factory_build_count", count _rows, _total]
        });
        ["vehicleSelected"] call FUNC(factoryBuildTab);
    };

    case ("filterChanged"):
    {
        ["render"] call FUNC(factoryBuildTab);
    };

    case ("sortBy"):
    {
        _params params [["_column", 0, [0]]];
        (_tab getVariable ["sort", [0, true]]) params ["_sortColumn", "_ascending"];
        // Clicking the active column flips the direction, a new column starts ascending
        _tab setVariable ["sort", [_column, [true, !_ascending] select (_column == _sortColumn)]];
        ["render"] call FUNC(factoryBuildTab);
    };

    case ("vehicleSelected"):
    {
        private _marker = _tab getVariable ["marker", ""];
        private _row = lnbCurSelRow _vehicleList;
        private _class = if (_row < 0) then { "" } else { _vehicleList lnbData [_row, 0] };
        _vehicleList setVariable ["selectedClass", _class];
        private _entry = _class call _fnc_entry;

        if (_entry isEqualTo []) exitWith {
            _preview ctrlSetText "";
            _vehicleName ctrlSetText localize "STR_antistasi_dialogs_main_factory_build_none_selected";
            _vehicleInfo ctrlSetStructuredText parseText format ["<t size='0.8'>%1</t>", localize "STR_antistasi_dialogs_buy_site_upgrades_build_select"];
            _buildButton ctrlEnable false;
            _buildButton ctrlSetTooltip localize "STR_antistasi_dialogs_buy_site_upgrades_build_select";
        };

        _entry params ["", "", "_ticks", "_name", ["_price", 0], ["_isArmed", false], ["_classCategory", "land"], ["_ticksByLevel", []]];
        // Build time at this factory's level
        _ticks = _ticksByLevel param [[_marker] call A3A_fnc_siteLevel, _ticks];
        private _editorPreview = getText (configFile >> "CfgVehicles" >> _class >> "editorPreview");
        _preview ctrlSetText ([_editorPreview, ""] select !(fileExists _editorPreview));
        _vehicleName ctrlSetText _name;
        _vehicleInfo ctrlSetStructuredText parseText format ["<t size='0.8'>%1</t>", format [
            localize "STR_antistasi_dialogs_main_factory_build_info",
            _price toFixed 0,
            _ticks call _fnc_hours,
            localize format ["STR_antistasi_dialogs_main_factory_build_category_%1", _classCategory],
            localize (["STR_antistasi_dialogs_main_factory_build_no", "STR_antistasi_dialogs_main_factory_build_yes"] select _isArmed)
        ]];

        private _refusal = [_marker, _class, player] call A3A_fnc_factoryBuildRefusal;
        _buildButton ctrlEnable (_refusal == "");
        _buildButton ctrlSetTooltip ([_refusal, format [localize "STR_antistasi_dialogs_buy_site_upgrades_build_tooltip", _name, _ticks call _fnc_hours]] select (_refusal == ""));
    };

    case ("buildClicked"):
    {
        private _marker = _tab getVariable ["marker", ""];
        private _class = _vehicleList getVariable ["selectedClass", ""];
        if (_marker == "" or _class == "" or {!ctrlEnabled _buildButton}) exitWith {};
        _buildButton ctrlEnable false;
        [_marker, _class, player] remoteExecCall ["A3A_fnc_factoryBuildStart", 2];
        // Back to the factory list, which shows the new build once A3A_factoryBuilds is broadcast again
        ["showList"] call FUNC(factoryBuildTab);
        [] spawn {
            sleep 1;
            private _display = findDisplay A3A_IDD_MAINDIALOG;
            if (isNull _display) exitWith {};
            private _tab = _display displayCtrl A3A_IDC_FACTORYBUILDTAB;
            if (!ctrlShown _tab or {_tab getVariable ["view", ""] != "list"}) exitWith {};
            ["showList"] call FUNC(factoryBuildTab);
        };
    };

    case ("back"):
    {
        if (_tab getVariable ["view", "list"] == "picker") exitWith { ["showList"] call FUNC(factoryBuildTab) };
        ["switchTab", ["commander"]] call FUNC(mainDialog);
    };

    default
    {
        // Log error if attempting to call a mode that doesn't exist
        Error_1("Factory build tab mode does not exist: %1", _mode);
    };
};

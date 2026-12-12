/*
Maintainer: Shoter
    Handles the site upgrades subtab of the Commander tab in the Battle Menu (main dialog), opened by its
    Site Upgrades button: a map on the right to pick a resource, factory, seaport or town,
    and a panel on the left with its level, the next level's price and the button that sends an upgrade truck.
    A town has no levels: its panel lists the three town upgrades with one order button each.

    Panel states: no site selected; rebel site below the level cap; site at the cap; upgrade truck already on its way
    to the site; enemy-held site; destroyed site; player not allowed to order; not enough faction money; not enough HR.
    Between those only the info lines and the order button's text, tooltip and enabled state change.
    Town selected: the buy button is hidden, the three town buttons are shown in its place and the info text is shorter.
    Each town button is on its own installed, truck on its way, or orderable (or blocked like a site order).

    Factory production lives in the Build subtab (A3A_GUI_fnc_factoryBuildTab); a factory's panel only says what it builds now.

Arguments:
    <STRING> Mode: "onLoad", "update", "updateTown", "mapClicked", "buyClicked" or "buyTownClicked"
    <ARRAY<ANY>> Params, "mapClicked" takes [[screenX, screenY]], "buyTownClicked" the clicked button control

Return Value:
    Nothing

Scope: Clients, Local Arguments, Local Effect
Environment: Scheduled for onLoad (called from the main dialog onLoad), Unscheduled otherwise
Public: No
Dependencies:
    A3A_siteLevels, A3A_siteUpgradeLevelCap, A3A_siteUpgradeBonusesActive, A3A_fnc_siteType, A3A_fnc_siteLevel, A3A_fnc_siteName, A3A_fnc_siteUpgradePrice,
    A3A_fnc_siteUpgradeRefusal, A3A_fnc_upgradeKitAllowed, A3A_fnc_siteUpgradeOrder, A3A_siteUpgradeTrucks, A3A_siteUpgradeTruckHR, A3A_factoryBuilds,
    A3A_townUpgradeHM, A3A_townUpgradeOrder, A3A_townUpgradeTrucks, A3A_fnc_townUpgradeHas, A3A_fnc_townUpgradePrice, A3A_fnc_townUpgradeRefusal, A3A_fnc_townUpgradeOrder

Example:
    ["onLoad"] call A3A_GUI_fnc_siteUpgradesTab;

License: APL-ND
*/

#include "..\..\dialogues\ids.inc"
#include "..\..\dialogues\defines.hpp"
#include "..\..\dialogues\textures.inc"
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_mode", "onLoad"], ["_params", []]];

private _display = findDisplay A3A_IDD_MAINDIALOG;
private _map = _display displayCtrl A3A_IDC_SITEUPGRADESMAP;
private _title = _display displayCtrl A3A_IDC_SITEUPGRADESTITLE;
private _info = _display displayCtrl A3A_IDC_SITEUPGRADESINFO;
private _buyButton = _display displayCtrl A3A_IDC_SITEUPGRADESBUY;
// One per upgrade of A3A_townUpgradeOrder
private _townButtons = [A3A_IDC_SITEUPGRADESTOWNBUY1, A3A_IDC_SITEUPGRADESTOWNBUY2, A3A_IDC_SITEUPGRADESTOWNBUY3] apply { _display displayCtrl _x };

// Info text height in grid units: down to the buy button, or down to the first of the three town buttons
#define INFO_H_SITE 72
#define INFO_H_TOWN 61

switch (_mode) do
{
    case ("onLoad"):
    {
        // Hidden until its tab is shown, the dialog opens on a vehicle tab
        _map ctrlShow false;
        _map setVariable ["selectedMarker", ""];
        _map setVariable ["selectMarkerData", []];
        _map ctrlAddEventHandler ["Draw", "_this call A3A_GUI_fnc_mapDrawSelectEH"];
        _map ctrlMapAnimAdd [0, 0.3, markerPos "Synd_HQ"];
        ctrlMapAnimCommit _map;
        ["update"] call A3A_GUI_fnc_siteUpgradesTab;
    };

    case ("mapClicked"):
    {
        _params params [["_clickedPosition", [0, 0]]];
        private _sites = resourcesX + factories + seaports + citiesX;
        if (_sites isEqualTo []) exitWith {};
        private _clickedWorldPosition = _map ctrlMapScreenToWorld _clickedPosition;
        private _marker = [_sites, _clickedWorldPosition] call BIS_fnc_nearestPosition;

        // A click away from every site clears the selection
        private _markerScreenPosition = _map ctrlMapWorldToScreen (markerPos _marker);
        if (_clickedPosition distance _markerScreenPosition > 8 * GRID_W) then {
            _map setVariable ["selectedMarker", ""];
            _map setVariable ["selectMarkerData", []];
        } else {
            _map setVariable ["selectedMarker", _marker];
            _map setVariable ["selectMarkerData", [markerPos _marker]];
        };
        ["update"] call A3A_GUI_fnc_siteUpgradesTab;
    };

    case ("update"):
    {
        private _marker = _map getVariable ["selectedMarker", ""];
        private _type = [_marker] call A3A_fnc_siteType;
        _buyButton setVariable ["level", 0];

        // Town view: the three town buttons replace the buy button (the third one sits in its rectangle), under a shorter info text.
        // Set on every update, after the tab group is shown: showing the group shows all four buttons again
        private _isTown = _marker in citiesX && {!isNil "A3A_townUpgradeHM"};
        _buyButton ctrlShow !_isTown;
        { _x ctrlShow _isTown } forEach _townButtons;
        _info ctrlSetPosition [2 * GRID_W, 10 * GRID_H, 48 * GRID_W, ([INFO_H_SITE, INFO_H_TOWN] select _isTown) * GRID_H];
        _info ctrlCommit 0;
        if (_isTown) exitWith { ["updateTown"] call A3A_GUI_fnc_siteUpgradesTab };

        if (_type == "") exitWith {
            _title ctrlSetText (localize "STR_antistasi_dialogs_buy_site_upgrades_no_site");
            _info ctrlSetStructuredText parseText format ["<t size='0.8'>%1</t>", localize "STR_antistasi_dialogs_buy_site_upgrades_help"];
            _buyButton ctrlSetText (localize "STR_antistasi_dialogs_buy_site_upgrades_buy_none");
            _buyButton ctrlEnable false;
            _buyButton ctrlSetTooltip (localize "STR_antistasi_dialogs_buy_site_upgrades_no_site");
        };

        private _stored = [_marker, false] call A3A_fnc_siteLevel;
        private _cap = A3A_siteUpgradeLevelCap getOrDefault [_type, 0];
        private _funds = server getVariable ["resourcesFIA", 0];
        private _hr = server getVariable ["hr", 0];
        private _side = sidesX getVariable [_marker, sideUnknown];

        private _lines = [];
        _lines pushBack format [localize "STR_antistasi_dialogs_buy_site_upgrades_level", _stored, A3A_siteUpgradeMaxLevel];
        _lines pushBack format [localize "STR_antistasi_dialogs_buy_site_upgrades_bonus", 10 * _stored, 20 * _stored];
        if (_side != teamPlayer) then { _lines pushBack localize "STR_antistasi_dialogs_buy_site_upgrades_enemy" };
        if (_marker in destroyedSites) then { _lines pushBack localize "STR_antistasi_dialogs_buy_site_upgrades_destroyed" };
        if (_marker in A3A_siteUpgradeTrucks) then {
            _lines pushBack format ["<t color='#e0c060'>%1</t>", format [localize "STR_antistasi_dialogs_buy_site_upgrades_truck_on_way", (A3A_siteUpgradeTrucks get _marker) # 0]];
        };
        // Factories build from the Build subtab, the panel only says what this one is doing
        if (_type == "factory") then {
            _lines pushBack (if (_marker in A3A_factoryBuilds) then {
                format [localize "STR_antistasi_dialogs_buy_site_upgrades_factory_building", getText (configFile >> "CfgVehicles" >> ((A3A_factoryBuilds get _marker) # 0) >> "displayName")]
            } else {
                localize "STR_antistasi_dialogs_buy_site_upgrades_factory_idle"
            });
        };

        // Bonuses of levels 3, 5 and 7: active ones in green, ones not shipped yet in grey
        private _effective = [_marker] call A3A_fnc_siteLevel;
        private _bonusLines = [localize "STR_antistasi_dialogs_buy_site_upgrades_bonuses"];
        {
            private _text = format [localize "STR_antistasi_dialogs_buy_site_upgrades_bonus_line", _x, localize format ["STR_A3A_fn_siteUpgrades_bonus_%1_%2", _type, _x]];
            private _later = !([_type, _x] in A3A_siteUpgradeBonusesActive);
            _text = switch (true) do {
                case (_later): { format ["<t color='#9a9a9a'>%1 %2</t>", _text, localize "STR_antistasi_dialogs_buy_site_upgrades_bonus_later"] };
                case (_effective >= _x): { format ["<t color='#7fd27f'>%1 %2</t>", _text, localize "STR_antistasi_dialogs_buy_site_upgrades_bonus_active"] };
                default { _text };
            };
            _bonusLines pushBack _text;
        } forEach [3, 5, 7];
        // Smaller than the rest of the panel so the list fits above the buy button
        _lines pushBack format ["<t size='0.7'>%1</t>", _bonusLines joinString "<br/>"];

        _lines pushBack format [localize "STR_antistasi_dialogs_buy_site_upgrades_funds", _funds, _hr];
        if (_cap < A3A_siteUpgradeMaxLevel) then { _lines pushBack format [localize "STR_antistasi_dialogs_buy_site_upgrades_cap", _cap] };
        _lines pushBack format [localize "STR_antistasi_dialogs_buy_site_upgrades_haul", A3A_siteUpgradeTruckHR, A3A_siteUpgradeTruckWait];

        _title ctrlSetText ([_marker] call A3A_fnc_siteName);
        _info ctrlSetStructuredText parseText format ["<t size='0.8'>%1</t>", _lines joinString "<br/><br/>"];

        private _level = _stored + 1;
        private _price = [_marker, _level] call A3A_fnc_siteUpgradePrice;
        // Empty reason means the level can be ordered
        private _blocker = call {
            if (_stored >= A3A_siteUpgradeMaxLevel) exitWith { localize "STR_antistasi_dialogs_buy_site_upgrades_max" };
            if !([player] call A3A_fnc_upgradeKitAllowed) exitWith { localize "STR_A3A_fn_upgradeKits_membersOnly" };
            private _refusal = [_marker, _level] call A3A_fnc_siteUpgradeRefusal;
            if (_refusal != "") exitWith { _refusal };
            if (_funds < _price) exitWith { format [localize "STR_A3A_fn_upgradeKits_noMoney", _price] };
            if (_hr < A3A_siteUpgradeTruckHR) exitWith { format [localize "STR_A3A_fn_siteUpgrades_noHR", A3A_siteUpgradeTruckHR] };
            "";
        };

        if (_stored >= _cap) then {
            _buyButton ctrlSetText (localize "STR_antistasi_dialogs_buy_site_upgrades_buy_none");
        } else {
            _buyButton ctrlSetText format [localize "STR_antistasi_dialogs_buy_site_upgrades_buy", _level, _price, A3A_siteUpgradeTruckHR];
            _buyButton setVariable ["level", _level];
        };
        _buyButton ctrlEnable (_blocker == "");
        if (_blocker == "") then { _blocker = format [localize "STR_antistasi_dialogs_buy_site_upgrades_buy_tooltip", _level, _price, A3A_siteUpgradeTruckHR, A3A_siteUpgradeTruckWait] };
        _buyButton ctrlSetTooltip _blocker;
    };

    case ("updateTown"):
    {
        private _city = _map getVariable ["selectedMarker", ""];
        if !(_city in citiesX) exitWith {};

        private _funds = server getVariable ["resourcesFIA", 0];
        private _hr = server getVariable ["hr", 0];
        private _canOrder = [player] call A3A_fnc_upgradeKitAllowed;          // members and the commander

        private _lines = [];
        _lines pushBack format [localize "STR_antistasi_dialogs_buy_town_upgrades_population", (A3A_cityData getVariable [_city, [0]]) # 0];
        if (sidesX getVariable [_city, sideUnknown] != teamPlayer or {_city in destroyedSites}) then {
            _lines pushBack localize "STR_antistasi_dialogs_buy_town_upgrades_enemy";
        };

        {
            private _id = _x;
            private _button = _townButtons # _forEachIndex;
            (A3A_townUpgradeHM get _id) params ["", "", "", "", "_bonus", ["_bonus2", 0]];
            private _name = localize format ["STR_A3A_fn_townUpgrades_name_%1", _id];
            private _price = [_id, _city] call A3A_fnc_townUpgradePrice;
            private _installed = [_city, _id] call A3A_fnc_townUpgradeHas;
            private _onWay = (_city + "|" + _id) in A3A_townUpgradeTrucks;

            private _status = switch (true) do {
                case (_installed): { format ["<t color='#7fd27f'>%1</t>", localize "STR_antistasi_dialogs_buy_town_upgrades_installed"] };
                case (_onWay): { format ["<t color='#e0c060'>%1</t>", localize "STR_antistasi_dialogs_buy_town_upgrades_truck_on_way"] };
                default { format [localize "STR_antistasi_dialogs_buy_town_upgrades_price", _price] };
            };
            _lines pushBack format ["%1: %2<br/><t size='0.7'>%3</t>", _name, _status, format [localize format ["STR_A3A_fn_townUpgrades_desc_%1", _id], _bonus, _bonus2]];

            // Empty reason means the upgrade can be ordered
            private _blocker = call {
                if !(_canOrder) exitWith { localize "STR_A3A_fn_upgradeKits_membersOnly" };
                private _refusal = [_city, _id] call A3A_fnc_townUpgradeRefusal;
                if (_refusal != "") exitWith { _refusal };
                if (_funds < _price) exitWith { format [localize "STR_A3A_fn_upgradeKits_noMoney", _price] };
                if (_hr < A3A_siteUpgradeTruckHR) exitWith { format [localize "STR_A3A_fn_siteUpgrades_noHR", A3A_siteUpgradeTruckHR] };
                "";
            };

            _button ctrlSetText (switch (true) do {
                case (_installed): { format [localize "STR_antistasi_dialogs_buy_town_upgrades_buy_installed", _name] };
                case (_onWay): { format [localize "STR_antistasi_dialogs_buy_town_upgrades_buy_on_way", _name] };
                default { format [localize "STR_antistasi_dialogs_buy_town_upgrades_buy", _name, _price, A3A_siteUpgradeTruckHR] };
            });
            // Only an orderable button carries its upgrade id, "buyTownClicked" ignores the others
            _button setVariable ["id", ["", _id] select (_blocker == "")];
            _button ctrlEnable (_blocker == "");
            if (_blocker == "") then { _blocker = format [localize "STR_antistasi_dialogs_buy_town_upgrades_buy_tooltip", _name, _city, _price, A3A_siteUpgradeTruckHR, A3A_siteUpgradeTruckWait] };
            _button ctrlSetTooltip _blocker;
        } forEach A3A_townUpgradeOrder;

        _lines pushBack format [localize "STR_antistasi_dialogs_buy_site_upgrades_funds", _funds, _hr];
        _lines pushBack format ["<t size='0.7'>%1</t>", format [localize "STR_antistasi_dialogs_buy_town_upgrades_haul", A3A_siteUpgradeTruckHR, A3A_siteUpgradeTruckWait]];

        _title ctrlSetText _city;
        _info ctrlSetStructuredText parseText format ["<t size='0.8'>%1</t>", _lines joinString "<br/><br/>"];
    };

    case ("buyTownClicked"):
    {
        _params params [["_control", controlNull, [controlNull]]];
        private _city = _map getVariable ["selectedMarker", ""];
        private _id = _control getVariable ["id", ""];
        if (_id == "" or {!(_city in citiesX)}) exitWith {};
        _control ctrlEnable false;
        [_city, _id, player] remoteExecCall ["A3A_fnc_townUpgradeOrder", 2];
        // The order reaches this client with the next broadcast of A3A_townUpgradeTrucks and the faction money
        [] spawn {
            sleep 1;
            private _display = findDisplay A3A_IDD_MAINDIALOG;
            if (isNull _display or {!ctrlShown (_display displayCtrl A3A_IDC_SITESTAB)}) exitWith {};
            ["update"] call A3A_GUI_fnc_siteUpgradesTab;
        };
    };

    case ("buyClicked"):
    {
        private _marker = _map getVariable ["selectedMarker", ""];
        private _level = _buyButton getVariable ["level", 0];
        if (_marker == "" or _level < 1) exitWith {};
        _buyButton ctrlEnable false;
        [_marker, _level, player] remoteExecCall ["A3A_fnc_siteUpgradeOrder", 2];
        // The order reaches this client with the next broadcast of A3A_siteUpgradeTrucks and the faction money
        [] spawn {
            sleep 1;
            private _display = findDisplay A3A_IDD_MAINDIALOG;
            if (isNull _display or {!ctrlShown (_display displayCtrl A3A_IDC_SITESTAB)}) exitWith {};
            ["update"] call A3A_GUI_fnc_siteUpgradesTab;
        };
    };

    default
    {
        // Log error if attempting to call a mode that doesn't exist
        Error_1("Site upgrades tab mode does not exist: %1", _mode);
    };
};

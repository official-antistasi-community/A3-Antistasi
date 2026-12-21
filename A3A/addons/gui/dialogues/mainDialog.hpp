/*
  Main Dialog - aka the Y-menu
*/

#include "ids.inc"

class A3A_DummyDialog
{
    idd = -1;
    // Dumbass attempt to stop Arma crashing in map icon code: Preload the damned things.
    class Controls {
        class icon_0 : A3A_Picture {
            text = A3A_Icon_Map_Airport;
            colorText[] = {1,1,1,0.1};
            x = 0;
            y = 0;
            w = 32*pixelW;
            h = 32*pixelH;
        };
        class icon_1 : icon_0 {
            text = A3A_Icon_Map_Outpost;
            x = 32*pixelW;
        };
        class icon_2 : icon_0 {
            text = A3A_Icon_Map_Seaport;
            x = 64*pixelW;
        };
        class icon_3 : icon_0 {
            text = A3A_Icon_Map_Factory;
            x = 96*pixelW;
        };
        class icon_4 : icon_0 {
            text = A3A_Icon_Map_Resource;
            x = 128*pixelW;
        };
        class icon_5 : icon_0 {
            text = A3A_Icon_Map_City;
            x = 160*pixelW;
        };
        class icon_6 : icon_0 {
            text = A3A_Icon_Map_Roadblock;
            x = 192*pixelW;
        };
        class icon_7 : icon_0 {
            text = A3A_Icon_Map_Watchpost;
            x = 224*pixelW;
        };
        class icon_8 : icon_0 {
            text = A3A_Icon_Map_HQ;
            x = 256*pixelW;
        };
        class icon_9 : icon_0 {
            text = A3A_Icon_Map_Blank;
            x = 288*pixelW;
        };
        class icon_10 : icon_0 {
            text = A3A_Select_Marker;
            y = 32*pixelH;
        };
    };
};

// Commander tab action buttons: 8 high, small text on one line. A shortcut button draws its text from
// TextPos top instead of centring it, so top = (8 - 3.2) / 2 centres one line of GUI_TEXT_SIZE_SMALL
class A3A_CommanderShortcutButton : A3A_ShortcutButton
{
    size = GUI_TEXT_SIZE_SMALL;
    sizeEx = GUI_TEXT_SIZE_SMALL;

    class TextPos
    {
        left = 1 * GRID_W;
        right = 1 * GRID_W;
        top = 2.4 * GRID_H;
        bottom = 0;
    };
};

// For labels that wrap onto two lines (in English): top = (8 - 2 * 3.2) / 2 centres both lines
class A3A_CommanderShortcutButton2Lines : A3A_CommanderShortcutButton
{
    class TextPos : TextPos
    {
        top = 0.8 * GRID_H;
    };
};

// Admin tab action buttons: 10 high, labels on two lines set by the admin tab update.
// Text size 3.6 (between SMALL and MEDIUM); top = (10 - 2 * 3.6) / 2 centres the two lines
class A3A_AdminShortcutButton : A3A_ShortcutButton
{
    size = GRID_H * 3.6;
    sizeEx = GRID_H * 3.6;

    class TextPos
    {
        left = 1 * GRID_W;
        right = 1 * GRID_W;
        top = 1.4 * GRID_H;
        bottom = 0;
    };
};

// Tab strip: the tab buttons share the dialog width equally. Bump the count when adding a tab.
#define TAB_BUTTON_COUNT 8
#define TAB_BUTTON_W (DIALOG_W / TAB_BUTTON_COUNT)

class A3A_MainDialog : A3A_TabbedDialog
{
    idd = A3A_IDD_MAINDIALOG;
    onLoad = "[""onLoad""] spawn A3A_GUI_fnc_mainDialog";
    onUnload = "[""onUnload""] call A3A_GUI_fnc_mainDialog";

    class Controls
    {
        class TitlebarText : A3A_TitlebarText
        {
            idc = A3A_IDC_MAINDIALOGTITLEBAR;
            text = $STR_antistasi_dialogs_main_titlebar;
            x = DIALOG_X;
            y = DIALOG_Y - 10 * GRID_H;
            w = DIALOG_W * GRID_W;
            h = 5 * GRID_H;
        };

        // Faction fuel and munitions in the title bar, after the title. Only the commander and sub-commanders
        // see it: the updateSupplies mode of fn_mainDialog writes the text, moves it to the end of the title
        // (x below is the fallback) and hides it for everyone else
        class TitlebarSuppliesText : A3A_StructuredText
        {
            idc = A3A_IDC_MAINDIALOGTITLEBARSUPPLIES;
            show = false;
            tooltip = $STR_antistasi_dialogs_main_supplies_tooltip;
            x = DIALOG_X + 45 * GRID_W;
            y = DIALOG_Y - 9.6 * GRID_H;
            w = 70 * GRID_W;
            h = 4.5 * GRID_H;
        };

        class TabButtons : A3A_ControlsGroupNoScrollbars
        {
            idc = A3A_IDC_MAINDIALOGTABBUTTONS;
            x = DIALOG_X;
            y = DIALOG_Y - 5 * GRID_H;
            w = DIALOG_W * GRID_W;
            h = 5 * GRID_H;

            class Controls
            {
                // Slots left to right: Player, Commander, Admin, Towns, Garrisons, Chronicle, Players, Factions (admin only).
                // For non-admins Admin and Factions are hidden and fn_mainDialog "onLoad" moves Towns..Players one slot left.
                class PlayerTabButton : A3A_Button
                {
                    idc = A3A_IDC_PLAYERTABBUTTON;
                    text = $STR_antistasi_dialogs_main_player_tab_button;
                    onButtonClick = "[""switchTab"", [""player""]] call A3A_GUI_fnc_mainDialog;";
                    x = 0;
                    y = 0;
                    w = TAB_BUTTON_W * GRID_W;
                    h = 5 * GRID_H;
                };

                class CommanderTabButton : A3A_Button
                {
                    idc = A3A_IDC_COMMANDERTABBUTTON;
                    text = $STR_antistasi_dialogs_main_commander_tab_button;
                    onButtonClick = "[""switchTab"", [""commander""]] call A3A_GUI_fnc_mainDialog;";
                    x = 1 * TAB_BUTTON_W * GRID_W;
                    y = 0;
                    w = TAB_BUTTON_W * GRID_W;
                    h = 5 * GRID_H;
                };

                class AdminTabButton : A3A_Button
                {
                    idc = A3A_IDC_ADMINTABBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_tab_button;
                    onButtonClick = "[""switchTab"", [""admin""]] call A3A_GUI_fnc_mainDialog;";
                    x = 2 * TAB_BUTTON_W * GRID_W;
                    y = 0;
                    w = TAB_BUTTON_W * GRID_W;
                    h = 5 * GRID_H;
                };

                class TownsTabButton : A3A_Button
                {
                    idc = A3A_IDC_TOWNSTABBUTTON;
                    text = $STR_antistasi_dialogs_main_towns_tab_button;
                    onButtonClick = "[""switchTab"", [""towns""]] call A3A_GUI_fnc_mainDialog;";
                    x = 3 * TAB_BUTTON_W * GRID_W;
                    y = 0;
                    w = TAB_BUTTON_W * GRID_W;
                    h = 5 * GRID_H;
                };

                class GarrisonsTabButton : A3A_Button
                {
                    idc = A3A_IDC_GARRISONSTABBUTTON;
                    text = $STR_antistasi_dialogs_main_garrisons_tab_button;
                    onButtonClick = "[""switchTab"", [""garrisons""]] call A3A_GUI_fnc_mainDialog;";
                    x = 4 * TAB_BUTTON_W * GRID_W;
                    y = 0;
                    w = TAB_BUTTON_W * GRID_W;
                    h = 5 * GRID_H;
                };

                class ChronicleTabButton : A3A_Button
                {
                    idc = A3A_IDC_CHRONICLETABBUTTON;
                    text = $STR_antistasi_dialogs_main_chronicle_tab_button;
                    onButtonClick = "[""switchTab"", [""chronicle""]] call A3A_GUI_fnc_mainDialog;";
                    x = 5 * TAB_BUTTON_W * GRID_W;
                    y = 0;
                    w = TAB_BUTTON_W * GRID_W;
                    h = 5 * GRID_H;
                };

                class PlayerStatsTabButton : A3A_Button
                {
                    idc = A3A_IDC_PLAYERSTATSTABBUTTON;
                    text = $STR_antistasi_dialogs_main_playerstats_tab_button;
                    onButtonClick = "[""switchTab"", [""playerstats""]] call A3A_GUI_fnc_mainDialog;";
                    x = 6 * TAB_BUTTON_W * GRID_W;
                    y = 0;
                    w = TAB_BUTTON_W * GRID_W;
                    h = 5 * GRID_H;
                };

                class FactionDebugTabButton : A3A_Button
                {
                    idc = A3A_IDC_FACTIONDEBUGTABBUTTON;
                    text = $STR_antistasi_dialogs_main_factiondebug_tab_button;
                    tooltip = $STR_antistasi_dialogs_main_factiondebug_tab_tooltip;
                    onButtonClick = "[""switchTab"", [""factiondebug""]] call A3A_GUI_fnc_mainDialog;";
                    x = 7 * TAB_BUTTON_W * GRID_W;
                    y = 0;
                    w = TAB_BUTTON_W * GRID_W;
                    h = 5 * GRID_H;
                };
            };
        };


        ///////////////
        // MAIN TABS //
        ///////////////

        class PlayerTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_PLAYERTAB;
            show = false;

            class Controls
            {
                // Left side button column
                // Not scrollable: buttons are 8 high on an 11 pitch, icons 6x6 centred on their button.
                // 7 buttons end at 74; the tab has room for 87 below y = 11.
                class PlayerButtonsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_PLAYERBUTTONSGROUP;
                    x = 8 * GRID_W;
                    y = 11 * GRID_H;
                    w = 60 * GRID_W;
                    h = 74 * GRID_H;

                    class controls
                    {
                        // Undercover, second row (below Fast Travel)
                        class UndercoverIcon : A3A_Picture
                        {
                            idc = A3A_IDC_UNDERCOVERICON;
                            text = A3A_Icon_Undercover;
                            x = 1 * GRID_W;
                            y = 12 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class UndercoverButton : A3A_Button
                        {
                            idc = A3A_IDC_UNDERCOVERBUTTON;
                            text = $STR_antistasi_dialogs_main_undercover;
                            // onButtonClick = "[] call A3A_fnc_goUndercover; closeDialog 0";
                            sizeEx = GUI_TEXT_SIZE_LARGE;
                            colorText[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_YELLOW_DISABLED;
                            x = 12 * GRID_W;
                            y = 11 * GRID_H;
                            w = 36 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Fast Travel, first row
                        class FastTravelIcon : A3A_Picture
                        {
                            idc = A3A_IDC_FASTTRAVELICON;
                            text = A3A_Icon_FastTravel;
                            x = 1 * GRID_W;
                            y = 1 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class FastTravelButton : A3A_Button
                        {
                            idc = A3A_IDC_FASTTRAVELBUTTON;
                            text = $STR_antistasi_dialogs_main_fast_travel;
                            tooltip = $STR_antistasi_dialogs_main_fast_travel_tooltip;
                            onButtonClick = "[""setHcMode"", [false]] call A3A_GUI_fnc_fastTravelTab; [""switchTab"", [""fasttravel""]] call A3A_GUI_fnc_mainDialog";
                            sizeEx = GUI_TEXT_SIZE_LARGE;
                            colorText[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_YELLOW_DISABLED;
                            x = 12 * GRID_W;
                            y = 0;
                            w = 36 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Air Taxi
                        class AirTaxiIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AIRTAXIICON;
                            text = A3A_Icon_AirTaxi;
                            x = 1 * GRID_W;
                            y = 23 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class AirTaxiButton : A3A_Button
                        {
                            idc = A3A_IDC_AIRTAXIBUTTON;
                            text = $STR_antistasi_dialogs_main_air_taxi;
                            tooltip = $STR_antistasi_dialogs_main_air_taxi_tooltip;
                            onButtonClick = "[""switchTab"", [""airtaxi""]] call A3A_GUI_fnc_mainDialog;";
                            sizeEx = GUI_TEXT_SIZE_LARGE;
                            x = 12 * GRID_W;
                            y = 22 * GRID_H;
                            w = 36 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Construct
                        class ConstructIcon : A3A_Picture
                        {
                            idc = A3A_IDC_CONSTRUCTICON;
                            text = A3A_Icon_Construct;
                            x = 1 * GRID_W;
                            y = 34 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class ConstructButton : A3A_Button
                        {
                            idc = A3A_IDC_CONSTRUCTBUTTON;
                            //text = $STR_antistasi_dialogs_main_construct;
                            text = $STR_antistasi_dialogs_main_warstatus_main;
                            onButtonClick = "[""switchTab"", [""warstatus""]] call A3A_GUI_fnc_mainDialog;";
                            sizeEx = GUI_TEXT_SIZE_LARGE;
                            x = 12 * GRID_W;
                            y = 33 * GRID_H;
                            w = 36 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // AI Management
                        class AIManagementIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AIMANAGEMENTICON;
                            text = A3A_Icon_AI_Management;
                            x = 1 * GRID_W;
                            y = 45 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class AIManagementButton : A3A_Button
                        {
                            idc = A3A_IDC_AIMANAGEMENTBUTTON;
                            text = $STR_antistasi_dialogs_main_ai_management;
                            onButtonClick = "[""switchTab"", [""aimanagement""]] call A3A_GUI_fnc_mainDialog;";
                            sizeEx = GUI_TEXT_SIZE_LARGE;
                            x = 12 * GRID_W;
                            y = 44 * GRID_H;
                            w = 36 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Loot crate delivery
                        class LootCrateIcon : A3A_Picture
                        {
                            idc = A3A_IDC_LOOTCRATEICON;
                            text = A3A_Icon_LootCrate;
                            x = 1 * GRID_W;
                            y = 56 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class LootCrateButton : A3A_Button
                        {
                            idc = A3A_IDC_LOOTCRATEBUTTON;
                            text = $STR_antistasi_dialogs_main_loot_crate;
                            tooltip = $STR_antistasi_dialogs_main_loot_crate_tooltip;
                            onButtonClick = "[] spawn {closeDialog 0; sleep 0.01; createDialog ""A3A_LootDeliveryDialog""};";
                            sizeEx = GUI_TEXT_SIZE_LARGE;
                            x = 12 * GRID_W;
                            y = 55 * GRID_H;
                            w = 36 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Deliver Vehicle
                        class DeliverVehicleIcon : A3A_Picture
                        {
                            idc = A3A_IDC_DELIVERVEHICLEICON;
                            text = A3A_Icon_DeliverVehicle;
                            x = 1 * GRID_W;
                            y = 67 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class DeliverVehicleButton : A3A_Button
                        {
                            idc = A3A_IDC_DELIVERVEHICLEBUTTON;
                            text = $STR_antistasi_dialogs_main_deliver_vehicle;
                            tooltip = $STR_antistasi_dialogs_main_deliver_vehicle_tooltip;
                            onButtonClick = "[""switchTab"", [""delivervehicle""]] call A3A_GUI_fnc_mainDialog;";
                            sizeEx = GUI_TEXT_SIZE_LARGE;
                            x = 12 * GRID_W;
                            y = 66 * GRID_H;
                            w = 36 * GRID_W;
                            h = 8 * GRID_H;
                        };
                    };
                };


                // Right side content

                // Player info area
                class PlayerNameText : A3A_Text
                {
                    idc = A3A_IDC_PLAYERNAMETEXT;
                    text = "";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    colorBackground[] = A3A_COLOR_BLACK;
                    x = 70 * GRID_W;
                    y = 7 * GRID_H;
                    w = 90 * GRID_W;
                    h = 6 * GRID_H;
                };

                class PlayerRankText : A3A_Text
                {
                    idc = A3A_IDC_PLAYERRANKTEXT;
                    colorText[] = A3A_COLOR_TEXT_DARKER;
                    style = ST_RIGHT;
                    x = 117 * GRID_W;
                    y = 8 * GRID_H;
                    w = 30 * GRID_W;
                    h = 4 * GRID_H;
                };

                class PlayerRankPicture : A3A_Picture
                {
                    idc = A3A_IDC_PLAYERRANKPICTURE;
                    colorText[] = A3A_COLOR_TEXT_DARKER;
                    x = 147 * GRID_W;
                    y = 8 * GRID_H;
                    w = 4 * GRID_W;
                    h = 4 * GRID_H;
                };

                class AliveLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_player_timeAlive;
                    x = 98 * GRID_W;
                    y = 17 * GRID_H;
                    w = 30 * GRID_W;
                    h = 4 * GRID_H;
                };

                class AliveText : A3A_Text
                {
                    idc = A3A_IDC_ALIVETEXT;
                    style = ST_RIGHT;
                    text = "";
                    x = 130 * GRID_W;
                    y = 17 * GRID_H;
                    w = 22 * GRID_W;
                    h = 4 * GRID_H;
                };

                class MissionsLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_player_missions;
                    x = 98 * GRID_W;
                    y = 22 * GRID_H;
                    w = 30 * GRID_W;
                    h = 4 * GRID_H;
                };

                class MissionsText : A3A_Text
                {
                    idc = A3A_IDC_MISSIONSTEXT;
                    style = ST_RIGHT;
                    text = "";
                    x = 130 * GRID_W;
                    y = 22 * GRID_H;
                    w = 22 * GRID_W;
                    h = 4 * GRID_H;
                };

                class KillsLabel : A3A_Text
                {
                    idc = A3A_IDC_KILLSLABEL;
                    text = $STR_antistasi_dialogs_player_kills;
                    x = 98 * GRID_W;
                    y = 27 * GRID_H;
                    w = 30 * GRID_W;
                    h = 4 * GRID_H;
                };

                class KillsText : A3A_Text
                {
                    idc = A3A_IDC_KILLSTEXT;
                    style = ST_RIGHT;
                    text = "";
                    x = 130 * GRID_W;
                    y = 27 * GRID_H;
                    w = 22 * GRID_W;
                    h = 4 * GRID_H;
                };

                class CommanderBackground : A3A_Background
                {
                    idc = -1;
                    x = 74 * GRID_W;
                    y = 17 * GRID_H;
                    w = 22 * GRID_W;
                    h = 14 * GRID_H;
                };

                class CommanderPicture : A3A_Picture
                {
                    idc = A3A_IDC_COMMANDERPICTURE;
                    colorText[] = {1,0.9,0.5,1};
                    colorShadow[] = A3A_COLOR_BLACK;
                    shadow = 2;
                    text = A3A_Icon_PlayerCommander;
                    x = 79 * GRID_W;
                    y = 16 * GRID_H;
                    w = 12 * GRID_W;
                    h = 12 * GRID_H;
                };

                class CommanderText : A3A_Text
                {
                    idc = A3A_IDC_COMMANDERTEXT;
                    style = ST_CENTER;
                    colorText[] = {1,0.9,0.5,1};
                    colorShadow[] = A3A_COLOR_BLACK;
                    shadow = 2;
                    x = 74 * GRID_W;
                    y = 25 * GRID_H;
                    w = 22 * GRID_W;
                    h = 4 * GRID_H;
                };

                class CommanderButton : A3A_Button
                {
                    idc = A3A_IDC_COMMANDERBUTTON;
                    onButtonClick = "[player, cursorTarget] remoteExecCall [""A3A_fnc_theBossToggleEligibility"", 2];";
                    x = 74 * GRID_W;
                    y = 34 * GRID_H;
                    w = 22 * GRID_W;
                    h = 12 * GRID_H;
                };

                class MoneyText : A3A_TextMulti
                {
                    idc = A3A_IDC_MONEYTEXT;
                    text = "";
                    colorBackground[] = {0,0,0,0.5};
                    x = 98 * GRID_W;
                    y = 34 * GRID_H;
                    w = 30 * GRID_W;
                    h = 12 * GRID_H;
                };

                class DonateButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_DONATEBUTTON;
                    text = $STR_antistasi_dialogs_main_donate;
                    onButtonClick = "[""switchTab"", [""donate""]] call A3A_GUI_fnc_mainDialog;";
                    x = 130 * GRID_W;
                    y = 34 * GRID_H;
                    w = 22 * GRID_W;
                    h = 12 * GRID_H;
                };

                // Hide top bar checkbox
                class HideTopBarLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_hide_top_bar;
                    x = 98 * GRID_W;
                    y = 47 * GRID_H;
                    w = 26 * GRID_W;
                    h = 4 * GRID_H;
                };

                class HideTopBarCheckBox :A3A_CheckBox
                {
                    idc = A3A_IDC_HIDETOPBARCHECKBOX;
                    onCheckedChanged = "params [""_control"", ""_checked""]; [""uiEvent_hideTopBarCheckBox_checked"", [_checked]] call A3A_GUI_fnc_mainDialog;";
                    x = 124 * GRID_W;
                    y = 47 * GRID_H;
                    w = 4 * GRID_W;
                    h = 4 * GRID_H;
                };

                // Context section
                class ContextLabel : A3A_SectionLabelRight
                {
                    idc = A3A_IDC_CONTEXTLABEL;
                    text = $STR_antistasi_dialogs_context_title;
                    x = 70 * GRID_W;
                    y = 53 * GRID_H;
                    w = 90 * GRID_W;
                    h = 4 * GRID_H;
                };

                class NoActionsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_NOACTIONSGROUP;
                    x = 74 * GRID_W;
                    y = 64 * GRID_H;
                    w = 78 * GRID_W;
                    h = 36 * GRID_H;

                    class controls
                    {
                        class NoActionsText : A3A_Text
                        {
                            idc = A3A_IDC_NOACTIONSTEXT;
                            style = ST_CENTER;
                            text = $STR_antistasi_dialogs_main_no_actions;
                            colorText[] = {0.7,0.7,0.7,1};
                            colorBackground[] = {0,0,0,0.5};
                            x = 0;
                            y = 0;
                            w = 78 * GRID_W;
                            h = 26 * GRID_H;
                        };
                    };
                };

                class ContextGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_PLAYERCONTEXTGROUP;
                    x = 74 * GRID_W;
                    y = 64 * GRID_H;
                    w = 78 * GRID_W;
                    h = 36 * GRID_H;

                    class controls
                    {
                        class VehiclePicture : A3A_Picture
                        {
                            idc = A3A_IDC_VEHICLEPICTURE;
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 30 * GRID_W;
                            h = 17 * GRID_H;
                        };

                        class VehicleNameBackground : A3A_Background
                        {
                            idc = A3A_IDC_VEHICLENAMEBACKGROUND;
                            x = 0;
                            y = 17 * GRID_H;
                            w = 30 * GRID_W;
                            h = 9 * GRID_H;
                        };

                        class VehicleNameLabel : A3A_TextMulti
                        {
                            idc = A3A_IDC_VEHICLENAMELABEL;
                            style = ST_MULTI + ST_CENTER + ST_NO_RECT;
                            x = 1 * GRID_W;
                            // Sub-grid position works here because it's only text with transparent background:
                            y = 17.5 * GRID_H;
                            w = 28 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Single1 + Single2 share the first row with ContextActionHoriz1, Single3 + Single4 the second row
                        // with ContextActionHoriz2. fn_buildContextMenu shows either the two halves or the full-width button of
                        // a row: vehicles use Single1 (Garage) + Single2 (Vehicle Arsenal), construction and HQ use Horiz1/Horiz2.
                        // Shortcut buttons so the label can take two lines: fn_buildContextMenu sets it with
                        // ctrlSetStructuredText and a <br /> in the string, like the air support bomb buttons
                        class ContextActionSingle1 : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_CONTEXTSINGLE1BUTTON;
                            x = 32 * GRID_W;
                            y = 0 * GRID_H;
                            w = 22 * GRID_W;
                            h = 12 * GRID_H;
                        };

                        class ContextActionSingle2 : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_CONTEXTSINGLE2BUTTON;
                            x = 56 * GRID_W;
                            y = 0 * GRID_H;
                            w = 22 * GRID_W;
                            h = 12 * GRID_H;
                        };

                        class ContextActionSingle3 : A3A_Button
                        {
                            idc = A3A_IDC_CONTEXTSINGLE3BUTTON;
                            x = 32 * GRID_W;
                            y = 14 * GRID_H;
                            w = 22 * GRID_W;
                            h = 12 * GRID_H;
                        };

                        class ContextActionSingle4 : A3A_ShortcutButton
                        { // puedes ajustar estilo en SQF?
                            idc = A3A_IDC_CONTEXTSINGLE4BUTTON;
                            x = 56 * GRID_W;
                            y = 14 * GRID_H;
                            w = 22 * GRID_W;
                            h = 12 * GRID_H;
                        };

                        // Overlaps ContextActionSingle1 + Single2, and Horiz2 overlaps Single3 + Single4: see the comment above Single1
                        class ContextActionHoriz1 : A3A_Button
                        {
                            idc = A3A_IDC_CONTEXTHORIZ1BUTTON;
                            x = 32 * GRID_W;
                            y = 0 * GRID_H;
                            w = 46 * GRID_W;
                            h = 12 * GRID_H;
                        };

                        class ContextActionHoriz2 : A3A_Button
                        {
                            idc = A3A_IDC_CONTEXTHORIZ2BUTTON;
                            x = 32 * GRID_W;
                            y = 14 * GRID_H;
                            w = 46 * GRID_W;
                            h = 12 * GRID_H;
                        };
                    };
                };
                // End of playerTab controlsGroup content
            };
        };

        // Map misbehaves inside controlsGroups, hence this is placed outside
        // See controls.hpp for details
        class CommanderMap : A3A_MapControl
        {
            idc = A3A_IDC_COMMANDERMAP;
            onMouseButtonClick = "[""commanderMapClicked"", [[_this select 2, _this select 3]]] call A3A_GUI_fnc_commanderTab";
            x = CENTER_X(DIALOG_W) + 68 * GRID_W;
            y = CENTER_Y(DIALOG_H) + 8 * GRID_H;
            w = 84 * GRID_W;
            h = 84 * GRID_H;

            // Hide map markers
            showMarkers = false;

            // Fade satellite texture a bit
            maxSatelliteAlpha = 0.75;
            alphaFadeStartScale = 3.0;
            alphaFadeEndScale = 3.0;

            // Set zoom levels
            scaleMin = 0.01; // 0.2 = Smallest scale showing the 100m grid
            scaleDefault = 0.325; // 0.325 = Largest scale forests still are visible
            scaleMax = 1; // 2 = Max zoom level
        };

        class CommanderTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_COMMANDERTAB;
            // Width set to smaller than usual to avoid an issue where
            // pressing anything other than the map would (invisibly) cover up the
            // map control, making it unclickable
            w = 68 * GRID_W;
            show = false;

            class Controls
            {
                // Main group list
                class MultipleGroupsBackground : A3A_Background
                {
                    idc = A3A_IDC_HCMULTIPLEGROUPSBACKGROUND;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 54 * GRID_W;
                    h = 80 * GRID_H;
                };

                class MultipleGroupsLabel : A3A_SectionLabelRight
                {
                    text = $STR_antistasi_dialogs_main_hc_groups_label;
                    idc = A3A_IDC_HCMULTIPLEGROUPSLABEL;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 54 * GRID_W;
                    h = 4 * GRID_H;
                };

                class MultipleGroupsView : A3A_ControlsGroupNoHScrollbars
                {
                    idc = A3A_IDC_HCMULTIPLEGROUPSVIEW;
                    x = 8 * GRID_W;
                    y = 13 * GRID_H;
                    w = 58 * GRID_W;
                    h = 75 * GRID_H;

                    class controls {}; // Intentionally empty, controls generated by script
                };

                // Viewing a single group
                class SingleGroupView : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_HCSINGLEGROUPVIEW;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 54 * GRID_W;
                    h = 80 * GRID_H;

                    class controls
                    {
                        class GroupNameLabel : A3A_Button_Left
                        {
                            idc = A3A_IDC_HCGROUPNAME;
                            text = "";
                            onButtonClick = "[""groupNameLabelClicked""] call A3A_GUI_fnc_commanderTab";
                            x = 0;
                            y = 0;
                            w = 42 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class FastTravelHCButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_HCFASTTRAVELBUTTON;
                            textureNoShortcut = A3A_Icon_FastTravel;
                            tooltip = $STR_antistasi_dialogs_main_fast_travel;
                            onButtonClick = "[""groupFastTravelButtonClicked""] call A3A_GUI_fnc_commanderTab";
                            x = 42 * GRID_W;
                            y = 0 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;

                            class ShortcutPos
                            {
                            	left = 0;
                            	top = 0;
                            	w = 6 * GRID_W;
                            	h = 6 * GRID_H;
                            };
                        };

                        class RemoteControlHCButton : A3A_ShortcutButton
                        {
                            idc = -1;
                            textureNoShortcut = A3A_Icon_Remotecontrol;
                            tooltip = $STR_antistasi_dialogs_main_remote_control_tooltip;
                            onButtonClick = "[""groupRemoteControlButtonClicked""] call A3A_GUI_fnc_commanderTab";
                            x = 48 * GRID_W;
                            y = 0 * GRID_H;
                            w = 6 * GRID_W;
                            h = 6 * GRID_H;

                            class ShortcutPos
                            {
                            	left = 0;
                            	top = 0;
                            	w = 6 * GRID_W;
                            	h = 6 * GRID_H;
                            };
                        };

                        class GroupBackground : A3A_Background
                        {
                            idc = -1;
                            x = 0;
                            y = 6 * GRID_H;
                            w = 54 * GRID_W;
                            h = 62 * GRID_H;
                        };

                        class IconsControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = A3A_IDC_HCGROUPSTATUSICONS;
                            x = 22 * GRID_W;
                            y = 8 * GRID_H;
                            w = 30 * GRID_W;
                            h = 6 * GRID_H;

                            class controls {}; // Intentionally empty, controls generated by script
                        };

                        class GroupUnitCountIcon : A3A_Picture
                        {
                            idc = -1;
                            text = A3A_Icon_GroupUnitCount;
                            tooltip = $STR_antistasi_dialogs_main_hc_unit_count_tooltip;
                            x = 2 * GRID_W;
                            y = 8 * GRID_H;
                            w = 4 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class GroupUnitCountText : A3A_Text
                        {
                            idc = A3A_IDC_HCGROUPCOUNT;
                            text = "10 / 10";
                            tooltip = $STR_antistasi_dialogs_main_hc_unit_count_tooltip;
                            x = 6 * GRID_W;
                            y = 8 * GRID_H;
                            w = 16 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class GroupCombatModeLabel : A3A_Text
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_combat_mode;
                            x = 0;
                            y = 15 * GRID_H;
                            w = 24 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class GroupCombatModeText : A3A_Text
                        {
                            idc = A3A_IDC_HCGROUPCOMBATMODE;
                            style = ST_RIGHT;
                            text = "";
                            x = 28 * GRID_W;
                            y = 15 * GRID_H;
                            w = 24 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class GroupVehicleLabel : A3A_Text
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_vehicle;
                            x = 0;
                            y = 20 * GRID_H;
                            w = 24 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class GroupVehicleText : A3A_StructuredText
                        {
                            idc = A3A_IDC_HCGROUPVEHICLE;
                            // style = ST_RIGHT + ST_MULTI;
                            x = 28 * GRID_W;
                            y = 20 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };


                        class FireMissionButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_HCFIREMISSIONBUTTON;
                            text = $STR_antistasi_dialogs_main_hc_fire_mission_button;
                            onButtonClick = "[""updateFireMissionView""] call A3A_GUI_fnc_commanderTab;";
                            x = 28 * GRID_W;
                            y = 30 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Left of FireMissionButton, above MountButton (same x as the buttons below it).
                        // Enabled by fn_commanderTab "updateSingleGroupView" only while the squad is at the HQ
                        class RearmButton : A3A_Button
                        {
                            idc = A3A_IDC_HCREARMBUTTON;
                            text = $STR_antistasi_dialogs_main_hc_rearm;
                            tooltip = $STR_antistasi_dialogs_main_hc_rearm_tooltip;
                            onButtonClick = "[""groupRearmButtonClicked""] call A3A_GUI_fnc_commanderTab";
                            x = 2 * GRID_H;
                            y = 30 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class MountButton : A3A_Button
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_mount; // TODO UI-update: update on mount status
                            onButtonClick = "[""groupMountButtonClicked""] call A3A_GUI_fnc_commanderTab";
                            x = 2 * GRID_H;
                            y = 40 * GRID_H;
                            w = 24 * GRID_W;
                            h = 12 * GRID_H;
                        };

                        class AddVehicleButton : A3A_Button
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_add_vehicle;
                            onButtonClick = "[""groupAddVehicleButtonClicked""] call A3A_GUI_fnc_commanderTab";
                            x = 2 * GRID_H;
                            y = 54 * GRID_H;
                            w = 24 * GRID_W;
                            h = 12 * GRID_H;
                        };

                        class GarrisonButton : A3A_Button
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_garrison;
                            onButtonClick = "[""groupGarrisonButtonClicked""] call A3A_GUI_fnc_commanderTab";
                            x = 28 * GRID_W;
                            y = 40 * GRID_H;
                            w = 24 * GRID_W;
                            h = 12 * GRID_H;
                        };

                        class DismissButton : A3A_Button
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_dismiss;
                            onButtonClick = "[""groupDismissButtonClicked""] call A3A_GUI_fnc_commanderTab";
                            x = 28 * GRID_W;
                            y = 54 * GRID_H;
                            w = 24 * GRID_W;
                            h = 12 * GRID_H;
                        };
                    }; // End of SingleGroupView controls
                };


                // Fire mission view. MissionAreaControlsGroup uses the same rectangle, the two are never shown together
                class FireMissionControlsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_FIREMISSONCONTROLSGROUP;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 54 * GRID_W;
                    h = 68 * GRID_H;

                    class controls
                    {
                        // Label also works as a back button
                        class FireMissionLabel : A3A_Button_Left
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_fire_mission_label;
                            onButtonClick = "[""update""] call A3A_GUI_fnc_commanderTab;";
                            x = 0;
                            y = 0;
                            w = 54 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class FireMissionBackground : A3A_Background
                        {
                            idc = -1;
                            x = 0;
                            y = 6 * GRID_H;
                            w = 54 * GRID_W;
                            h = 62 * GRID_H;
                        };

                        class AmmoLabel : A3A_SectionLabelRight
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_fire_mission_ammo;
                            x = 2 * GRID_W;
                            y = 8 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ShellTypeLabel : A3A_Text
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_hc_fire_mission_shell_type_label;
                            colorBackground[] = A3A_COLOR_BACKGROUND;
                            x = 2 * GRID_W;
                            y = 13 * GRID_H;
                            w = 20 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ShellTypeBox: A3A_ComboBox_Small 
                        {
                            idc = A3A_IDC_SHELLTYPEBOX;
                            onLBSelChanged = "[""fireMissionSelectionChanged"",[""roundType""]] call A3A_GUI_fnc_commanderTab;";
                            x = 22 * GRID_W;
                            y = 13 * GRID_H;
                            w = 30 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class AttributeLabel : A3A_Text
                        {
                            idc = A3A_IDC_ATTRIBUTELABEL;
                            text = "";
                            colorBackground[] = A3A_COLOR_BACKGROUND;
                            x = 2 * GRID_W;
                            y = 18 * GRID_H;
                            w = 25 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class AttributeText : A3A_Text
                        {
                            idc = A3A_IDC_ATTRIBUTETEXT;
                            text = "";
                            colorBackground[] = A3A_COLOR_BACKGROUND;
                            style = ST_RIGHT;
                            x = 27 * GRID_W;
                            y = 18 * GRID_H;
                            w = 25 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class MissionTypeControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = -1;
                            x = 2 * GRID_W;
                            y = 27 * GRID_H;
                            w = 50 * GRID_W;
                            h = 8 * GRID_H;

                            class controls
                            {
                                class MissionTypeLabel : A3A_Text
                                {
                                    idc = -1;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_type_label;
                                    colorBackground[] = A3A_COLOR_BACKGROUND;
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 20 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class PointStrikeButton : A3A_Button
                                {
                                    idc = A3A_IDC_POINTSTRIKEBUTTON;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_type_point;
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    tooltip = $STR_antistasi_dialogs_main_hc_fire_mission_desc_point;
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""point""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 20 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 15 * GRID_W;
                                    h = 4 * GRID_H;

                                    // Colors are a bit different on these because we use them as radio buttons
                                    // We disable them to show that they are active
                                    colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                                    colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                                };

                                class BarrageButton : A3A_Button
                                {
                                    idc = A3A_IDC_BARRAGEBUTTON;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_type_barrage;
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    tooltip = $STR_antistasi_dialogs_main_hc_fire_mission_desc_barrage;
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""barrage""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 35 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 15 * GRID_W;
                                    h = 4 * GRID_H;

                                    // Colors, see point button for clarification
                                    colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                                    colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                                };

                                class SuppressButton : A3A_Button
                                {
                                    idc = A3A_IDC_SUPPRESSBUTTON;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_type_suppress;
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    tooltip = $STR_antistasi_dialogs_main_hc_fire_mission_desc_suppress;
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""suppress""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 20 * GRID_W;
                                    y = 4 * GRID_H;
                                    w = 15 * GRID_W;
                                    h = 4 * GRID_H;

                                    // Colors, see point button for clarification
                                    colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                                    colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                                };

                                class ContButton : A3A_Button
                                {
                                    idc = A3A_IDC_CONTBUTTON;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_type_cont;
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    tooltip = $STR_antistasi_dialogs_main_hc_fire_mission_desc_cont;
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""cont""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 35 * GRID_W;
                                    y = 4 * GRID_H;
                                    w = 15 * GRID_W;
                                    h = 4 * GRID_H;

                                    // Colors, see point button for clarification
                                    colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                                    colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                                };
                            };
                        };

                        class RoundsControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = A3A_IDC_ROUNDSCONTROLSGROUP;
                            x = 2 * GRID_W;
                            y = 37 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;

                            class controls
                            {
                                class RoundsLabel : A3A_Text
                                {
                                    idc = -1;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_rounds_label;
                                    colorBackground[] = A3A_COLOR_BACKGROUND;
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 20 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class RoundsEditbox : A3A_Edit
                                {
                                    idc = A3A_IDC_ROUNDSEDITBOX;
                                    text = "0";
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    style = ST_RIGHT + ST_NO_RECT;
                                    onLoad = "_this#0 ctrlEnable false";
                                    colorDisabled[] = A3A_COLOR_TEXT;
                                    colorBackground[] = A3A_COLOR_BLACK;
                                    x = 20 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 22 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class AddRoundsButton : A3A_Button
                                {
                                    idc = A3A_IDC_ADDROUNDSBUTTON;
                                    text = "+";
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""addround""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 42 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 4 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class SubRoundsButton : A3A_Button
                                {
                                    idc = A3A_IDC_SUBROUNDSBUTTON;
                                    text = "-";
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""subround""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 46 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 4 * GRID_W;
                                    h = 4 * GRID_H;
                                };
                            };
                        };

                        class StartPositionControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = A3A_IDC_STARTPOSITIONCONTROLSGROUP;
                            x = 2 * GRID_W;
                            y = 42 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;

                            class controls
                            {
                                class StartPositionLabel : A3A_Text
                                {
                                    idc = A3A_IDC_STARTPOSITIONLABEL;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_position_label;
                                    colorBackground[] = A3A_COLOR_BACKGROUND;
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 20 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class StartPositionEditbox : A3A_Edit
                                {
                                    idc = A3A_IDC_STARTPOSITIONEDITBOX;
                                    text = "";
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    style = ST_RIGHT + ST_NO_RECT;
                                    onLoad = "_this#0 ctrlEnable false";
                                    colorDisabled[] = A3A_COLOR_TEXT;
                                    colorBackground[] = A3A_COLOR_BLACK;
                                    x = 20 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 22 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class SetStartPositionButton : A3A_Button
                                {
                                    idc = -1;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_set;
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""setstart""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 42 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 8 * GRID_W;
                                    h = 4 * GRID_H;
                                };
                            };
                        };

                        class EndPositionControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = A3A_IDC_ENDPOSITIONCONTROLSGROUP;
                            x = 2 * GRID_W;
                            y = 47 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;

                            class controls
                            {
                                class EndPositionLabel : A3A_Text
                                {
                                    idc = A3A_IDC_ENDPOSITIONLABEL;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_position_end_label;
                                    colorBackground[] = A3A_COLOR_BACKGROUND;
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 20 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class EndPositionEditbox : A3A_Edit
                                {
                                    idc = A3A_IDC_ENDPOSITIONEDITBOX;
                                    text = "";
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    style = ST_RIGHT + ST_NO_RECT;
                                    onLoad = "_this#0 ctrlEnable false";
                                    colorDisabled[] = A3A_COLOR_TEXT;
                                    colorBackground[] = A3A_COLOR_BLACK;
                                    x = 20 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 22 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class SetEndPositionButton : A3A_Button
                                {
                                    idc = -1;
                                    text = $STR_antistasi_dialogs_main_hc_fire_mission_set;
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""setend""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 42 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 8 * GRID_W;
                                    h = 4 * GRID_H;
                                };
                            };
                        };

                        class RadiusControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = A3A_IDC_RADIUSCONTROLSGROUP;
                            x = 2 * GRID_W;
                            y = 47 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;

                            class controls
                            {
                                class RadiusLabel : A3A_Text
                                {
                                    idc = A3A_IDC_RADIUSLABEL;
                                    text = "Radius";
                                    colorBackground[] = A3A_COLOR_BACKGROUND;
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 20 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class RadiusEditbox : A3A_Edit
                                {
                                    idc = A3A_IDC_RADIUSEDITBOX;
                                    text = "";
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    style = ST_RIGHT + ST_NO_RECT;
                                    onLoad = "_this#0 ctrlEnable false";
                                    colorDisabled[] = A3A_COLOR_TEXT;
                                    colorBackground[] = A3A_COLOR_BLACK;
                                    x = 20 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 22 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class AddRadiusButton : A3A_Button
                                {
                                    idc = A3A_IDC_ADDROUNDSBUTTON;
                                    text = "+";
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""addradius""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 42 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 4 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class SubRadiusButton : A3A_Button
                                {
                                    idc = A3A_IDC_SUBROUNDSBUTTON;
                                    text = "-";
                                    onButtonClick = "[""fireMissionSelectionChanged"",[""subradius""]] call A3A_GUI_fnc_commanderTab;";
                                    x = 46 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 4 * GRID_W;
                                    h = 4 * GRID_H;
                                };
                            };
                        };

                        class TimingControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = A3A_IDC_TIMINGCONTROLSGROUP;
                            x = 2 * GRID_W;
                            y = 47 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;

                            class controls
                            {
                                class TimingLabel : A3A_Text
                                {
                                    idc = A3A_IDC_TIMINGLABEL;
                                    text = "Repeat Time";
                                    colorBackground[] = A3A_COLOR_BACKGROUND;
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 20 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class TimingEditBox : A3A_Edit
                                {
                                    idc = A3A_IDC_TIMINGEDITBOX;
                                    text = "";
                                    sizeEx = GUI_TEXT_SIZE_SMALL;
                                    style = ST_RIGHT + ST_NO_RECT;
                                    onLoad = "_this#0 ctrlEnable false";
                                    colorDisabled[] = A3A_COLOR_TEXT;
                                    colorBackground[] = A3A_COLOR_BLACK;
                                    x = 20 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 10 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class TimingEditSlider : A3A_Slider
                                {
                                    idc = A3A_IDC_TIMINGEDITSLIDER;
                                    x = 30 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 20 * GRID_W;
                                    h = 4 * GRID_H;
                                    onSliderPosChanged = "[""fireMissionSelectionChanged"",[""edittiming""]] call A3A_GUI_fnc_commanderTab;";
                                };
                            };
                        };

                        class FireButton : A3A_Button
                        {
                            idc = A3A_IDC_FIREBUTTON;
                            text = $STR_antistasi_dialogs_main_hc_fire_mission_fire_button;
                            onbuttonClick = "[""fireMissionButtonClicked""] call A3A_GUI_fnc_commanderTab; closeDialog 0;";
                            x = 17 * GRID_W;
                            y = 56 * GRID_H;
                            w = 20 * GRID_W;
                            h = 8 * GRID_H;
                        };

                    };
                };

                // Mission area view. Shares the fire mission view's rectangle and covers the HC squads button and
                // CommanderButtonsGroup: shown by the showMissionAreaView mode of fn_commanderTab, which hides those,
                // and hidden again by its update mode
                class MissionAreaControlsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_MISSIONAREACONTROLSGROUP;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 54 * GRID_W;
                    h = 68 * GRID_H;

                    class controls
                    {
                        // Label also works as a back button
                        class MissionAreaLabel : A3A_Button_Left
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_mission_area_button;
                            onButtonClick = "[""update""] call A3A_GUI_fnc_commanderTab;";
                            x = 0;
                            y = 0;
                            w = 54 * GRID_W;
                            h = 6 * GRID_H;
                        };

                        class MissionAreaBackground : A3A_Background
                        {
                            idc = -1;
                            x = 0;
                            y = 6 * GRID_H;
                            w = 54 * GRID_W;
                            h = 62 * GRID_H;
                        };

                        class MissionAreaCentreLabel : A3A_SectionLabelRight
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_mission_area_centre_label;
                            x = 2 * GRID_W;
                            y = 8 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class MissionAreaPositionLabel : A3A_Text
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_mission_area_position_label;
                            x = 2 * GRID_W;
                            y = 13 * GRID_H;
                            w = 20 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class MissionAreaPositionEditbox : A3A_Edit
                        {
                            idc = A3A_IDC_MISSIONAREAPOSEDITBOX;
                            text = "";
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            style = ST_RIGHT + ST_NO_RECT;
                            onLoad = "_this#0 ctrlEnable false";
                            colorDisabled[] = A3A_COLOR_TEXT;
                            colorBackground[] = A3A_COLOR_BLACK;
                            x = 22 * GRID_W;
                            y = 13 * GRID_H;
                            w = 30 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class MissionAreaHintText : A3A_TextMulti
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_mission_area_hint;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            x = 2 * GRID_W;
                            y = 18 * GRID_H;
                            w = 50 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class MissionAreaRadiusLabel : A3A_SectionLabelRight
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_mission_area_radius_label;
                            x = 2 * GRID_W;
                            y = 27 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class MissionAreaRadius1Button : A3A_Button
                        {
                            idc = A3A_IDC_MISSIONAREARADIUS1BUTTON;
                            text = "1 km";
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            onButtonClick = "[""missionAreaRadiusClicked"", [1000]] call A3A_GUI_fnc_commanderTab;";
                            x = 3 * GRID_W;
                            y = 32 * GRID_H;
                            w = 8 * GRID_W;
                            h = 6 * GRID_H;

                            // Radio buttons, the active one is disabled. See the fire mission type buttons
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                            colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                        };

                        class MissionAreaRadius2Button : A3A_Button
                        {
                            idc = A3A_IDC_MISSIONAREARADIUS2BUTTON;
                            text = "2 km";
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            onButtonClick = "[""missionAreaRadiusClicked"", [2000]] call A3A_GUI_fnc_commanderTab;";
                            x = 11 * GRID_W;
                            y = 32 * GRID_H;
                            w = 8 * GRID_W;
                            h = 6 * GRID_H;

                            // Radio buttons, the active one is disabled. See the fire mission type buttons
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                            colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                        };

                        class MissionAreaRadius4Button : A3A_Button
                        {
                            idc = A3A_IDC_MISSIONAREARADIUS4BUTTON;
                            text = "4 km";
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            onButtonClick = "[""missionAreaRadiusClicked"", [4000]] call A3A_GUI_fnc_commanderTab;";
                            x = 19 * GRID_W;
                            y = 32 * GRID_H;
                            w = 8 * GRID_W;
                            h = 6 * GRID_H;

                            // Radio buttons, the active one is disabled. See the fire mission type buttons
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                            colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                        };

                        class MissionAreaRadius6Button : A3A_Button
                        {
                            idc = A3A_IDC_MISSIONAREARADIUS6BUTTON;
                            text = "6 km";
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            onButtonClick = "[""missionAreaRadiusClicked"", [6000]] call A3A_GUI_fnc_commanderTab;";
                            x = 27 * GRID_W;
                            y = 32 * GRID_H;
                            w = 8 * GRID_W;
                            h = 6 * GRID_H;

                            // Radio buttons, the active one is disabled. See the fire mission type buttons
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                            colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                        };

                        class MissionAreaRadius8Button : A3A_Button
                        {
                            idc = A3A_IDC_MISSIONAREARADIUS8BUTTON;
                            text = "8 km";
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            onButtonClick = "[""missionAreaRadiusClicked"", [8000]] call A3A_GUI_fnc_commanderTab;";
                            x = 35 * GRID_W;
                            y = 32 * GRID_H;
                            w = 8 * GRID_W;
                            h = 6 * GRID_H;

                            // Radio buttons, the active one is disabled. See the fire mission type buttons
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                            colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                        };

                        class MissionAreaRadius10Button : A3A_Button
                        {
                            idc = A3A_IDC_MISSIONAREARADIUS10BUTTON;
                            text = "10 km";
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            onButtonClick = "[""missionAreaRadiusClicked"", [10000]] call A3A_GUI_fnc_commanderTab;";
                            x = 43 * GRID_W;
                            y = 32 * GRID_H;
                            w = 8 * GRID_W;
                            h = 6 * GRID_H;

                            // Radio buttons, the active one is disabled. See the fire mission type buttons
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT;
                            colorBackgroundDisabled[] = A3A_COLOR_BUTTON_ACTIVE;
                        };

                        class MissionAreaCurrentLabel : A3A_SectionLabelRight
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_main_mission_area_current_label;
                            x = 2 * GRID_W;
                            y = 40 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class MissionAreaCurrentText : A3A_Text
                        {
                            idc = A3A_IDC_MISSIONAREACURRENTTEXT;
                            text = "";
                            x = 2 * GRID_W;
                            y = 45 * GRID_H;
                            w = 50 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class MissionAreaAcceptButton : A3A_Button
                        {
                            idc = A3A_IDC_MISSIONAREAACCEPTBUTTON;
                            text = $STR_antistasi_dialogs_main_mission_area_accept;
                            onButtonClick = "[""missionAreaAcceptClicked""] call A3A_GUI_fnc_commanderTab;";
                            x = 2 * GRID_W;
                            y = 56 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class MissionAreaResetButton : A3A_Button
                        {
                            idc = A3A_IDC_MISSIONAREARESETBUTTON;
                            text = $STR_antistasi_dialogs_main_mission_area_reset;
                            tooltip = $STR_antistasi_dialogs_main_mission_area_reset_tooltip;
                            onButtonClick = "[""missionAreaResetClicked""] call A3A_GUI_fnc_commanderTab;";
                            x = 28 * GRID_W;
                            y = 56 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };
                    };
                };

                class NoRadioControlsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_NORADIOCONTROLSGROUP;
                    colorBackground[] = A3A_COLOR_BACKGROUND;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 54 * GRID_W;
                    h = 54 * GRID_H;

                    class controls
                    {
                        class NoRadioBackground : A3A_Background
                        {
                            idc = -1;
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 54 * GRID_W;
                            h = 54 * GRID_H;
                        };

                        class NoRadioIcon : A3A_Picture
                        {
                            idc = -1;
                            text = A3A_Icon_AT_Minefield;
                            colorText[] = A3A_COLOR_BUTTON_BACKGROUND_DISABLED;
                            x = 15 * GRID_W;
                            y = 15 * GRID_H;
                            w = 24 * GRID_W;
                            h = 24 * GRID_H;
                        };

                        class NoRadioText : A3A_Text
                        {
                            idc = -1;
                            style = ST_CENTER;
                            text = $STR_antistasi_dialogs_main_commander_no_radio;
                            colorText[] = A3A_COLOR_BUTTON_BACKGROUND_DISABLED;
                            sizeEx = GUI_TEXT_SIZE_LARGE;
                            x = 0 * GRID_W;
                            y = 39 * GRID_H;
                            w = 54 * GRID_W;
                            h = 6 * GRID_H;
                        };
                    };
                };

                class HCSquadsButton : A3A_Button
                {
                    idc = A3A_IDC_HCSQUADSBUTTON;
                    text = $STR_antistasi_dialogs_main_hc_squads_button;
                    onButtonClick = "[""updateMultipleGroupsView""] call A3A_GUI_fnc_commanderTab;";
                    x = 10 * GRID_W;
                    y = 8 * GRID_H;
                    w = 50 * GRID_W;
                    h = 8 * GRID_H;
                };

                // Opens the Resources subtab (ResourcesTab). Between the HC squads button (y 8 to 16) and
                // CommanderButtonsGroup (from y 24). One of the _baseButtons of fn_commanderTab, whose update mode hides
                // it for sub-commanders and disables it until the faction holds a resource site.
                class ResourcesButton : A3A_Button
                {
                    idc = A3A_IDC_RESOURCESCMDBUTTON;
                    text = $STR_antistasi_dialogs_main_resources_button;
                    tooltip = $STR_antistasi_dialogs_main_resources_tooltip;
                    onButtonClick = "[""switchTab"", [""resources""]] call A3A_GUI_fnc_mainDialog;";
                    x = 10 * GRID_W;
                    y = 17 * GRID_H;
                    w = 50 * GRID_W;
                    h = 6 * GRID_H;
                };

                // Commander actions: two columns (x = 2 and 28) of seven rows, 8 high on a 10 pitch (y = 0, 10, ..., 60).
                // Not scrollable, all rows fit (y 24 to 92 of the tab). Nothing else in the tab is shown with this group:
                // every other view hides it (the _baseButtons of fn_commanderTab). Rows, left | right:
                //   Deploy Rally Flag | Air Support        white
                //   Recruit Squad     | Garrisons          green
                //   Squad Composer    | Customize Loadouts green
                //   Garbage Clean     | Persistent Save    yellow (Clean all / Clean HQ swap in over this row)
                //   Mission Board     | Mission Area       yellow
                //   Arsenal Limits    | Sub-commanders     white
                //   Site Upgrades     | (empty)            green
                // Sub-commanders only see Recruit Squad and Squad Composer, which the commander tab update moves to row 1.
                class CommanderButtonsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_COMMANDERBUTTONSGROUP;
                    x = 8 * GRID_W;
                    y = 24 * GRID_H;
                    w = 58 * GRID_W;
                    h = 68 * GRID_H;

                    class controls
                    {
                        // Row 1 (white)

                        // Rally flag. Enabled by the commander tab update only while the commander is on foot.
                        class DeployFlagButton : A3A_CommanderShortcutButton2Lines
                        {
                            idc = A3A_IDC_DEPLOYFLAGBUTTON;
                            text = $STR_antistasi_dialogs_main_deploy_flag_button;
                            tooltip = $STR_antistasi_dialogs_main_deploy_flag_tooltip;
                            onButtonClick = "[""deployFlagButtonClicked""] call A3A_GUI_fnc_commanderTab;";
                            x = 2 * GRID_W;
                            y = 0 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class AirSupportButton : A3A_Button
                        {
                            idc = A3A_IDC_AIRSUPPORTBUTTON;
                            text = $STR_antistasi_dialogs_main_air_support_button;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            onButtonClick = "[""switchTab"", [""airsupport""]] call A3A_GUI_fnc_mainDialog;";
                            x = 28 * GRID_W;
                            y = 0 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Row 2 (green)

                        // Commander position. For sub-commanders the commander tab update moves it to row 1, left
                        class RecruitSquadButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_RECRUITSQUADCMDBUTTON;
                            text = $STR_antistasi_dialogs_main_recruit_squad_button;
                            onButtonClick = "[] spawn {closeDialog 0; sleep 0.01; createDialog ""A3A_RecruitSquadDialog""};";
                            x = 2 * GRID_W;
                            y = 10 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            color2[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_GREEN_DISABLED;
                        };

                        class AccessGarrisonsButton : A3A_Button
                        {
                            idc = A3A_IDC_ACCESSGARRISONSBUTTON;
                            text = $STR_antistasi_dialogs_main_garrisons_button;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            onButtonClick = "[""garrisonButtonClicked""] call A3A_GUI_fnc_commanderTab;";
                            x = 28 * GRID_W;
                            y = 10 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            colorText[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_GREEN_DISABLED;
                        };

                        // Row 3 (green)

                        // Squad composer for the custom squads of the Recruit Squad dialog. Commander position.
                        // For sub-commanders the commander tab update moves it to row 1, right, next to Recruit Squad
                        class SquadComposerButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_SQUADCOMPOSERBUTTON;
                            text = $STR_antistasi_dialogs_main_squad_composer_button;
                            tooltip = $STR_antistasi_dialogs_main_squad_composer_tooltip;
                            onButtonClick = "[] spawn {closeDialog 0; sleep 0.01; createDialog ""A3A_SquadComposerDialog""};";
                            x = 2 * GRID_W;
                            y = 20 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            color2[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_GREEN_DISABLED;
                        };

                        class CustomizeLoadoutsButton : A3A_CommanderShortcutButton2Lines
                        {
                            idc = A3A_IDC_CUSTOMIZELOADOUTSBUTTON;
                            text = $STR_antistasi_dialogs_main_customize_loadouts_button;
                            onButtonClick = "[] spawn {closeDialog 0; sleep 0.01; createDialog ""A3A_customLoadoutsDialog""};";
                            x = 28 * GRID_W;
                            y = 20 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            color2[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_GREEN_DISABLED;
                        };

                        // Row 4 (yellow)

                        // Garbage Clean and Persistent Save share their row with GarbageCleanControlsGroup, swapped by
                        // the showGarbageCleanOptions and update modes of fn_commanderTab
                        class GarbageCleanButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_GARBAGECLEANBUTTON;
                            text = $STR_antistasi_dialogs_main_garbage_clean_button;
                            onButtonclick = "[""showGarbageCleanOptions""] call A3A_GUI_fnc_commanderTab";
                            x = 2 * GRID_W;
                            y = 30 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            color2[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_YELLOW_DISABLED;
                        };

                        // Commander only. Shares its row with GarbageCleanControlsGroup, see GarbageCleanButton
                        class PersistentSaveButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_PERSISTENTSAVECMDBUTTON;
                            text = $STR_antistasi_dialogs_main_persistent_save_button;
                            onButtonClick = "[""persistentSaveButtonClicked""] call A3A_GUI_fnc_commanderTab;";
                            x = 28 * GRID_W;
                            y = 30 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            color2[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_YELLOW_DISABLED;
                        };

                        // Covers GarbageCleanButton and PersistentSaveButton. Hidden by fn_commanderTab update after
                        // CommanderButtonsGroup is shown, because showing the parent shows this group too
                        class GarbageCleanControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = A3A_IDC_GARBAGECLEANCONTROLSGROUP;
                            x = 2 * GRID_W;
                            y = 30 * GRID_H;
                            w = 50 * GRID_W;
                            h = 8 * GRID_H;

                            class controls
                            {
                                class GarbageCleanMapButton : A3A_CommanderShortcutButton
                                {
                                    idc = -1;
                                    text = $STR_antistasi_dialogs_main_garbage_clean_all;
                                    onButtonClick = "[""garbageCleanMapButtonClicked""] call A3A_GUI_fnc_commanderTab";
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 24 * GRID_W;
                                    h = 8 * GRID_H;
                                    color[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                                    color2[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                                    colorFocused[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                                    colorDisabled[] = A3A_COLOR_BUTTON_TEXT_YELLOW_DISABLED;
                                };

                                class GarbageCleanHQButton : A3A_CommanderShortcutButton
                                {
                                    idc = -1;
                                    text = $STR_antistasi_dialogs_main_garbage_clean_hq;
                                    onButtonClick = "[""garbageCleanHqButtonClicked""] call A3A_GUI_fnc_commanderTab";
                                    x = 26 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 24 * GRID_W;
                                    h = 8 * GRID_H;
                                    color[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                                    color2[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                                    colorFocused[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                                    colorDisabled[] = A3A_COLOR_BUTTON_TEXT_YELLOW_DISABLED;
                                };
                            };
                        };

                        // Row 5 (yellow)

                        class MissionRequestButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_MISSIONREQUESTBUTTON;
                            text = $STR_antistasi_dialogs_mission_board_button;
                            onButtonClick = "[] spawn {closeDialog 0; sleep 0.01; createDialog ""A3A_RequestMissionDialog""};";
                            x = 2 * GRID_W;
                            y = 40 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            color2[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_YELLOW_DISABLED;
                        };

                        // Mission area. Commander only, hidden for sub-commanders by the commander tab update.
                        class MissionAreaButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_MISSIONAREABUTTON;
                            text = $STR_antistasi_dialogs_main_mission_area_button;
                            tooltip = $STR_antistasi_dialogs_main_mission_area_tooltip;
                            onButtonClick = "[""showMissionAreaView""] call A3A_GUI_fnc_commanderTab;";
                            x = 28 * GRID_W;
                            y = 40 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            color2[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_YELLOW;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_YELLOW_DISABLED;
                        };

                        // Row 6 (white)

                        class ArsenalLimitsButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_ARSENALLIMITSBUTTON;
                            text = $STR_antistasi_dialogs_main_arsenal_limits_button;
                            onButtonClick = "[] spawn {closeDialog 0; sleep 0.01; createDialog ""A3A_ArsenalLimitsDialog""};";
                            x = 2 * GRID_W;
                            y = 50 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Sub-commanders. Commander only, hidden for sub-commanders by the commander tab update.
                        class SubCommandersButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_SUBCOMMANDERSBUTTON;
                            text = $STR_antistasi_dialogs_main_subcommanders_button;
                            tooltip = $STR_antistasi_dialogs_main_subcommanders_tooltip;
                            onButtonClick = "[] spawn {closeDialog 0; sleep 0.01; createDialog ""A3A_SubCommandersDialog""};";
                            x = 28 * GRID_W;
                            y = 50 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Row 7 (green)

                        // Opens the site upgrades subtab (SitesTab + SitesMap). Commander only, hidden for sub-commanders by the commander tab update.
                        class SiteUpgradesButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_SITEUPGRADESCMDBUTTON;
                            text = $STR_antistasi_dialogs_main_sites_button;
                            tooltip = $STR_antistasi_dialogs_main_sites_tooltip;
                            onButtonClick = "[""switchTab"", [""sites""]] call A3A_GUI_fnc_mainDialog;";
                            x = 2 * GRID_W;
                            y = 60 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            color2[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_GREEN_DISABLED;
                        };

                        // Opens the Factory Build subtab (FactoryBuildTab). Commander only, hidden for sub-commanders by the commander tab update.
                        class FactoryBuildButton : A3A_CommanderShortcutButton
                        {
                            idc = A3A_IDC_FACTORYBUILDCMDBUTTON;
                            text = $STR_antistasi_dialogs_main_factory_build_button;
                            tooltip = $STR_antistasi_dialogs_main_factory_build_tooltip;
                            onButtonClick = "[""switchTab"", [""factorybuild""]] call A3A_GUI_fnc_mainDialog;";
                            x = 28 * GRID_W;
                            y = 60 * GRID_H;
                            w = 24 * GRID_W;
                            h = 8 * GRID_H;
                            color[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            color2[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorFocused[] = A3A_COLOR_BUTTON_TEXT_GREEN;
                            colorDisabled[] = A3A_COLOR_BUTTON_TEXT_GREEN_DISABLED;
                        };
                    };
                };

            };
        };

        class AdminTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_ADMINTAB;
            show = false;

            class Controls
            {
                class DebugSectionLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_debug_info_label;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 46 * GRID_W;
                    h = 4 * GRID_H;
                };

                class DebugInfoText : A3A_StructuredText
                {
                    idc = A3A_IDC_DEBUGINFO;
                    colorBackground[] = A3A_COLOR_BACKGROUND;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 46 * GRID_W;
                    // 12 lines of 0.8 x MEDIUM (3.36 high) need 40.3, keep at least 41
                    h = 42 * GRID_H;
                };

                // Admin action buttons: three rows (y = 58, 70 and 82, 10 high, 2 apart) ending at 92 like the
                // right column, each with two columns (x = 8 and 32, 22 wide).
                //   Player Management  | Take Command     white
                //   Garbage Clean      | Persistent Save  yellow (Clean all / Clean HQ swap in over this row)
                //   Take Over Location | Cheat Menu       yellow
                // The admin tab update sets every label as two lines of structured text with its colour,
                // because a shortcut button neither breaks a two word label reliably nor centres it vertically
                class PlayerManagementButton : A3A_AdminShortcutButton
                {
                    idc = A3A_IDC_PLAYERMANAGEMENTBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_player_management_button;
                    onButtonClick = "[""switchTab"", [""playermanagement""]] call A3A_GUI_fnc_mainDialog;";
                    x = 8 * GRID_W;
                    y = 58 * GRID_H;
                    w = 22 * GRID_W;
                    h = 10 * GRID_H;
                };

                class TakeCommandButton : A3A_AdminShortcutButton
                {
                    idc = A3A_IDC_TAKECMD;
                    text = $STR_antistasi_dialogs_main_admin_take_command_button;
                    x = 32 * GRID_W;
                    y = 58 * GRID_H;
                    w = 22 * GRID_W;
                    h = 10 * GRID_H;
                    onMouseButtonClick = "[""takeCommand""] spawn A3A_GUI_fnc_adminTab";
                };

                // Garbage Clean and Persistent Save share their row with AdminGarbageCleanControlsGroup, swapped by
                // the showGarbageCleanOptions and update modes of fn_adminTab
                class AdminGarbageCleanButton : A3A_AdminShortcutButton
                {
                    idc = A3A_IDC_ADMINGARBAGECLEANBUTTON;
                    text = $STR_antistasi_dialogs_main_garbage_clean_button;
                    x = 8 * GRID_W;
                    y = 70 * GRID_H;
                    w = 22 * GRID_W;
                    h = 10 * GRID_H;
                    onButtonClick = "[""showGarbageCleanOptions""] call A3A_GUI_fnc_adminTab";
                };

                // Shares its row with AdminGarbageCleanControlsGroup, see AdminGarbageCleanButton
                class PersistentSaveButton : A3A_AdminShortcutButton
                {
                    idc = A3A_IDC_PERSISTENTSAVEADMIN;
                    text = $STR_antistasi_dialogs_main_persistent_save_button;
                    x = 32 * GRID_W;
                    y = 70 * GRID_H;
                    w = 22 * GRID_W;
                    h = 10 * GRID_H;
                    onButtonClick = "[""persistentSave""] spawn A3A_GUI_fnc_adminTab";
                };

                // Covers AdminGarbageCleanButton and PersistentSaveButton. Hidden by fn_adminTab update, which runs
                // after the admin tab is shown, because showing the tab shows this group too
                class AdminGarbageCleanControlsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_ADMINGARBAGECLEANCONTROLSGROUP;
                    x = 8 * GRID_W;
                    y = 70 * GRID_H;
                    w = 46 * GRID_W;
                    h = 10 * GRID_H;

                    class controls
                    {
                        class AdminGarbageCleanMapButton : A3A_AdminShortcutButton
                        {
                            idc = A3A_IDC_ADMINGARBAGECLEANMAPBUTTON;
                            text = $STR_antistasi_dialogs_main_garbage_clean_all;
                            onButtonClick = "[""garbageCleanMapButtonClicked""] call A3A_GUI_fnc_adminTab";
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 22 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class AdminGarbageCleanHQButton : A3A_AdminShortcutButton
                        {
                            idc = A3A_IDC_ADMINGARBAGECLEANHQBUTTON;
                            text = $STR_antistasi_dialogs_main_garbage_clean_hq;
                            onButtonClick = "[""garbageCleanHqButtonClicked""] call A3A_GUI_fnc_adminTab";
                            x = 24 * GRID_W;
                            y = 0 * GRID_H;
                            w = 22 * GRID_W;
                            h = 10 * GRID_H;
                        };
                    };
                };

                // Opens the Take Over subtab: pick an enemy site on the map and hand it to the rebels, emptied
                class AdminTakeOverButton : A3A_AdminShortcutButton
                {
                    idc = A3A_IDC_ADMINTAKEOVERBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_take_over_button;
                    onButtonClick = "[""switchTab"", [""admintakeover""]] call A3A_GUI_fnc_mainDialog;";
                    x = 8 * GRID_W;
                    y = 82 * GRID_H;
                    w = 22 * GRID_W;
                    h = 10 * GRID_H;
                };

                // Opens the Cheat Menu subtab: set money and HR, finish factory builds and junkyard repairs
                class AdminCheatButton : A3A_AdminShortcutButton
                {
                    idc = A3A_IDC_ADMINCHEATBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_cheat_button;
                    onButtonClick = "[""switchTab"", [""admincheat""]] call A3A_GUI_fnc_mainDialog;";
                    x = 32 * GRID_W;
                    y = 82 * GRID_H;
                    w = 22 * GRID_W;
                    h = 10 * GRID_H;
                };

                class AiSectionLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_ai_options_label;
                    x = 70 * GRID_W;
                    y = 8 * GRID_H;
                    w = 90 * GRID_W;
                    h = 4 * GRID_H;
                };

                class CivLimitLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_civ_limit_label;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 74 * GRID_W;
                    y = 16 * GRID_H;
                    w = 24 * GRID_W;
                    h = 4 * GRID_H;
                };

                class CivLimitSlider : A3A_Slider
                {
                    idc = A3A_IDC_CIVLIMITSLIDER;
                    x = 98 * GRID_W;
                    y = 16 * GRID_H;
                    w = 40 * GRID_W;
                    h = 4 * GRID_H;
                    onSliderPosChanged = "[""civLimitSliderChanged""] spawn A3A_GUI_fnc_adminTab";
                };

                class CivLimitEditBox : A3A_Edit
                {
                    idc = A3A_IDC_CIVLIMITEDITBOX;
                    style = ST_RIGHT;
                    text = "0";
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 140 * GRID_W;
                    y = 16 * GRID_H;
                    w = 12 * GRID_W;
                    h = 4 * GRID_H;
                    onChar = "[""civLimitEditBoxChanged""] spawn A3A_GUI_fnc_adminTab";
                };

                class SpawnDistanceLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_spawn_distance_label;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 74 * GRID_W;
                    y = 22 * GRID_H;
                    w = 24 * GRID_W;
                    h = 4 * GRID_H;
                };

                class SpawnDistanceSlider : A3A_Slider
                {
                    idc = A3A_IDC_SPAWNDISTANCESLIDER;
                    x = 98 * GRID_W;
                    y = 22 * GRID_H;
                    w = 40 * GRID_W;
                    h = 4 * GRID_H;
                    onSliderPosChanged = "[""spawnDistanceSliderChanged""] spawn A3A_GUI_fnc_adminTab";
                };

                class SpawnDistanceEditBox : A3A_Edit
                {
                    idc = A3A_IDC_SPAWNDISTANCEEDITBOX;
                    style = ST_RIGHT;
                    text = "0";
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 140 * GRID_W;
                    y = 22 * GRID_H;
                    w = 12 * GRID_W;
                    h = 4 * GRID_H;
                    onChar = "[""spawnDistanceEditBoxChanged""] spawn A3A_GUI_fnc_adminTab";
                };

                // class AiLimiterLabel : A3A_Text
                // {
                //     idc = -1;
                //     text = $STR_antistasi_dialogs_main_admin_ai_limiter_label;
                //     sizeEx = GUI_TEXT_SIZE_MEDIUM;
                //     x = 74 * GRID_W;
                //     y = 28 * GRID_H;
                //     w = 24 * GRID_W;
                //     h = 4 * GRID_H;
                // };

                // class AiLimiterSlider : A3A_Slider
                // {
                //     idc = A3A_IDC_AILIMITERSLIDER;
                //     x = 98 * GRID_W;
                //     y = 28 * GRID_H;
                //     w = 40 * GRID_W;
                //     h = 4 * GRID_H;
                //     onSliderPosChanged = "[""aiLimiterSliderChanged""] spawn A3A_GUI_fnc_adminTab";
                // };

                // class AiLimiterEditBox : A3A_Edit
                // {
                //     idc = A3A_IDC_AILIMITEREDITBOX;
                //     style = ST_RIGHT;
                //     text = "0";
                //     sizeEx = GUI_TEXT_SIZE_MEDIUM;
                //     x = 140 * GRID_W;
                //     y = 28 * GRID_H;
                //     w = 12 * GRID_W;
                //     h = 4 * GRID_H;
                //     onChar = "[""aiLimiterEditBoxChanged""] spawn A3A_GUI_fnc_adminTab";
                // };

                // class AiSectionWarningBackground : A3A_Background
                // {
                //     idc = -1;
                //     colorBackground[] = {0,0,0,0.6};
                //     x = 75 * GRID_W;
                //     y = 37 * GRID_H;
                //     w = 52 * GRID_W;
                //     h = 10 * GRID_H;
                // };

                // class AiSectionWarningIcon : A3A_Picture
                // {
                //     idc = -1;
                //     text = A3A_Icon_Warning;
                //     colorText[] = A3A_COLOR_ERROR;
                //     x = 76 * GRID_W;
                //     y = 38 * GRID_H;
                //     w = 8 * GRID_W;
                //     h = 8 * GRID_H;
                // };

                // class AiSectionWarning : A3A_TextMulti
                // {
                //     idc = -1;
                //     text = $STR_antistasi_dialogs_main_admin_ai_section_warning;
                //     sizeEx = GUI_TEXT_SIZE_SMALL;
                //     font = "PuristaLight";
                //     x = 85 * GRID_W;
                //     y = 37 * GRID_H;
                //     w = 42 * GRID_W;
                //     h = 10 * GRID_H;
                // };

                class CommitAiButton : A3A_Button
                {
                    idc = A3A_IDC_COMMITAIBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_ai_commit_button;
                    onButtonClick = "[""confirmAILimit""] call A3A_GUI_fnc_adminTab;"; // TODO UI-update: Placeholder
                    x = 132 * GRID_W;
                    y = 36 * GRID_H;
                    w = 20 * GRID_W;
                    h = 12 * GRID_H;

                    class TextPos
                    {
                        left = 2 * GRID_W;
                        right = 2 * GRID_W;
                        top = 1 * GRID_H;
                        bottom = 1 * GRID_W;
                    };
                };

                class TpSectionLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_label;
                    x = 70 * GRID_W;
                    y = 56 * GRID_H;
                    w = 90 * GRID_W;
                    h = 4 * GRID_H;
                };

                class TpPetrosButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_petros_button;
                    onButtonClick = "[""tpPetrosToAdmin""] call A3A_GUI_fnc_adminTab;";
                    //tooltip = $STR_antistasi_dialogs_main_fast_travel_tooltip;
                    x = 74 * GRID_W;
                    y = 64 * GRID_H;
                    w = 16 * GRID_H;
                    h = 12 * GRID_H;
                };

                class TpArsenalBoxButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_arsenal_box_button;
                    onButtonClick = "[""tpArsenalToAdmin""] call A3A_GUI_fnc_adminTab;";
                    x = 103 * GRID_W;
                    y = 64 * GRID_H;
                    w = 16 * GRID_H;
                    h = 12 * GRID_H;
                };

                class TpVehicleBoxButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_vehicle_box_button;
                    onButtonClick = "[""tpVehicleToAdmin""] call A3A_GUI_fnc_adminTab;";
                    x = 132 * GRID_W;
                    y = 64 * GRID_H;
                    w = 16 * GRID_H;
                    h = 12 * GRID_H;
                };

                class TpFlagButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_flag_button;
                    onButtonClick = "[""tpFlagToAdmin""] call A3A_GUI_fnc_adminTab;";
                    x = 74 * GRID_W;
                    y = 80 * GRID_H;
                    w = 16 * GRID_H;
                    h = 12 * GRID_H;
                };

                class TpTentButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_tent_button;
                    onButtonClick = "[""tpTentToAdmin""] call A3A_GUI_fnc_adminTab;";
                    x = 103 * GRID_W;
                    y = 80 * GRID_H;
                    w = 16 * GRID_H;
                    h = 12 * GRID_H;
                };

                class TpMapButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_map_button;
                    onButtonClick = "[""tpMapBoardToAdmin""] call A3A_GUI_fnc_adminTab;";
                    x = 132 * GRID_W;
                    y = 80 * GRID_H;
                    w = 16 * GRID_H;
                    h = 12 * GRID_H;
                };
            };
        };


        /////////////
        // SUBTABS //
        /////////////

        class FastTravelMap : A3A_MapControl
        {
            idc = A3A_IDC_FASTTRAVELMAP;
            // Shared by the Fast Travel, Air Taxi, Deliver Vehicle and admin Take Over subtabs, dispatch on the one that is shown
            // (7580 = A3A_IDC_AIRTAXITAB, 7590 = A3A_IDC_DELIVERVEHICLETAB, 7620 = A3A_IDC_ADMINTAKEOVERTAB, none shown = Fast Travel)
            onMouseButtonClick = "private _shown = [7580, 7590, 7620] findIf { ctrlShown ((ctrlParent (_this select 0)) displayCtrl _x) }; [""mapClicked"", [[_this select 2, _this select 3]]] call ([A3A_GUI_fnc_fastTravelTab, A3A_GUI_fnc_airTaxiTab, A3A_GUI_fnc_deliverVehicleTab, A3A_GUI_fnc_adminTakeOverTab] select (_shown + 1))";
            x = CENTER_X(DIALOG_W) + 48 * GRID_W;
            y = CENTER_Y(DIALOG_H) + 8 * GRID_H;
            w = 104 * GRID_W;
            h = 84 * GRID_H;

            // Hide map markers
            showMarkers = false;

            // Fade satellite texture a bit
            maxSatelliteAlpha = 0.75;
            alphaFadeStartScale = 3.0;
            alphaFadeEndScale = 3.0;

            // Set zoom levels
            scaleMin = 0.2; // 0.2 = Smallest scale showing the 100m grid
            scaleDefault = 0.325; // 0.325 = Largest scale forests still are visible
            scaleMax = 1; // 2 = Max zoom level
        };

        class FastTravelTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_FASTTRAVELTAB;
            // Width set to smaller than usual to avoid an issue where
            // pressing anything other than the map would (invisibly) cover up the
            // map control, making it unclickable
            w = 44 * GRID_W;
            show = false;

            class controls
            {

                class FastTravelLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_fast_travel;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 36 * GRID_W;
                    h = 4 * GRID_H;
                };

                class FastTravelBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 36 * GRID_W;
                    h = 68 * GRID_H;
                };

                class FastTravelSelectText : A3A_TextMulti
                {
                    idc = A3A_IDC_FASTTRAVELSELECTTEXT;
                    x = 8 * GRID_W;
                    y = 14 * GRID_H;
                    w = 36 * GRID_W;
                    h = 16 * GRID_H;
                };

                class FastTravelInfoText : A3A_StructuredText
                {
                    idc = A3A_IDC_FASTTRAVELLOCATIONGROUP;
                    x = 8 * GRID_W;
                    y = 14 * GRID_H;
                    w = 36 * GRID_W;
                    h = 60 * GRID_H;
                };

                class FastTravelCommitButton : A3A_Button
                {
                    idc = A3A_IDC_FASTTRAVELCOMMITBUTTON;
                    text = $STR_antistasi_dialogs_main_fast_travel;
                    // tooltip = $STR_antistasi_dialogs_main_fast_travel_tooltip;
                    onButtonClick = "[""commitButtonClicked""] call A3A_GUI_fnc_fastTravelTab;";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 8 * GRID_W;
                    y = 80 * GRID_H;
                    w = 36 * GRID_W;
                    h = 12 * GRID_H;
                };
            };
        };

        class AirTaxiTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_AIRTAXITAB;
            // Narrow for the same reason as FastTravelTab: it must not cover the shared map control
            w = 44 * GRID_W;
            show = false;

            class controls
            {
                class AirTaxiLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_air_taxi;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 26 * GRID_W;
                    h = 4 * GRID_H;
                };

                class AirTaxiRefreshButton : A3A_Button
                {
                    idc = A3A_IDC_AIRTAXIREFRESHBUTTON;
                    text = $STR_antistasi_dialogs_main_air_taxi_refresh_button;
                    tooltip = $STR_antistasi_dialogs_main_air_taxi_refresh_tooltip;
                    onButtonClick = "[""requestHelis""] call A3A_GUI_fnc_airTaxiTab;";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 34 * GRID_W;
                    y = 8 * GRID_H;
                    w = 10 * GRID_W;
                    h = 4 * GRID_H;
                };

                class AirTaxiBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 36 * GRID_W;
                    h = 68 * GRID_H;
                };

                class AirTaxiHeliList : A3A_Listbox
                {
                    idc = A3A_IDC_AIRTAXIHELILIST;
                    onLBSelChanged = "[""heliSelected""] call A3A_GUI_fnc_airTaxiTab;";
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 36 * GRID_W;
                    h = 24 * GRID_H;
                };

                class AirTaxiInfoText : A3A_StructuredText
                {
                    idc = A3A_IDC_AIRTAXIINFOTEXT;
                    x = 8 * GRID_W;
                    y = 37 * GRID_H;
                    w = 36 * GRID_W;
                    h = 43 * GRID_H;
                };

                class AirTaxiCommitButton : A3A_Button
                {
                    idc = A3A_IDC_AIRTAXICOMMITBUTTON;
                    text = $STR_antistasi_dialogs_main_air_taxi_request_button;
                    onButtonClick = "[""commitButtonClicked""] call A3A_GUI_fnc_airTaxiTab;";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 8 * GRID_W;
                    y = 80 * GRID_H;
                    w = 36 * GRID_W;
                    h = 12 * GRID_H;
                };
            };
        };

        class DeliverVehicleTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_DELIVERVEHICLETAB;
            // Narrow for the same reason as FastTravelTab: it must not cover the shared map control
            w = 44 * GRID_W;
            show = false;

            class controls
            {
                class DeliverVehicleLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_deliver_vehicle;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 26 * GRID_W;
                    h = 4 * GRID_H;
                };

                class DeliverVehicleRefreshButton : A3A_Button
                {
                    idc = A3A_IDC_DELIVERVEHICLEREFRESHBUTTON;
                    text = $STR_antistasi_dialogs_main_air_taxi_refresh_button;
                    tooltip = $STR_antistasi_dialogs_main_deliver_vehicle_refresh_tooltip;
                    onButtonClick = "[""requestVehicles""] call A3A_GUI_fnc_deliverVehicleTab;";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 34 * GRID_W;
                    y = 8 * GRID_H;
                    w = 10 * GRID_W;
                    h = 4 * GRID_H;
                };

                class DeliverVehicleBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 36 * GRID_W;
                    h = 68 * GRID_H;
                };

                class DeliverVehicleList : A3A_Listbox
                {
                    idc = A3A_IDC_DELIVERVEHICLELIST;
                    onLBSelChanged = "[""vehicleSelected""] call A3A_GUI_fnc_deliverVehicleTab;";
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 36 * GRID_W;
                    h = 24 * GRID_H;
                };

                class DeliverVehicleOriginLabel : A3A_InfoTextLeft
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_deliver_vehicle_origin_label;
                    x = 8 * GRID_W;
                    y = 37 * GRID_H;
                    w = 11 * GRID_W;
                    h = 4 * GRID_H;
                };

                class DeliverVehicleOriginCombo : A3A_ComboBox_Small
                {
                    idc = A3A_IDC_DELIVERVEHICLEORIGINCOMBO;
                    onLBSelChanged = "[""originSelected""] call A3A_GUI_fnc_deliverVehicleTab;";
                    x = 19 * GRID_W;
                    y = 37 * GRID_H;
                    w = 25 * GRID_W;
                    h = 4 * GRID_H;
                };

                class DeliverVehicleInfoText : A3A_StructuredText
                {
                    idc = A3A_IDC_DELIVERVEHICLEINFOTEXT;
                    x = 8 * GRID_W;
                    y = 42 * GRID_H;
                    w = 36 * GRID_W;
                    h = 38 * GRID_H;
                };

                class DeliverVehicleCommitButton : A3A_Button
                {
                    idc = A3A_IDC_DELIVERVEHICLECOMMITBUTTON;
                    text = $STR_antistasi_dialogs_main_deliver_vehicle_request_button;
                    onButtonClick = "[""commitButtonClicked""] call A3A_GUI_fnc_deliverVehicleTab;";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 8 * GRID_W;
                    y = 80 * GRID_H;
                    w = 36 * GRID_W;
                    h = 12 * GRID_H;
                };
            };
        };

        // Admin: take over a site. Same layout as FastTravelTab, on the shared FastTravelMap
        class AdminTakeOverTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_ADMINTAKEOVERTAB;
            // Narrow for the same reason as FastTravelTab: it must not cover the shared map control
            w = 44 * GRID_W;
            show = false;

            class controls
            {
                class AdminTakeOverLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_take_over_title;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 36 * GRID_W;
                    h = 4 * GRID_H;
                };

                class AdminTakeOverBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 36 * GRID_W;
                    h = 68 * GRID_H;
                };

                // Shares its place with AdminTakeOverInfoText: the update mode of fn_adminTakeOverTab shows
                // this one while no site is selected and the info text once one is
                class AdminTakeOverSelectText : A3A_TextMulti
                {
                    idc = A3A_IDC_ADMINTAKEOVERSELECTTEXT;
                    x = 8 * GRID_W;
                    y = 14 * GRID_H;
                    w = 36 * GRID_W;
                    h = 16 * GRID_H;
                };

                // Shares its place with AdminTakeOverSelectText, see there
                class AdminTakeOverInfoText : A3A_StructuredText
                {
                    idc = A3A_IDC_ADMINTAKEOVERINFOTEXT;
                    x = 8 * GRID_W;
                    y = 14 * GRID_H;
                    w = 36 * GRID_W;
                    h = 64 * GRID_H;
                };

                class AdminTakeOverCommitButton : A3A_Button
                {
                    idc = A3A_IDC_ADMINTAKEOVERCOMMITBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_take_over_commit;
                    onButtonClick = "[""commitButtonClicked""] call A3A_GUI_fnc_adminTakeOverTab;";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 8 * GRID_W;
                    y = 80 * GRID_H;
                    w = 36 * GRID_W;
                    h = 12 * GRID_H;
                };
            };
        };

        // Admin: cheat menu. Two amount rows (label, edit box, button) and two action rows (label, button),
        // nothing overlaps and nothing is hidden by script
        class AdminCheatTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_ADMINCHEATTAB;
            show = false;

            class controls
            {
                class AdminCheatLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_title;
                    x = 8 * GRID_W;
                    y = 8 * GRID_H;
                    w = 144 * GRID_W;
                    h = 4 * GRID_H;
                };

                class AdminCheatBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 144 * GRID_W;
                    h = 78 * GRID_H;
                };

                class AdminCheatMoneyLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_money_label;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 12 * GRID_W;
                    y = 17 * GRID_H;
                    w = 62 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatMoneyEdit : A3A_Edit
                {
                    idc = A3A_IDC_ADMINCHEATMONEYEDIT;
                    style = ST_RIGHT;
                    text = "0";
                    maxChars = 7;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 76 * GRID_W;
                    y = 17 * GRID_H;
                    w = 26 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatMoneyButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_money_button;
                    onButtonClick = "[""setMoney""] call A3A_GUI_fnc_adminCheatTab;";
                    x = 106 * GRID_W;
                    y = 16 * GRID_H;
                    w = 42 * GRID_W;
                    h = 8 * GRID_H;
                };

                class AdminCheatHrLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_hr_label;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 12 * GRID_W;
                    y = 29 * GRID_H;
                    w = 62 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatHrEdit : A3A_Edit
                {
                    idc = A3A_IDC_ADMINCHEATHREDIT;
                    style = ST_RIGHT;
                    text = "0";
                    maxChars = 4;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 76 * GRID_W;
                    y = 29 * GRID_H;
                    w = 26 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatHrButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_hr_button;
                    onButtonClick = "[""setHr""] call A3A_GUI_fnc_adminCheatTab;";
                    x = 106 * GRID_W;
                    y = 28 * GRID_H;
                    w = 42 * GRID_W;
                    h = 8 * GRID_H;
                };

                class AdminCheatFactoriesLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_factories_label;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 12 * GRID_W;
                    y = 41 * GRID_H;
                    w = 90 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatFactoriesButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_factories_button;
                    onButtonClick = "[""completeFactories""] call A3A_GUI_fnc_adminCheatTab;";
                    x = 106 * GRID_W;
                    y = 40 * GRID_H;
                    w = 42 * GRID_W;
                    h = 8 * GRID_H;
                };

                class AdminCheatJunkyardLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_junkyard_label;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 12 * GRID_W;
                    y = 53 * GRID_H;
                    w = 90 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatJunkyardButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_junkyard_button;
                    onButtonClick = "[""repairJunkyard""] call A3A_GUI_fnc_adminCheatTab;";
                    x = 106 * GRID_W;
                    y = 52 * GRID_H;
                    w = 42 * GRID_W;
                    h = 8 * GRID_H;
                };

                class AdminCheatFuelLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_fuel_label;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 12 * GRID_W;
                    y = 65 * GRID_H;
                    w = 62 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatFuelEdit : A3A_Edit
                {
                    idc = A3A_IDC_ADMINCHEATFUELEDIT;
                    style = ST_RIGHT;
                    text = "0";
                    maxChars = 8;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 76 * GRID_W;
                    y = 65 * GRID_H;
                    w = 26 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatFuelButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_fuel_button;
                    onButtonClick = "[""setFuel""] call A3A_GUI_fnc_adminCheatTab;";
                    x = 106 * GRID_W;
                    y = 64 * GRID_H;
                    w = 42 * GRID_W;
                    h = 8 * GRID_H;
                };

                class AdminCheatAmmoLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_ammo_label;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 12 * GRID_W;
                    y = 77 * GRID_H;
                    w = 62 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatAmmoEdit : A3A_Edit
                {
                    idc = A3A_IDC_ADMINCHEATAMMOEDIT;
                    style = ST_RIGHT;
                    text = "0";
                    maxChars = 8;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    x = 76 * GRID_W;
                    y = 77 * GRID_H;
                    w = 26 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AdminCheatAmmoButton : A3A_Button
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_cheat_ammo_button;
                    onButtonClick = "[""setAmmo""] call A3A_GUI_fnc_adminCheatTab;";
                    x = 106 * GRID_W;
                    y = 76 * GRID_H;
                    w = 42 * GRID_W;
                    h = 8 * GRID_H;
                };
            };
        };

        class ConstructTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_CONSTRUCTTAB;
            show = false;

            class controls
            {
                class ConstructControlsGroup : A3A_ControlsGroupNoHScrollbars
                {
                    idc = A3A_IDC_CONSTRUCTGROUP;
                    x = 0;
                    y = 4 * GRID_H;
                    w = PX_W(DIALOG_W);
                    h = PX_H(DIALOG_H) - 8 * GRID_H;
                };
            };
        };

        class AIManagementTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_AIMANAGEMENTTAB;
            show = false;

            class controls
            {

                class AIListLabel : A3A_SectionLabelRight
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_ai_management_ai_list_label;
                    x = 15 * GRID_W;
                    y = 14 * GRID_H;
                    w = 68 * GRID_W;
                    h = 4 * GRID_H;
                };

                class ClearAIListSelectionButton : A3A_Button
                {
                    idc = -1;
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    text = $STR_antistasi_dialogs_main_ai_management_clear_button;
                    tooltip = $STR_antistasi_dialogs_main_ai_management_clear_tooltip;
                    onButtonClick = "[""clearAIListboxSelection""] call A3A_GUI_fnc_aiManagementTab;";
                    x = 83 * GRID_W;
                    y = 14 * GRID_H;
                    w = 10 * GRID_W;
                    h = 4 * GRID_H;
                };

                class AIListBox : A3A_ListBoxMulti
                {
                    idc = A3A_IDC_AILISTBOX;
                    onLBSelChanged = "[""aiListBoxSelectionChanged""] spawn A3A_GUI_fnc_aiManagementTab";
                    x = 15 * GRID_W;
                    y = 18 * GRID_H;
                    w = 78 * GRID_W;
                    h = 68 * GRID_H;
                };

                class AIButtonsControlsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = -1;
                    x = 101 * GRID_W;
                    y = 12 * GRID_H;
                    w = 44 * GRID_W;
                    h = 88 * GRID_H;

                    class controls
                    {
                        class AiControlButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_AICONTROLBUTTON;
                            text = $STR_antistasi_dialogs_main_ai_management_temp_ai_control_button;
                            onButtonClick = "[""aiControlButtonClicked""] call A3A_GUI_fnc_aiManagementTab";
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 32 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class AiControlIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AICONTROLICON;
                            text = A3A_Icon_Remotecontrol;
                            x = 36 * GRID_W;
                            y = 1 * GRID_H;
                            w = 8 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class DismissButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_AIDISMISSBUTTON;
                            text = $STR_antistasi_dialogs_main_ai_management_dismiss_button;
                            onButtonClick = "[""dismissButtonClicked""] call A3A_GUI_fnc_aiManagementTab";
                            x = 0 * GRID_W;
                            y = 11 * GRID_H;
                            w = 32 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class DismissIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AIDISMISSICON;
                            text = A3A_Icon_Dismiss;
                            x = 36 * GRID_W;
                            y = 12 * GRID_H;
                            w = 8 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class AutoLootButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_AIAUTOLOOTBUTTON;
                            text = $STR_antistasi_dialogs_main_ai_management_auto_rearm_button;
                            onButtonClick = "[""autoLootButtonClicked""] call A3A_GUI_fnc_aiManagementTab";
                            x = 0 * GRID_W;
                            y = 22 * GRID_H;
                            w = 32 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class AutoLootIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AIAUTOLOOTICON;
                            text = A3A_Icon_Rearm;
                            x = 36 * GRID_W;
                            y = 23 * GRID_H;
                            w = 8 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Opens the vehicle service dialog for the vehicle the selected AI sit in, see "rearmVehicleButtonClicked"
                        class RearmVehicleButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_AIREARMVEHBUTTON;
                            text = $STR_antistasi_dialogs_main_ai_management_rearm_vehicle_button;
                            onButtonClick = "[""rearmVehicleButtonClicked""] call A3A_GUI_fnc_aiManagementTab";
                            x = 0 * GRID_W;
                            y = 33 * GRID_H;
                            w = 32 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class RearmVehicleIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AIREARMVEHICON;
                            text = A3A_Icon_Rearm;
                            x = 36 * GRID_W;
                            y = 34 * GRID_H;
                            w = 8 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class AutoHealButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_AIAUTOHEALBUTTON;
                            text = $STR_antistasi_dialogs_main_ai_management_auto_heal_button;
                            onButtonClick = "[""autoHealButtonClicked""] call A3A_GUI_fnc_aiManagementTab";
                            x = 0 * GRID_W;
                            y = 44 * GRID_H;
                            w = 32 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class AutoHealIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AIAUTOHEALICON;
                            text = A3A_Icon_Heal;
                            x = 36 * GRID_W;
                            y = 45 * GRID_H;
                            w = 8 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class ConvertToSquadButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_AICONVERTTOSQUADBUTTON;
                            text = $STR_antistasi_dialogs_main_convertToSquad_button;
                            onButtonClick = "[""convertSquadButtonClicked""] call A3A_GUI_fnc_aiManagementTab";
                            x = 0 * GRID_W;
                            y = 55 * GRID_H;
                            w = 32 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class ConvertToSquadIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AICONVERTTOSQUADICON;
                            text = A3A_Icon_None;
                            x = 36 * GRID_W;
                            y = 56 * GRID_H;
                            w = 8 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Scrap / retrieve: each selected AI works on the nearest free wreck, see A3A_fnc_scrapWorkAI
                        class ScrapWreckButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_AISCRAPBUTTON;
                            text = $STR_antistasi_dialogs_main_ai_management_scrap_button;
                            onButtonClick = "[""scrapWreckButtonClicked"", [""scrap""]] call A3A_GUI_fnc_aiManagementTab";
                            x = 0 * GRID_W;
                            y = 66 * GRID_H;
                            w = 32 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class ScrapWreckIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AISCRAPICON;
                            text = A3A_Icon_Repair;
                            x = 36 * GRID_W;
                            y = 67 * GRID_H;
                            w = 8 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        class RetrieveWreckButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_AIRETRIEVEBUTTON;
                            text = $STR_antistasi_dialogs_main_ai_management_retrieve_button;
                            onButtonClick = "[""scrapWreckButtonClicked"", [""retrieve""]] call A3A_GUI_fnc_aiManagementTab";
                            x = 0 * GRID_W;
                            y = 77 * GRID_H;
                            w = 32 * GRID_W;
                            h = 10 * GRID_H;
                        };

                        class RetrieveWreckIcon : A3A_Picture
                        {
                            idc = A3A_IDC_AIRETRIEVEICON;
                            text = A3A_Icon_DeliverVehicle;
                            x = 36 * GRID_W;
                            y = 78 * GRID_H;
                            w = 8 * GRID_W;
                            h = 8 * GRID_H;
                        };
                    };
                };

            };
        };

        class WarStatusTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_WARSTATUSTAB;
            show = false;

            class controls
            {
                class OccGroup : A3A_ControlsGroupNoScrollbars 
                {
                    idc = A3A_IDC_WARSTATUS_OCCGROUP;
                    x = 5 * GRID_W;
                    y = 6 * GRID_H;
                    w = 28 * GRID_W;
                    h = 94 * GRID_H;
                    class controls 
                    {
                        class OccTitle : A3A_SectionLabelCenter
                        {
                            idc = A3A_IDC_WARSTATUS_OCCTITLE;
                            text = $STR_antistasi_dialogs_main_warstatus_occupants;
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 28 * GRID_W;
                            h = 4 * GRID_H;
                        };
                        class OccFlag : A3A_Picture 
                        {
                            idc = A3A_IDC_WARSTATUS_OCCFLAG;
                            x = 0 * GRID_W;
                            y = 6 * GRID_H;
                            w = 28 * GRID_W;
                            h = 19 * GRID_H;
                        };
                        class OccDescription : A3A_StructuredText
                        {
                            idc = A3A_IDC_WARSTATUS_OCCDESCRIPTION;
                            x = -1 * GRID_W;
                            y = 28 * GRID_H;
                            w = 30 * GRID_W;
                            h = 43 * GRID_H;
                            size = GUI_TEXT_SIZE_SMALL;
                            style = ST_CENTER;
                        };
                        class OccAggro : A3A_Text
                        {
                            idc = A3A_IDC_WARSTATUS_OCCAGGRO;
                            x = 0 * GRID_W;
                            y = 72 * GRID_H;
                            w = 24 * GRID_W;
                            h = 5 * GRID_H;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                        };
                        class OccResources : A3A_Text
                        {
                            idc = A3A_IDC_WARSTATUS_OCCRESOURCES;
                            x = 0 * GRID_W;
                            y = 77 * GRID_H;
                            w = 24 * GRID_W;
                            h = 5 * GRID_H;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                        };
                        class OccKeys : A3A_Text {
                            idc = A3A_IDC_WARSTATUS_OCCKEYS;
                            x = 0 * GRID_W;
                            y = 82 * GRID_H;
                            w = 24 * GRID_W;
                            h = 5 * GRID_H;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                        };
                    };
                };

                class InvGroup : A3A_ControlsGroupNoScrollbars 
                {
                    idc = A3A_IDC_WARSTATUS_INVGROUP;
                    x = 38 * GRID_W;
                    y = 6 * GRID_H;
                    w = 28 * GRID_W;
                    h = 94 * GRID_H;
                    class controls 
                    {
                        class InvTitle : A3A_SectionLabelCenter
                        {
                            idc = A3A_IDC_WARSTATUS_INVTITLE;
                            text = $STR_antistasi_dialogs_main_warstatus_invaders;
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 28 * GRID_W;
                            h = 4 * GRID_H;
                        };
                        class InvFlag : A3A_Picture 
                        {
                            idc = A3A_IDC_WARSTATUS_INVFLAG;
                            x = 0 * GRID_W;
                            y = 6 * GRID_H;
                            w = 28 * GRID_W;
                            h = 19 * GRID_H;
                        };
                        class InvDescription : A3A_StructuredText
                        {
                            idc = A3A_IDC_WARSTATUS_INVDESCRIPTION;
                            x = -1 * GRID_W;
                            y = 28 * GRID_H;
                            w = 30 * GRID_W;
                            h = 43 * GRID_H;
                            size = GUI_TEXT_SIZE_SMALL;
                            style = ST_CENTER;
                        };
                        class InvAggro : A3A_Text
                        {
                            idc = A3A_IDC_WARSTATUS_INVAGGRO;
                            x = 0 * GRID_W;
                            y = 72 * GRID_H;
                            w = 24 * GRID_W;
                            h = 5 * GRID_H;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                        };
                        class InvResources : A3A_Text
                        {
                            idc = A3A_IDC_WARSTATUS_INVRESOURCES;
                            x = 0 * GRID_W;
                            y = 77 * GRID_H;
                            w = 24 * GRID_W;
                            h = 5 * GRID_H;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                        };
                        class InvKeys : A3A_Text {
                            idc = A3A_IDC_WARSTATUS_INVKEYS;
                            x = 0 * GRID_W;
                            y = 82 * GRID_H;
                            w = 24 * GRID_W;
                            h = 5 * GRID_H;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                        };
                    };
                };

                class RebGroup : A3A_ControlsGroupNoScrollbars 
                {
                    idc = A3A_IDC_WARSTATUS_REBGROUP;
                    x = 71 * GRID_W;
                    y = 6 * GRID_H;
                    w = 28 * GRID_W;
                    h = 94 * GRID_H;
                    class controls 
                    {
                        class RebTitle : A3A_SectionLabelCenter
                        {
                            idc = A3A_IDC_WARSTATUS_REBTITLE;
                            text = $STR_antistasi_dialogs_main_warstatus_rebels;
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 28 * GRID_W;
                            h = 4 * GRID_H;
                        };
                        class RebFlag : A3A_Picture 
                        {
                            idc = A3A_IDC_WARSTATUS_REBFLAG;
                            x = 0 * GRID_W;
                            y = 6 * GRID_H;
                            w = 28 * GRID_W;
                            h = 19 * GRID_H;
                        };
                        class RebDescription : A3A_StructuredText
                        {
                            idc = A3A_IDC_WARSTATUS_REBDESCRIPTION;
                            x = -1 * GRID_W;
                            y = 28 * GRID_H;
                            w = 30 * GRID_W;
                            h = 43 * GRID_H;
                            size = GUI_TEXT_SIZE_SMALL;
                            style = ST_CENTER;
                        };
                        class RebMoney : A3A_Text
                        {
                            idc = A3A_IDC_WARSTATUS_REBMONEY;
                            x = 0 * GRID_W;
                            y = 72 * GRID_H;
                            w = 24 * GRID_W;
                            h = 5 * GRID_H;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                        };
                        class RebHR : A3A_Text
                        {
                            idc = A3A_IDC_WARSTATUS_REBHR;
                            x = 0 * GRID_W;
                            y = 77 * GRID_H;
                            w = 24 * GRID_W;
                            h = 5 * GRID_H;
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                        };
                    };
                };

                // Campaign status section
                class CampaignStatusControlsGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = -1;
                    x = 106 * GRID_W;
                    y = 6 * GRID_H;
                    w = 54 * GRID_W;
                    h = 30 * GRID_H;

                    class controls
                    {
                        class CampaignStatusLabel : A3A_SectionLabelCenter
                        {
                            idc = -1;
                            text = $STR_antistasi_dialogs_hq_campaign_status;
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 54 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        // Controlled locations

                        class ControlledCitiesIcon : A3A_Picture
                        {
                            idc = A3A_IDC_CONTROLLEDCITIESICON;
                            text = A3A_Icon_Town;
                            tooltip = $STR_antistasi_dialogs_hq_controlled_cities;
                            x = 2 * GRID_W;
                            y = 6 * GRID_H;
                            w = 4 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledCitiesText : A3A_Text
                        {
                            idc = A3A_IDC_CONTROLLEDCITIESTEXT;
                            text = "";
                            tooltip = $STR_antistasi_dialogs_hq_controlled_cities;
                            x = 6 * GRID_W;
                            y = 6 * GRID_H;
                            w = 12 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledOutpostsIcon : A3A_Picture
                        {
                            idc = A3A_IDC_CONTROLLEDOUTPOSTSICON;
                            text = A3A_Icon_Outpost;
                            tooltip = $STR_antistasi_dialogs_hq_controlled_outposts;
                            x = 19 * GRID_W;
                            y = 6 * GRID_H;
                            w = 4 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledOutpostsText : A3A_Text
                        {
                            idc = A3A_IDC_CONTROLLEDOUTPOSTSTEXT;
                            text = "";
                            tooltip = $STR_antistasi_dialogs_hq_controlled_outposts;
                            x = 23 * GRID_W;
                            y = 6 * GRID_H;
                            w = 12 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledAirBasesIcon : A3A_Picture
                        {
                            idc = A3A_IDC_CONTROLLEDAIRBASESICON;
                            text = A3A_Icon_Airbase;
                            tooltip = $STR_antistasi_dialogs_hq_controlled_airbases;
                            x = 36 * GRID_W;
                            y = 6 * GRID_H;
                            w = 4 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledAirBasesText : A3A_Text
                        {
                            idc = A3A_IDC_CONTROLLEDAIRBASESTEXT;
                            text = "";
                            tooltip = $STR_antistasi_dialogs_hq_controlled_airbases;
                            x = 40 * GRID_W;
                            y = 6 * GRID_H;
                            w = 12 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        ////////////////////////////

                        class ControlledResourcesIcon : A3A_Picture
                        {
                            idc = A3A_IDC_CONTROLLEDRESOURCESICON;
                            text = A3A_Icon_Resource;
                            tooltip = $STR_antistasi_dialogs_hq_controlled_resources;
                            x = 2 * GRID_W;
                            y = 11 * GRID_H;
                            w = 4 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledResourcesText : A3A_Text
                        {
                            idc = A3A_IDC_CONTROLLEDRESOURCESTEXT;
                            text = "";
                            tooltip = $STR_antistasi_dialogs_hq_controlled_resources;
                            x = 6 * GRID_W;
                            y = 11 * GRID_H;
                            w = 12 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledFactoriesIcon : A3A_Picture
                        {
                            idc = A3A_IDC_CONTROLLEDFACTORIESICON;
                            text = A3A_Icon_Factory;
                            tooltip = $STR_antistasi_dialogs_hq_controlled_factories;
                            x = 19 * GRID_W;
                            y = 11 * GRID_H;
                            w = 4 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledFactoriesText : A3A_Text
                        {
                            idc = A3A_IDC_CONTROLLEDFACTORIESTEXT;
                            text = "";
                            tooltip = $STR_antistasi_dialogs_hq_controlled_factories;
                            x = 23 * GRID_W;
                            y = 11 * GRID_H;
                            w = 12 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledSeaPortsIcon : A3A_Picture
                        {
                            idc = A3A_IDC_CONTROLLEDSEAPORTSICON;
                            text = A3A_Icon_Seaport;
                            tooltip = $STR_antistasi_dialogs_hq_controlled_seaports;
                            x = 36 * GRID_W;
                            y = 11 * GRID_H;
                            w = 4 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class ControlledPortsText : A3A_Text
                        {
                            idc = A3A_IDC_CONTROLLEDSEAPORTSTEXT;
                            text = "";
                            tooltip = $STR_antistasi_dialogs_hq_controlled_seaports;
                            x = 40 * GRID_W;
                            y = 11 * GRID_H;
                            w = 12 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        // Stupid hack frame because armas normal frames gets off by 1 pixel errors
                        class PopStatusBarFrame : A3A_Background
                        {
                            idc = -1;
                            colorBackground[]= A3A_COLOR_BLACK;
                            x = 1 * GRID_W - 1 * pixelW;
                            y = 16 * GRID_H - 1 * pixelH;
                            w = 50 * GRID_W + 2 * pixelW;
                            h = 6 * GRID_H + 2 * pixelH;
                        };

                        class PopStatusBarControlsGroup : A3A_ControlsGroupNoScrollbars
                        {
                            idc = -1;
                            x = 1 * GRID_W;
                            y = 16 * GRID_H;
                            w = 50 * GRID_W;
                            h = 6 * GRID_H;

                            class controls
                            {
                                class PopStatusBarBackground : A3A_Background
                                {
                                    idc = -1;
                                    // Intentionally using hardcoded colors here since this isn't intended to be customizeable
                                    colorBackground[] = {0.3,0.3,0.3,1};
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 50 * GRID_W;
                                    h = 6 * GRID_H;
                                };

                                class PopStatusBarReb : A3A_Picture
                                {
                                    idc = A3A_IDC_POPSTATUSBARREB;
                                    text = "#(argb,1,1,1)color(0.9,0.9,0.9,1)";
                                    tooltip = $STR_antistasi_dialogs_hq_popular_support_tooltip;
                                    x = 0 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 16 * GRID_W;
                                    h = 6 * GRID_H;
                                };

                                class PopStatusBarDead : A3A_Picture
                                {
                                    idc = A3A_IDC_POPSTATUSBARDEAD;
                                    text = "#(argb,1,1,1)color(0.15,0.15,0.15,1)";
                                    tooltip = $STR_antistasi_dialogs_hq_dead_population_tooltip;
                                    x = 48 * GRID_W;
                                    y = 0 * GRID_H;
                                    w = 2 * GRID_W;
                                    h = 6 * GRID_H;
                                };

                                // Line for win condition
                                class WinLine : A3A_Text
                                {
                                    idc = -1;
                                    style = ST_MULTI + ST_TITLE_BAR + ST_HUD_BACKGROUND;
                                    text = "";
                                    colorText[] = {0,0,0,1};
                                    colorBackground[] = A3A_COLOR_TRANSPARENT;
                                    x = 25 * GRID_W;
                                    y = 0;
                                    w = 0;
                                    h = 6 * GRID_H;
                                };

                                // Line for lose condition
                                class LoseLine : A3A_Text
                                {
                                    idc = -1;
                                    style = ST_MULTI + ST_TITLE_BAR + ST_HUD_BACKGROUND;
                                    text = "";
                                    colorText[] = {0,0,0,1};
                                    colorBackground[] = A3A_COLOR_TRANSPARENT;
                                    x = 33.33333 * GRID_W;
                                    y = 0;
                                    w = 0;
                                    h = 6 * GRID_H;
                                };

                                class PopStatusRebText : A3A_Text
                                {
                                    idc = A3A_IDC_POPSTATUSREBTEXT;
                                    text = ""; // Updated from script
                                    tooltip = $STR_antistasi_dialogs_hq_popular_support_tooltip;
                                    colorShadow[] = {0,0,0,0.5};
                                    shadow = 2;
                                    x = 0 * GRID_W;
                                    y = 1 * GRID_H;
                                    w = 10 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                                class PopStatusDeadText : A3A_Text
                                {
                                    idc = A3A_IDC_POPSTATUSDEADTEXT;
                                    style = ST_RIGHT;
                                    text = ""; // Updated from script
                                    tooltip = $STR_antistasi_dialogs_hq_dead_population_tooltip;
                                    colorShadow[] = {0,0,0,0.5};
                                    shadow = 2;
                                    x = 40 * GRID_W;
                                    y = 1 * GRID_H;
                                    w = 10 * GRID_W;
                                    h = 4 * GRID_H;
                                };

                            };
                        };

                        class WarLevel : A3A_Text
                        {
                            idc = A3A_IDC_WARSTATUS_WARLEVEL;
                            x = 27 * GRID_W;
                            y = 25 * GRID_H;
                            w = 23 * GRID_W;
                            h = 4 * GRID_H;
                        };
                    };
                };
                
                class IntelGroup : A3A_ControlsGroupNoScrollbars {
                    idc = A3A_IDC_WARSTATUS_INTELGROUP;
                    x = 106 * GRID_W;
                    y = 40 * GRID_H;
                    w = 54 * GRID_W;
                    h = 60 * GRID_H;
                    class controls {
                        class IntelStreamTitle : A3A_SectionLabelCenter
                        {
                            idc = A3A_IDC_WARSTATUS_INTELTITLE;
                            text = $STR_antistasi_dialogs_main_warstatus_intelfeed;
                            x = 0 * GRID_W;
                            y = 0 * GRID_H;
                            w = 54 * GRID_W;
                            h = 4 * GRID_H;
                        };
                        class IntelList : A3A_Listbox_Small
                        {
                            idc = A3A_IDC_WARSTATUS_INTELLIST;
                            x = 4 * GRID_W;
                            y = 6 * GRID_H;
                            w = 46 * GRID_W;
                            h = 38 * GRID_H;
                            onLBSelChanged = "['intelSelected'] call A3A_GUI_fnc_warStatusTab";
                        };
                        class IntelExtraInfo : A3A_StructuredText
                        {
                            idc = A3A_IDC_WARSTATUS_INTELINFO;
                            x = 0 * GRID_W;
                            y = 45 * GRID_H;
                            w = 50 * GRID_W;
                            h = 15 * GRID_H;
                            size = GUI_TEXT_SIZE_SMALL;
                        };
                    };
                };
            };
        };

        class DonateTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_DONATETAB;
            show = false;

            class controls
            {

                class PlayerList : A3A_Listbox
                {
                    idc = A3A_IDC_DONATEPLAYERLIST;
                    x = 8 * GRID_H;
                    y = 8 * GRID_H;
                    w = 54 * GRID_W;
                    h = 84 * GRID_H;
                };

                class MoneyLabel : A3A_Text
                {
                    idc = -1;
                    style = ST_LEFT;
                    text = $STR_antistasi_dialogs_main_current_money;
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 83 * GRID_W;
                    y = 30 * GRID_H;
                    w = 30 * GRID_W;
                    h = 6 * GRID_H;
                };

                class MoneyText : A3A_Text
                {
                    idc = A3A_IDC_DONATIONMONEYTEXT;
                    style = ST_RIGHT;
                    text = "€ 0";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 113 * GRID_W;
                    y = 30 * GRID_H;
                    w = 30 * GRID_W;
                    h = 6 * GRID_H;
                };

                class DonationLabel : A3A_Text
                {
                    idc = -1;
                    style = ST_LEFT;
                    text = $STR_antistasi_dialogs_main_donate_label;
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 83 * GRID_W;
                    y = 40 * GRID_H;
                    w = 30 * GRID_W;
                    h = 6 * GRID_H;
                };

                class MoneyEditBox : A3A_Edit
                {
                    idc = A3A_IDC_MONEYEDITBOX;
                    style = ST_RIGHT;
                    text = "0";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 123 * GRID_W;
                    y = 40 * GRID_H;
                    w = 16 * GRID_W;
                    h = 6 * GRID_H;
                    onChar = "[""moneyEditBoxChanged""] spawn A3A_GUI_fnc_donateTab";
                };

                class EuroLabel : A3A_Text
                {
                    idc = -1;
                    style = ST_RIGHT;
                    text = "€";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 139 * GRID_W;
                    y = 40 * GRID_H;
                    w = 4 * GRID_W;
                    h = 6 * GRID_H;
                };

                class Sub1000Button : A3A_ShortcutButton
                {
                    idc = -1;
                    textureNoShortcut = A3A_ArrowEmpty_3L;
                    onButtonClick = "[""donationAdd"", [-1000]] spawn A3A_GUI_fnc_donateTab";
                    x = 74 * GRID_W;
                    y = 53 * GRID_H;
                    w = 6 * GRID_W;
                    h = 6 * GRID_H;

                    class ShortcutPos
                    {
                        left = 0;
                        top = 0;
                        w = 6 * GRID_W;
                        h = 6 * GRID_H;
                    };
                };

                class Sub100Button : A3A_ShortcutButton
                {
                    idc = -1;
                    textureNoShortcut = A3A_ArrowEmpty_2L;
                    onButtonClick = "[""donationAdd"", [-100]] spawn A3A_GUI_fnc_donateTab";
                    x = 81 * GRID_W;
                    y = 53 * GRID_H;
                    w = 6 * GRID_W;
                    h = 6 * GRID_H;

                    class ShortcutPos
                    {
                        left = 0;
                        top = 0;
                        w = 6 * GRID_W;
                        h = 6 * GRID_H;
                    };
                };

                class MoneySlider : A3A_Slider
                {
                    idc = A3A_IDC_MONEYSLIDER;
                    color[] = {1,1,1,1};
                    arrowEmpty = A3A_ArrowEmpty_1L;
                    arrowFull = A3A_ArrowFull_1L;
                    x = 88 * GRID_W;
                    y = 53 * GRID_H;
                    w = 50 * GRID_W;
                    h = 6 * GRID_H;
                    onSliderPosChanged = "[""moneySliderChanged""] spawn A3A_GUI_fnc_donateTab";
                };

                class Add100Button : A3A_ShortcutButton
                {
                    idc = -1;
                    textureNoShortcut = A3A_ArrowEmpty_2R;
                    onButtonClick = "[""donationAdd"", [100]] spawn A3A_GUI_fnc_donateTab";
                    x = 139 * GRID_W;
                    y = 53 * GRID_H;
                    w = 6 * GRID_W;
                    h = 6 * GRID_H;

                    class ShortcutPos
                    {
                        left = 0;
                        top = 0;
                        w = 6 * GRID_W;
                        h = 6 * GRID_H;
                    };
                };

                class Add1000Button : A3A_ShortcutButton
                {
                    idc = -1;
                    textureNoShortcut = A3A_ArrowEmpty_3R;
                    onButtonClick = "[""donationAdd"", [1000]] spawn A3A_GUI_fnc_donateTab";
                    x = 146 * GRID_W;
                    y = 53 * GRID_H;
                    w = 6 * GRID_W;
                    h = 6 * GRID_H;

                    class ShortcutPos
                    {
                        left = 0;
                        top = 0;
                        w = 6 * GRID_W;
                        h = 6 * GRID_H;
                    };
                };

                class DonatePlayerButton : A3A_Button
                {
                    idc = A3A_IDC_DONATEPLAYERBUTTON;
                    text = $STR_antistasi_dialogs_main_donate_player;
                    onButtonClick = "[""donatePlayerConfirmed""] spawn A3A_GUI_fnc_donateTab";
                    x = 74 * GRID_W;
                    y = 63 * GRID_H;
                    w = 36 * GRID_W;
                    h = 10 * GRID_H;
                };

                class DonateFactionButton : A3A_Button
                {
                    idc = A3A_IDC_DONATEFACTIONBUTTON;
                    text = $STR_antistasi_dialogs_main_donate_faction;
                    onButtonClick = "[""donateFactionConfirmed""] spawn A3A_GUI_fnc_donateTab";
                    x = 116 * GRID_W;
                    y = 63 * GRID_H;
                    w = 36 * GRID_W;
                    h = 10 * GRID_H;
                };
            };
        };

        class AirSupportTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_AIRSUPPORTTAB;
            show = false;

            class controls
            {
                class AirSupportInfoBackground : A3A_Background
                {
                    idc = -1;
                    x = 38 * GRID_W;
                    y = 8 * GRID_H;
                    w = 84 * GRID_W;
                    h = 38 * GRID_H;
                };

                class RemainingPointsLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_air_support_remaining_points;
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 40 * GRID_W;
                    y = 10 * GRID_H;
                    w = 60 * GRID_W;
                    h = 6 * GRID_H;
                };

                class RemainingPointsText : A3A_Text
                {
                    idc = A3A_IDC_AIRSUPPORTPOINTSTEXT;
                    style = ST_RIGHT;
                    text = "0";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 100 * GRID_W;
                    y = 10 * GRID_H;
                    w = 20 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AirSupportAircraftLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_air_support_aircraft_used;
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 40 * GRID_W;
                    y = 18 * GRID_H;
                    w = 40 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AirSupportAircraftText : A3A_Text
                {
                    idc = A3A_IDC_AIRSUPPORTAIRCRAFTTEXT;
                    text = "Antonov An-2";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    style = ST_RIGHT;
                    x = 80 * GRID_W;
                    y = 18 * GRID_H;
                    w = 40 * GRID_W;
                    h = 6 * GRID_H;
                };

                class AirSupportInfoText : A3A_TextMulti
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_air_support_info;
                    colorText[] = A3A_COLOR_TEXT_DARKER;
                    x = 44 * GRID_W;
                    y = 28 * GRID_H;
                    w = 72 * GRID_W;
                    h = 14 * GRID_H;
                };

                class HeBombsIcon : A3A_Picture
                {
                    idc = A3A_IDC_AIRSUPPORTHEICON;
                    text = A3A_Icon_HE_Bombs;
                    x = 24 * GRID_W;
                    y = 54 * GRID_H;
                    w = 16 * GRID_W;
                    h = 16 * GRID_H;
                };

                class HeBombsButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_AIRSUPPORTHEBUTTON;
                    text = $STR_antistasi_dialogs_main_air_support_he_bombs;
                    onButtonClick = "closeDialog 0;[""HE""] spawn A3A_fnc_NATObomb;";
                    x = 16 * GRID_W;
                    y = 74 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                class CarpetBombingIcon : A3A_Picture
                {
                    idc = A3A_IDC_AIRSUPPORTCARPETICON;
                    text = A3A_Icon_Carpet_Bombing;
                    x = 72 * GRID_W;
                    y = 54 * GRID_H;
                    w = 16 * GRID_W;
                    h = 16 * GRID_H;
                };

                class CarpetBombingButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_AIRSUPPORTCARPETBUTTON;
                    text = $STR_antistasi_dialogs_main_air_support_carpet_bombing;
                    onButtonClick = "closeDialog 0;[""CLUSTER""] spawn A3A_fnc_NATObomb;";
                    x = 64 * GRID_W;
                    y = 74 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                class NapalmBombIcon : A3A_Picture
                {
                    idc = A3A_IDC_AIRSUPPORTNAPALMICON;
                    text = A3A_Icon_Napalm_Bomb;
                    x = 120 * GRID_W;
                    y = 54 * GRID_H;
                    w = 16 * GRID_W;
                    h = 16 * GRID_H;
                };

                class NapalmBombButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_AIRSUPPORTNAPALMBUTTON;
                    text = $STR_antistasi_dialogs_main_air_support_napalm;
                    onButtonClick = "closeDialog 0;[""NAPALM""] spawn A3A_fnc_NATObomb;";
                    x = 112 * GRID_W;
                    y = 74 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };
            };
        };

        class PlayerManagementTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_PLAYERMANAGEMENTTAB;
            show = false;

            class controls
            {

                class PlayerListBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 106 * GRID_W;
                    h = 82 * GRID_H;
                };

                class NameLabel : A3A_Text
                {
                    text = $STR_antistasi_dialogs_main_admin_player_name_label;
                    x = 9 * GRID_W;
                    y = 8 * GRID_H;
                    w = 16 * GRID_W;
                    h = 4 * GRID_W;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                };

                class DistanceLabel : A3A_Text
                {
                    text = $STR_antistasi_dialogs_main_admin_player_distance_label;
                    x = 71 * GRID_W;
                    y = 8 * GRID_H;
                    w = 16 * GRID_W;
                    h = 4 * GRID_W;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                };

                class UIDLabel : A3A_Text
                {
                    text = $STR_antistasi_dialogs_main_admin_player_uid_label;
                    x = 85 * GRID_W;
                    y = 8 * GRID_H;
                    w = 16 * GRID_W;
                    h = 4 * GRID_W;
                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                };

                class PlayerList : A3A_ListNBox
                {
                    idc = A3A_IDC_ADMINPLAYERLIST;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 106 * GRID_W;
                    h = 82 * GRID_H;
                    onLBSelChanged = "[""playerLbSelectionChanged""] spawn A3A_GUI_fnc_playerManagementTab";

                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    rowHeight = 4 * GRID_H;
                    columns[] = {0,0.59,0.725};
                };

                class AddMemberButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_ADDMEMBERBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_add_member_button;
                    onButtonClick = "[""adminAddMember""] call A3A_GUI_fnc_playerManagementTab";
                    show = false;
                    x = 120 * GRID_W;
                    y = 7 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                class RemoveMemberButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_REMOVEMEMBERBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_remove_member_button;
                    onButtonClick = "[""adminRemoveMember""] call A3A_GUI_fnc_playerManagementTab";
                    show = false;
                    x = 120 * GRID_W;
                    y = 7 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                class TeleportToPlayerButton : A3A_ShortcutButton
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_to_player_button;
                    onButtonClick = "[""tpToPlayer""] call A3A_GUI_fnc_playerManagementTab"; // TODO UI-update: Replace placeholder when merging
                    x = 120 * GRID_W;
                    y = 22 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                class TeleportPlayerButton : A3A_ShortcutButton
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_tp_player_to_me_button;
                    onButtonClick = "[""tpPlayerToMe""] call A3A_GUI_fnc_playerManagementTab";
                    x = 120 * GRID_W;
                    y = 37 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                class KickPlayerButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_KICKPLAYERBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_kick_player_button;
                    x = 120 * GRID_W;
                    y = 52 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                class BanPlayerButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_BANPLAYERBUTTON;
                    text = $STR_antistasi_dialogs_main_admin_ban_player_button;
                    x = 120 * GRID_W;
                    y = 67 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                class CopyIdButton : A3A_ShortcutButton
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_admin_copy_uid_button;
                    onButtonClick = "[""adminCopyUID""] call A3A_GUI_fnc_playerManagementTab";
                    x = 120 * GRID_W;
                    y = 82 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };
            };
        };


        class TownsTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_TOWNSTAB;
            show = false;

            class controls
            {
                class TownsListBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 124 * GRID_W;
                    h = 82 * GRID_H;
                };

                // Column headers, clicking one sorts the table by that column.
                // X positions follow the column fractions of TownsList below (8 + fraction * 124), each as wide as its column without the gap before the next one.
                class NameHeader : A3A_Button
                {
                    idc = A3A_IDC_TOWNSHEADER_NAME;
                    text = $STR_antistasi_dialogs_main_towns_name_label;
                    tooltip = $STR_antistasi_dialogs_main_towns_sort_tooltip;
                    onButtonClick = "[""sortBy"", [0]] call A3A_GUI_fnc_townsTab;";
                    sizeEx = (GRID_H * 2.5);
                    x = 8 * GRID_W;
                    y = 7 * GRID_H;
                    w = 29.5 * GRID_W;
                    h = 4 * GRID_H;
                };

                class OwnerHeader : NameHeader
                {
                    idc = A3A_IDC_TOWNSHEADER_OWNER;
                    text = $STR_antistasi_dialogs_main_towns_owner_label;
                    onButtonClick = "[""sortBy"", [1]] call A3A_GUI_fnc_townsTab;";
                    x = 38.2 * GRID_W;
                    w = 21.1 * GRID_W;
                };

                class SupportHeader : NameHeader
                {
                    idc = A3A_IDC_TOWNSHEADER_SUPPORT;
                    text = $STR_antistasi_dialogs_main_towns_support_label;
                    onButtonClick = "[""sortBy"", [2]] call A3A_GUI_fnc_townsTab;";
                    x = 60 * GRID_W;
                    w = 9.9 * GRID_W;
                };

                class PopulationHeader : NameHeader
                {
                    idc = A3A_IDC_TOWNSHEADER_POPULATION;
                    text = $STR_antistasi_dialogs_main_towns_population_label;
                    onButtonClick = "[""sortBy"", [3]] call A3A_GUI_fnc_townsTab;";
                    x = 70.6 * GRID_W;
                    w = 15.1 * GRID_W;
                };

                class GarrisonHeader : NameHeader
                {
                    idc = A3A_IDC_TOWNSHEADER_GARRISON;
                    text = $STR_antistasi_dialogs_main_towns_garrison_label;
                    onButtonClick = "[""sortBy"", [4]] call A3A_GUI_fnc_townsTab;";
                    x = 86.4 * GRID_W;
                    w = 14 * GRID_W;
                };

                class UpgradesHeader : NameHeader
                {
                    idc = A3A_IDC_TOWNSHEADER_UPGRADES;
                    text = $STR_antistasi_dialogs_main_towns_upgrades_label;
                    onButtonClick = "[""sortBy"", [5]] call A3A_GUI_fnc_townsTab;";
                    x = 101.1 * GRID_W;
                    w = 15.7 * GRID_W;
                };

                class GridHeader : NameHeader
                {
                    idc = A3A_IDC_TOWNSHEADER_GRID;
                    text = $STR_antistasi_dialogs_main_towns_grid_label;
                    onButtonClick = "[""sortBy"", [6]] call A3A_GUI_fnc_townsTab;";
                    x = 117.5 * GRID_W;
                    w = 14.5 * GRID_W;
                };

                class TownsList : A3A_ListNBox
                {
                    idc = A3A_IDC_TOWNSLIST;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 124 * GRID_W;
                    h = 82 * GRID_H;
                    onLBDblClick = "[""showOnMap""] call A3A_GUI_fnc_townsTab";
                    onLBSelChanged = "[""selectionChanged""] call A3A_GUI_fnc_townsTab";

                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    rowHeight = 4 * GRID_H;
                    columns[] = {0, 0.243, 0.419, 0.505, 0.632, 0.751, 0.883}; // Name, Owner, Support, Population, Garrison, Upgrades, Grid
                };

                class ShowOnMapButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_TOWNSSHOWONMAPBUTTON;
                    text = $STR_antistasi_dialogs_main_towns_show_on_map_button;
                    onButtonClick = "[""showOnMap""] call A3A_GUI_fnc_townsTab";
                    x = 134 * GRID_W;
                    y = 86 * GRID_H;
                    w = 24 * GRID_W;
                    h = 8 * GRID_H;
                    size = GUI_TEXT_SIZE_SMALL;
                    sizeEx = GUI_TEXT_SIZE_SMALL;

                    // Label set on two lines by the towns tab update (A3A_GUI_fnc_setTwoLineLabel).
                    // top = (8 - 2 * 3.2) / 2 centres two lines of GUI_TEXT_SIZE_SMALL
                    class TextPos
                    {
                        left = 1 * GRID_W;
                        right = 1 * GRID_W;
                        top = 0.8 * GRID_H;
                        bottom = 0;
                    };
                };

                // Upgrades of the selected town, or the code legend when nothing is selected
                class UpgradesText : A3A_StructuredText
                {
                    idc = A3A_IDC_TOWNSUPGRADESTEXT;
                    text = "";
                    x = 134 * GRID_W;
                    y = 12 * GRID_H;
                    w = 24 * GRID_W;
                    h = 72 * GRID_H;
                };
            };
        };


        class GarrisonsTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_GARRISONSTAB;
            show = false;

            class controls
            {
                class GarrisonsListBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 144 * GRID_W;
                    h = 72 * GRID_H;
                };

                // Column headers, clicking one sorts the table by that column.
                // X positions follow the column fractions of GarrisonsList below (8 + fraction * 144).
                class NameHeader : A3A_Button
                {
                    idc = A3A_IDC_GARRISONSHEADER_NAME;
                    text = $STR_antistasi_dialogs_main_towns_name_label;
                    tooltip = $STR_antistasi_dialogs_main_towns_sort_tooltip;
                    onButtonClick = "[""sortBy"", [0]] call A3A_GUI_fnc_garrisonsTab;";
                    sizeEx = GUI_TEXT_SIZE_TINY;
                    x = 8 * GRID_W;
                    y = 7 * GRID_H;
                    w = 31 * GRID_W;
                    h = 4 * GRID_H;
                };

                class TypeHeader : NameHeader
                {
                    idc = A3A_IDC_GARRISONSHEADER_TYPE;
                    text = $STR_antistasi_dialogs_main_garrisons_type_label;
                    onButtonClick = "[""sortBy"", [1]] call A3A_GUI_fnc_garrisonsTab;";
                    x = 40 * GRID_W;
                    w = 18 * GRID_W;
                };

                class TroopsHeader : NameHeader
                {
                    idc = A3A_IDC_GARRISONSHEADER_TROOPS;
                    text = $STR_antistasi_dialogs_main_garrisons_troops_label;
                    onButtonClick = "[""sortBy"", [2]] call A3A_GUI_fnc_garrisonsTab;";
                    x = 59 * GRID_W;
                    w = 14 * GRID_W;
                };

                class VehiclesHeader : NameHeader
                {
                    idc = A3A_IDC_GARRISONSHEADER_VEHICLES;
                    text = $STR_antistasi_dialogs_main_garrisons_vehicles_label;
                    onButtonClick = "[""sortBy"", [3]] call A3A_GUI_fnc_garrisonsTab;";
                    x = 74 * GRID_W;
                    w = 14 * GRID_W;
                };

                class StaticsHeader : NameHeader
                {
                    idc = A3A_IDC_GARRISONSHEADER_STATICS;
                    text = $STR_antistasi_dialogs_main_garrisons_statics_label;
                    onButtonClick = "[""sortBy"", [4]] call A3A_GUI_fnc_garrisonsTab;";
                    x = 89 * GRID_W;
                    w = 14 * GRID_W;
                };

                class AmmoHeader : NameHeader
                {
                    idc = A3A_IDC_GARRISONSHEADER_AMMO;
                    text = $STR_antistasi_dialogs_main_garrisons_ammo_label;
                    tooltip = $STR_antistasi_dialogs_main_garrisons_ammo_tooltip;
                    onButtonClick = "[""sortBy"", [5]] call A3A_GUI_fnc_garrisonsTab;";
                    x = 104 * GRID_W;
                    w = 14 * GRID_W;
                };

                class StatusHeader : NameHeader
                {
                    idc = A3A_IDC_GARRISONSHEADER_STATUS;
                    text = $STR_antistasi_dialogs_main_garrisons_status_label;
                    onButtonClick = "[""sortBy"", [6]] call A3A_GUI_fnc_garrisonsTab;";
                    x = 119 * GRID_W;
                    w = 18 * GRID_W;
                };

                class GridHeader : NameHeader
                {
                    idc = A3A_IDC_GARRISONSHEADER_GRID;
                    text = $STR_antistasi_dialogs_main_towns_grid_label;
                    onButtonClick = "[""sortBy"", [7]] call A3A_GUI_fnc_garrisonsTab;";
                    x = 138 * GRID_W;
                    w = 14 * GRID_W;
                };

                class GarrisonsList : A3A_ListNBox
                {
                    idc = A3A_IDC_GARRISONSLIST;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 144 * GRID_W;
                    h = 72 * GRID_H;
                    onLBSelChanged = "[""selectionChanged""] call A3A_GUI_fnc_garrisonsTab";
                    onLBDblClick = "[""showOnMap""] call A3A_GUI_fnc_garrisonsTab";

                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    rowHeight = 4 * GRID_H;
                    columns[] = {0, 0.222, 0.354, 0.458, 0.562, 0.667, 0.771, 0.903}; // Name, Type, Troops, Vehicles, Statics, Ammo, Status, Grid
                };

                class ShowOnMapButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_GARRISONSSHOWONMAPBUTTON;
                    text = $STR_antistasi_dialogs_main_towns_show_on_map_button;
                    onButtonClick = "[""showOnMap""] call A3A_GUI_fnc_garrisonsTab";
                    x = 8 * GRID_W;
                    y = 86 * GRID_H;
                    w = 32 * GRID_W;
                    h = 8 * GRID_H;
                };

                class ManageButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_GARRISONSMANAGEBUTTON;
                    text = $STR_antistasi_dialogs_main_garrisons_manage_button;
                    tooltip = $STR_antistasi_dialogs_main_garrisons_manage_tooltip;
                    onButtonClick = "[""manage""] call A3A_GUI_fnc_garrisonsTab";
                    x = 44 * GRID_W;
                    y = 86 * GRID_H;
                    w = 32 * GRID_W;
                    h = 8 * GRID_H;
                };

                // Garrison resupply: pick a garaged ammo truck, send it to the selected site
                class ResupplyTruckCombo : A3A_ComboBox_Small
                {
                    idc = A3A_IDC_GARRISONSRESUPPLYTRUCK;
                    tooltip = $STR_antistasi_dialogs_main_garrisons_resupply_truck_tooltip;
                    onLBSelChanged = "[""selectionChanged""] call A3A_GUI_fnc_garrisonsTab";
                    x = 80 * GRID_W;
                    y = 88 * GRID_H;
                    w = 40 * GRID_W;
                    h = 4 * GRID_H;
                };

                class ResupplyButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_GARRISONSRESUPPLYBUTTON;
                    text = $STR_antistasi_dialogs_main_garrisons_resupply_button;
                    tooltip = $STR_antistasi_dialogs_main_garrisons_resupply_tooltip;
                    onButtonClick = "[""resupply""] call A3A_GUI_fnc_garrisonsTab";
                    x = 121 * GRID_W;
                    y = 86 * GRID_H;
                    w = 31 * GRID_W;
                    h = 8 * GRID_H;
                };
            };
        };


        class ChronicleTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_CHRONICLETAB;
            show = false;

            class controls
            {
                class ChronicleListBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 106 * GRID_W;
                    h = 82 * GRID_H;
                };

                // Category filters, A3A_GUI_fnc_chronicleTab draws the active one in yellow and keeps it in the player's profile
                class AllFilter : A3A_Button
                {
                    idc = A3A_IDC_CHRONICLEFILTER_ALL;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_all;
                    tooltip = $STR_antistasi_dialogs_main_chronicle_filter_tooltip;
                    onButtonClick = "[""filter"", [""all""]] call A3A_GUI_fnc_chronicleTab;";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 8 * GRID_W;
                    y = 7 * GRID_H;
                    w = 15 * GRID_W;
                    h = 4 * GRID_H;
                };

                class SitesFilter : AllFilter
                {
                    idc = A3A_IDC_CHRONICLEFILTER_SITES;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_sites;
                    onButtonClick = "[""filter"", [""sites""]] call A3A_GUI_fnc_chronicleTab;";
                    x = 24 * GRID_W;
                };

                class TownsFilter : AllFilter
                {
                    idc = A3A_IDC_CHRONICLEFILTER_TOWNS;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_towns;
                    onButtonClick = "[""filter"", [""towns""]] call A3A_GUI_fnc_chronicleTab;";
                    x = 40 * GRID_W;
                };

                class AttacksFilter : AllFilter
                {
                    idc = A3A_IDC_CHRONICLEFILTER_ATTACKS;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_attacks;
                    onButtonClick = "[""filter"", [""attacks""]] call A3A_GUI_fnc_chronicleTab;";
                    x = 56 * GRID_W;
                };

                class MissionsFilter : AllFilter
                {
                    idc = A3A_IDC_CHRONICLEFILTER_MISSIONS;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_missions;
                    onButtonClick = "[""filter"", [""missions""]] call A3A_GUI_fnc_chronicleTab;";
                    x = 72 * GRID_W;
                };

                class HQFilter : AllFilter
                {
                    idc = A3A_IDC_CHRONICLEFILTER_HQ;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_hq;
                    onButtonClick = "[""filter"", [""hq""]] call A3A_GUI_fnc_chronicleTab;";
                    x = 88 * GRID_W;
                };

                class PlayersFilter : AllFilter
                {
                    idc = A3A_IDC_CHRONICLEFILTER_PLAYERS;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_players;
                    onButtonClick = "[""filter"", [""players""]] call A3A_GUI_fnc_chronicleTab;";
                    x = 104 * GRID_W;
                };

                class ArsenalFilter : AllFilter
                {
                    idc = A3A_IDC_CHRONICLEFILTER_ARSENAL;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_arsenal;
                    onButtonClick = "[""filter"", [""arsenal""]] call A3A_GUI_fnc_chronicleTab;";
                    x = 120 * GRID_W;
                };

                class CampaignFilter : AllFilter
                {
                    idc = A3A_IDC_CHRONICLEFILTER_CAMPAIGN;
                    text = $STR_antistasi_dialogs_main_chronicle_filter_campaign;
                    onButtonClick = "[""filter"", [""campaign""]] call A3A_GUI_fnc_chronicleTab;";
                    x = 136 * GRID_W;
                };

                class ChronicleList : A3A_ListNBox
                {
                    idc = A3A_IDC_CHRONICLELIST;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 106 * GRID_W;
                    h = 82 * GRID_H;
                    onLBDblClick = "[""showOnMap""] call A3A_GUI_fnc_chronicleTab";

                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    rowHeight = 4 * GRID_H;
                    columns[] = {0, 0.22}; // Time ago, Event
                };

                class ShowOnMapButton : A3A_ShortcutButton
                {
                    idc = A3A_IDC_CHRONICLESHOWONMAPBUTTON;
                    text = $STR_antistasi_dialogs_main_chronicle_show_on_map_button;
                    onButtonClick = "[""showOnMap""] call A3A_GUI_fnc_chronicleTab";
                    x = 120 * GRID_W;
                    y = 12 * GRID_H;
                    w = 32 * GRID_W;
                    h = 12 * GRID_H;
                };

                // Paging, the list shows one page of the filtered entries, newest first
                class NewerPageButton : A3A_Button
                {
                    idc = A3A_IDC_CHRONICLENEWERPAGEBUTTON;
                    text = $STR_antistasi_dialogs_main_chronicle_newer_button;
                    onButtonClick = "[""page"", [-1]] call A3A_GUI_fnc_chronicleTab;";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 120 * GRID_W;
                    y = 27 * GRID_H;
                    w = 15 * GRID_W;
                    h = 6 * GRID_H;
                };

                class OlderPageButton : NewerPageButton
                {
                    idc = A3A_IDC_CHRONICLEOLDERPAGEBUTTON;
                    text = $STR_antistasi_dialogs_main_chronicle_older_button;
                    onButtonClick = "[""page"", [1]] call A3A_GUI_fnc_chronicleTab;";
                    x = 137 * GRID_W;
                };

                class PageLabel : A3A_Text
                {
                    idc = A3A_IDC_CHRONICLEPAGELABEL;
                    style = ST_CENTER;
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 120 * GRID_W;
                    y = 34 * GRID_H;
                    w = 32 * GRID_W;
                    h = 4 * GRID_H;
                };
            };
        };


        class PlayerStatsTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_PLAYERSTATSTAB;
            show = false;

            class controls
            {
                class FilterLabel : A3A_Text
                {
                    idc = -1;
                    text = $STR_antistasi_dialogs_main_playerstats_filter_label;
                    x = 8 * GRID_W;
                    y = 2 * GRID_H;
                    w = 12 * GRID_W;
                    h = 5 * GRID_H;
                };

                class FilterEdit : A3A_Edit
                {
                    idc = A3A_IDC_PLAYERSTATSFILTEREDIT;
                    text = "";
                    tooltip = $STR_antistasi_dialogs_main_playerstats_filter_tooltip;
                    onKeyUp = "[""render""] call A3A_GUI_fnc_playerStatsTab; false";
                    x = 20 * GRID_W;
                    y = 2 * GRID_H;
                    w = 40 * GRID_W;
                    h = 5 * GRID_H;
                };

                class RefreshButton : A3A_Button
                {
                    idc = A3A_IDC_PLAYERSTATSREFRESHBUTTON;
                    text = $STR_antistasi_dialogs_main_playerstats_refresh_button;
                    onButtonClick = "[""refresh""] call A3A_GUI_fnc_playerStatsTab;";
                    x = 129 * GRID_W;
                    y = 2 * GRID_H;
                    w = 23 * GRID_W;
                    h = 5 * GRID_H;
                };

                // Column headers, clicking one sorts the table by that column.
                // X positions follow the row layout created in fn_playerStatsTab "render" (list x + column offset).
                class NameHeader : A3A_Button
                {
                    idc = A3A_IDC_PLAYERSTATSHEADER_NAME;
                    text = $STR_antistasi_dialogs_main_towns_name_label;
                    tooltip = $STR_antistasi_dialogs_main_towns_sort_tooltip;
                    onButtonClick = "[""sortBy"", [0]] call A3A_GUI_fnc_playerStatsTab;";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 8 * GRID_W;
                    y = 9 * GRID_H;
                    w = 46 * GRID_W;
                    h = 4 * GRID_H;
                };

                class KillsHeader : NameHeader
                {
                    idc = A3A_IDC_PLAYERSTATSHEADER_KILLS;
                    text = $STR_antistasi_dialogs_main_playerstats_kills_label;
                    onButtonClick = "[""sortBy"", [1]] call A3A_GUI_fnc_playerStatsTab;";
                    x = 55 * GRID_W;
                    w = 14 * GRID_W;
                };

                class DeathsHeader : NameHeader
                {
                    idc = A3A_IDC_PLAYERSTATSHEADER_DEATHS;
                    text = $STR_antistasi_dialogs_main_playerstats_deaths_label;
                    onButtonClick = "[""sortBy"", [2]] call A3A_GUI_fnc_playerStatsTab;";
                    x = 70 * GRID_W;
                    w = 14 * GRID_W;
                };

                class KDHeader : NameHeader
                {
                    idc = A3A_IDC_PLAYERSTATSHEADER_KD;
                    text = $STR_antistasi_dialogs_main_playerstats_kd_label;
                    onButtonClick = "[""sortBy"", [3]] call A3A_GUI_fnc_playerStatsTab;";
                    x = 85 * GRID_W;
                    w = 14 * GRID_W;
                };

                class TimeHeader : NameHeader
                {
                    idc = A3A_IDC_PLAYERSTATSHEADER_TIME;
                    text = $STR_antistasi_dialogs_main_playerstats_time_online_label;
                    onButtonClick = "[""sortBy"", [4]] call A3A_GUI_fnc_playerStatsTab;";
                    x = 100 * GRID_W;
                    w = 28 * GRID_W;
                };

                class PlayerListBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 14 * GRID_H;
                    w = 144 * GRID_W;
                    h = 80 * GRID_H;
                };

                // Rows are created at runtime, one line of controls per player with a Details button, see fn_playerStatsTab "render"
                class PlayerList : A3A_ControlsGroupNoHScrollbars
                {
                    idc = A3A_IDC_PLAYERSTATSLIST;
                    x = 8 * GRID_W;
                    y = 14 * GRID_H;
                    w = 144 * GRID_W;
                    h = 80 * GRID_H;
                };

                class StatusText : A3A_Text
                {
                    idc = A3A_IDC_PLAYERSTATSSTATUSTEXT;
                    text = "";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 8 * GRID_W;
                    y = 95 * GRID_H;
                    w = 144 * GRID_W;
                    h = 4 * GRID_H;
                };
            };
        };


        class PlayerStatsDetailsTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_PLAYERSTATSDETAILSTAB;
            show = false;

            class controls
            {
                class PlayerName : A3A_Text
                {
                    idc = A3A_IDC_PLAYERDETAILS_NAME;
                    text = "";
                    sizeEx = GUI_TEXT_SIZE_LARGE;
                    x = 8 * GRID_W;
                    y = 6 * GRID_H;
                    w = 100 * GRID_W;
                    h = 6 * GRID_H;
                };

                class PlayerStatus : A3A_TextRight
                {
                    idc = A3A_IDC_PLAYERDETAILS_STATUS;
                    text = "";
                    x = 110 * GRID_W;
                    y = 7 * GRID_H;
                    w = 42 * GRID_W;
                    h = 4 * GRID_H;
                };

                class DetailsBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 144 * GRID_W;
                    h = 82 * GRID_H;
                };

                // Sections, tables and the weapon list are created at runtime by fn_playerStatsTab "detailsReceived";
                // the group scrolls vertically when they do not fit
                class DetailsScroll : A3A_ControlsGroupNoHScrollbars
                {
                    idc = A3A_IDC_PLAYERDETAILS_SCROLL;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 144 * GRID_W;
                    h = 82 * GRID_H;
                };

                class DetailsStatusText : A3A_Text
                {
                    idc = A3A_IDC_PLAYERDETAILS_STATUSTEXT;
                    text = "";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 8 * GRID_W;
                    y = 95 * GRID_H;
                    w = 144 * GRID_W;
                    h = 4 * GRID_H;
                };
            };
        };


        // Admin only: enemy faction resources, aggression and balance values from the server
        class FactionDebugTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_FACTIONDEBUGTAB;
            show = false;

            class controls
            {
                // X positions follow the column fractions of FactionDebugList below (8 + fraction * 144)
                class OccupantsHeader : A3A_Text
                {
                    idc = A3A_IDC_FACTIONDEBUGHEADER_OCC;
                    text = $STR_antistasi_dialogs_main_factiondebug_occupants;
                    x = 80 * GRID_W;
                    y = 7 * GRID_H;
                    w = 36 * GRID_W;
                    h = 4 * GRID_H;
                };

                class InvadersHeader : OccupantsHeader
                {
                    idc = A3A_IDC_FACTIONDEBUGHEADER_INV;
                    text = $STR_antistasi_dialogs_main_factiondebug_invaders;
                    x = 116 * GRID_W;
                };

                class FactionDebugListBackground : A3A_Background
                {
                    idc = -1;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 144 * GRID_W;
                    h = 78 * GRID_H;
                };

                // Rows are created by fn_factionDebugTab "render"
                class FactionDebugList : A3A_ListNBox
                {
                    idc = A3A_IDC_FACTIONDEBUGLIST;
                    x = 8 * GRID_W;
                    y = 12 * GRID_H;
                    w = 144 * GRID_W;
                    h = 78 * GRID_H;

                    sizeEx = GUI_TEXT_SIZE_MEDIUM;
                    rowHeight = 4 * GRID_H;
                    columns[] = {0, 0.5, 0.75}; // Value, Occupants, Invaders
                };

                class FactionDebugStatus : A3A_Text
                {
                    idc = A3A_IDC_FACTIONDEBUGSTATUS;
                    text = "";
                    sizeEx = GUI_TEXT_SIZE_SMALL;
                    x = 8 * GRID_W;
                    y = 91 * GRID_H;
                    w = 144 * GRID_W;
                    h = 4 * GRID_H;
                };
            };
        };


        // Site upgrades subtab of the Commander tab (Site Upgrades button, Back returns to the Commander tab):
        // upgrade levels of resources, factories and seaports (factory production is the Build subtab) and the three
        // upgrades of a town. The left panel is
        // this group, the map is SitesMap below: a map must not sit inside or under a controls group, so this group
        // stops left of it. A3A_GUI_fnc_siteUpgradesTab fills the panel, A3A_GUI_fnc_mainDialog "switchTab" shows and hides both.
        class SitesTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_SITESTAB;
            show = false;
            w = 52 * GRID_W;

            class Controls
            {
                class SiteTitle : A3A_SectionLabelRight
                {
                    idc = A3A_IDC_SITEUPGRADESTITLE;
                    text = "";
                    x = 2 * GRID_W;
                    y = 3 * GRID_H;
                    w = 48 * GRID_W;
                    h = 5 * GRID_H;
                };

                // A3A_GUI_fnc_siteUpgradesTab "update" shortens this to 61 * GRID_H while a town is selected, to make room
                // for the three town buttons
                class SiteInfo : A3A_StructuredText
                {
                    idc = A3A_IDC_SITEUPGRADESINFO;
                    text = "";
                    x = 2 * GRID_W;
                    y = 10 * GRID_H;
                    w = 48 * GRID_W;
                    h = 72 * GRID_H;
                };

                // Shares its rectangle with TownBuyButton3 on purpose. A3A_GUI_fnc_siteUpgradesTab "update" shows this one
                // for a resource, factory or seaport and with nothing selected, and the three town buttons for a town.
                class BuyButton : A3A_Button
                {
                    idc = A3A_IDC_SITEUPGRADESBUY;
                    text = "";
                    onButtonClick = "[""buyClicked""] call A3A_GUI_fnc_siteUpgradesTab";
                    x = 2 * GRID_W;
                    y = 86 * GRID_H;
                    w = 48 * GRID_W;
                    h = 8 * GRID_H;
                };

                // Town order buttons, one per upgrade of A3A_townUpgradeOrder, shown by "update" only while a town is
                // selected. Showing SitesTab shows them too, "update" runs after that and hides them again.
                class TownBuyButton1 : A3A_Button
                {
                    idc = A3A_IDC_SITEUPGRADESTOWNBUY1;
                    show = false;
                    text = "";
                    onButtonClick = "[""buyTownClicked"", [_this select 0]] call A3A_GUI_fnc_siteUpgradesTab";
                    x = 2 * GRID_W;
                    y = 73 * GRID_H;
                    w = 48 * GRID_W;
                    h = 6 * GRID_H;
                };

                class TownBuyButton2 : TownBuyButton1
                {
                    idc = A3A_IDC_SITEUPGRADESTOWNBUY2;
                    y = 80 * GRID_H;
                };

                // Shares its rectangle with BuyButton on purpose, see there: "update" swaps them
                class TownBuyButton3 : TownBuyButton1
                {
                    idc = A3A_IDC_SITEUPGRADESTOWNBUY3;
                    y = 87 * GRID_H;
                };
            };
        };

        // Site picker of the Sites tab, right of SitesTab. Top level on purpose, see A3A_MapControl.
        // Same rectangle as no other map: CommanderMap and FastTravelMap are hidden by "switchTab" with every tab,
        // and this one is shown again only together with SitesTab.
        class SitesMap : A3A_MapControl
        {
            idc = A3A_IDC_SITEUPGRADESMAP;
            show = false;
            onMouseButtonClick = "if (_this select 1 == 0) then { [""mapClicked"", [[_this select 2, _this select 3]]] call A3A_GUI_fnc_siteUpgradesTab }";
            x = DIALOG_X + 54 * GRID_W;
            y = DIALOG_Y + 2 * GRID_H;
            w = 104 * GRID_W;
            h = 96 * GRID_H;

            maxSatelliteAlpha = 0.75;
            alphaFadeStartScale = 3.0;
            alphaFadeEndScale = 3.0;
        };


        // Factory Build subtab of the Commander tab (Build button, Back steps back one view at a time).
        // Two views in the same rectangle, swapped by A3A_GUI_fnc_factoryBuildTab "showList" / "showPicker":
        // FactoryListGroup (one row per rebel factory at level 1 or more, each with its own Build button) and
        // FactoryPickerGroup (vehicle list with filters and sorting, preview and Build). A3A_GUI_fnc_mainDialog "switchTab"
        // shows this group, which shows both views, then "update" hides the one not in use.
        class FactoryBuildTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_FACTORYBUILDTAB;
            show = false;

            class Controls
            {
                // Same rectangle as FactoryPickerGroup on purpose: only one of them is shown, see the tab comment
                class FactoryListGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_FACTORYLISTGROUP;
                    x = 0;
                    y = 0;
                    w = DIALOG_W * GRID_W;
                    h = DIALOG_H * GRID_H;

                    class Controls
                    {
                        class ListTitle : A3A_SectionLabelLeft
                        {
                            text = $STR_antistasi_dialogs_main_factory_build_title;
                            x = 8 * GRID_W;
                            y = 3 * GRID_H;
                            w = 144 * GRID_W;
                            h = 5 * GRID_H;
                        };

                        class ListHelp : A3A_StructuredText
                        {
                            text = $STR_antistasi_dialogs_main_factory_build_help;
                            x = 8 * GRID_W;
                            y = 9 * GRID_H;
                            w = 144 * GRID_W;
                            h = 8 * GRID_H;
                        };

                        // Column captions over the rows fn_factoryBuildTab "showList" creates (rows group x + row offsets)
                        class NameCaption : A3A_Text_Small
                        {
                            text = $STR_antistasi_dialogs_main_factory_build_factory_label;
                            x = 9 * GRID_W;
                            y = 18 * GRID_H;
                            w = 56 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class LevelCaption : NameCaption
                        {
                            text = $STR_antistasi_dialogs_main_factory_build_level_label;
                            x = 66 * GRID_W;
                            w = 12 * GRID_W;
                        };

                        class StatusCaption : NameCaption
                        {
                            text = $STR_antistasi_dialogs_main_factory_build_status_label;
                            x = 78 * GRID_W;
                            w = 48 * GRID_W;
                        };

                        // Same rectangle as FactoryListEmpty on purpose: "showList" shows this one when at least one
                        // factory is listed, FactoryListEmpty otherwise
                        class FactoryRowsGroup : A3A_ControlsGroupNoHScrollbars
                        {
                            idc = A3A_IDC_FACTORYROWSGROUP;
                            x = 8 * GRID_W;
                            y = 23 * GRID_H;
                            w = 144 * GRID_W;
                            h = 71 * GRID_H;

                            class Controls {};
                        };

                        // Same rectangle as FactoryRowsGroup, see there
                        class FactoryListEmpty : A3A_StructuredText
                        {
                            idc = A3A_IDC_FACTORYLISTEMPTY;
                            text = "";
                            x = 8 * GRID_W;
                            y = 23 * GRID_H;
                            w = 144 * GRID_W;
                            h = 71 * GRID_H;
                        };
                    };
                };

                // Same rectangle as FactoryListGroup on purpose, see the tab comment
                class FactoryPickerGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_FACTORYPICKERGROUP;
                    x = 0;
                    y = 0;
                    w = DIALOG_W * GRID_W;
                    h = DIALOG_H * GRID_H;

                    class Controls
                    {
                        class PickerTitle : A3A_SectionLabelLeft
                        {
                            idc = A3A_IDC_FACTORYPICKERTITLE;
                            text = "";
                            x = 8 * GRID_W;
                            y = 3 * GRID_H;
                            w = 144 * GRID_W;
                            h = 5 * GRID_H;
                        };

                        // Filters: name, category, armed only. Left column x 8 to 94
                        class SearchLabel : A3A_Text
                        {
                            text = $STR_antistasi_dialogs_main_factory_build_search_label;
                            x = 8 * GRID_W;
                            y = 10 * GRID_H;
                            w = 10 * GRID_W;
                            h = 5 * GRID_H;
                        };

                        class SearchEdit : A3A_Edit
                        {
                            idc = A3A_IDC_FACTORYPICKERSEARCH;
                            text = "";
                            tooltip = $STR_antistasi_dialogs_main_factory_build_search_tooltip;
                            onKeyUp = "[""filterChanged""] call A3A_GUI_fnc_factoryBuildTab; false";
                            x = 18 * GRID_W;
                            y = 10 * GRID_H;
                            w = 30 * GRID_W;
                            h = 5 * GRID_H;
                        };

                        class CategoryCombo : A3A_ComboBox
                        {
                            idc = A3A_IDC_FACTORYPICKERCATEGORY;
                            tooltip = $STR_antistasi_dialogs_main_factory_build_category_tooltip;
                            onLBSelChanged = "[""filterChanged""] call A3A_GUI_fnc_factoryBuildTab";
                            x = 50 * GRID_W;
                            y = 10 * GRID_H;
                            w = 20 * GRID_W;
                            h = 5 * GRID_H;
                        };

                        class ArmedCheckBox : A3A_CheckBox
                        {
                            idc = A3A_IDC_FACTORYPICKERARMED;
                            tooltip = $STR_antistasi_dialogs_main_factory_build_armed_tooltip;
                            onCheckedChanged = "[""filterChanged""] call A3A_GUI_fnc_factoryBuildTab";
                            x = 72 * GRID_W;
                            y = 10 * GRID_H;
                            w = 5 * GRID_W;
                            h = 5 * GRID_H;
                        };

                        class ArmedLabel : A3A_Text
                        {
                            text = $STR_antistasi_dialogs_main_factory_build_armed_label;
                            x = 77 * GRID_W;
                            y = 10 * GRID_H;
                            w = 17 * GRID_W;
                            h = 5 * GRID_H;
                        };

                        // Column headers. Name and Value sort the list, clicking the active one flips the direction.
                        // X positions follow the columns of VehicleList (x 8 + 0, 0.58 and 0.79 of its width)
                        class NameHeader : A3A_Button
                        {
                            idc = A3A_IDC_FACTORYPICKERHEADER_NAME;
                            text = $STR_antistasi_dialogs_main_factory_build_name_label;
                            tooltip = $STR_antistasi_dialogs_main_towns_sort_tooltip;
                            onButtonClick = "[""sortBy"", [0]] call A3A_GUI_fnc_factoryBuildTab;";
                            sizeEx = GUI_TEXT_SIZE_SMALL;
                            x = 8 * GRID_W;
                            y = 16 * GRID_H;
                            w = 49 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class PriceHeader : NameHeader
                        {
                            idc = A3A_IDC_FACTORYPICKERHEADER_PRICE;
                            text = $STR_antistasi_dialogs_main_factory_build_price_label;
                            onButtonClick = "[""sortBy"", [1]] call A3A_GUI_fnc_factoryBuildTab;";
                            x = 58 * GRID_W;
                            w = 17 * GRID_W;
                        };

                        class TimeCaption : A3A_Text_Small
                        {
                            text = $STR_antistasi_dialogs_main_factory_build_time_label;
                            x = 76 * GRID_W;
                            y = 16 * GRID_H;
                            w = 18 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        class VehicleListBackground : A3A_Background
                        {
                            x = 8 * GRID_W;
                            y = 21 * GRID_H;
                            w = 86 * GRID_W;
                            h = 68 * GRID_H;
                        };

                        class VehicleList : A3A_ListNBox
                        {
                            idc = A3A_IDC_FACTORYPICKERLIST;
                            onLBSelChanged = "[""vehicleSelected""] call A3A_GUI_fnc_factoryBuildTab";
                            onLBDblClick = "[""buildClicked""] call A3A_GUI_fnc_factoryBuildTab";
                            x = 8 * GRID_W;
                            y = 21 * GRID_H;
                            w = 86 * GRID_W;
                            h = 68 * GRID_H;

                            sizeEx = GUI_TEXT_SIZE_MEDIUM;
                            rowHeight = 4 * GRID_H;
                            columns[] = {0, 0.58, 0.79}; // Name, Value, Build time
                        };

                        class CountText : A3A_Text_Small
                        {
                            idc = A3A_IDC_FACTORYPICKERCOUNT;
                            text = "";
                            x = 8 * GRID_W;
                            y = 90 * GRID_H;
                            w = 86 * GRID_W;
                            h = 4 * GRID_H;
                        };

                        // Right column x 98 to 152: preview, name, details and the Build button
                        class PreviewBackground : A3A_Background
                        {
                            x = 98 * GRID_W;
                            y = 10 * GRID_H;
                            w = 54 * GRID_W;
                            h = 30 * GRID_H;
                        };

                        class PreviewPicture : A3A_Picture
                        {
                            idc = A3A_IDC_FACTORYPICKERPREVIEW;
                            text = "";
                            x = 98 * GRID_W;
                            y = 10 * GRID_H;
                            w = 54 * GRID_W;
                            h = 30 * GRID_H;
                        };

                        class VehicleName : A3A_SectionLabelLeft
                        {
                            idc = A3A_IDC_FACTORYPICKERNAME;
                            text = "";
                            x = 98 * GRID_W;
                            y = 42 * GRID_H;
                            w = 54 * GRID_W;
                            h = 5 * GRID_H;
                        };

                        class VehicleInfo : A3A_StructuredText
                        {
                            idc = A3A_IDC_FACTORYPICKERINFO;
                            text = "";
                            x = 98 * GRID_W;
                            y = 48 * GRID_H;
                            w = 54 * GRID_W;
                            h = 36 * GRID_H;
                        };

                        class BuildButton : A3A_ShortcutButton
                        {
                            idc = A3A_IDC_FACTORYPICKERBUILD;
                            text = $STR_antistasi_dialogs_buy_site_upgrades_build;
                            onButtonClick = "[""buildClicked""] call A3A_GUI_fnc_factoryBuildTab";
                            x = 98 * GRID_W;
                            y = 86 * GRID_H;
                            w = 54 * GRID_W;
                            h = 8 * GRID_H;
                        };
                    };
                };
            };
        };

        // Resources subtab of the Commander tab (Resources button, Back returns to the Commander tab).
        // One view: A3A_GUI_fnc_resourcesTab "update" fills ResourcesRowsGroup with a row per rebel resource site and
        // ResourcesTableGroup with the output per level, after A3A_GUI_fnc_mainDialog "switchTab" has shown this group.
        class ResourcesTab : A3A_DefaultControlsGroup
        {
            idc = A3A_IDC_RESOURCESTAB;
            show = false;

            class Controls
            {
                class ResourcesTitle : A3A_SectionLabelLeft
                {
                    text = $STR_antistasi_dialogs_main_resources_title;
                    x = 8 * GRID_W;
                    y = 3 * GRID_H;
                    w = 144 * GRID_W;
                    h = 5 * GRID_H;
                };

                class ResourcesHelp : A3A_StructuredText
                {
                    text = $STR_antistasi_dialogs_main_resources_help;
                    x = 8 * GRID_W;
                    y = 9 * GRID_H;
                    w = 144 * GRID_W;
                    h = 8 * GRID_H;
                };

                // Column captions over the rows fn_resourcesTab "update" creates (rows group x + row offsets)
                class ResourcesNameCaption : A3A_Text_Small
                {
                    text = $STR_antistasi_dialogs_main_resources_site_label;
                    x = 9 * GRID_W;
                    y = 18 * GRID_H;
                    w = 44 * GRID_W;
                    h = 4 * GRID_H;
                };

                class ResourcesLevelCaption : ResourcesNameCaption
                {
                    text = $STR_antistasi_dialogs_main_factory_build_level_label;
                    x = 54 * GRID_W;
                    w = 12 * GRID_W;
                };

                class ResourcesOutputCaption : ResourcesNameCaption
                {
                    text = $STR_antistasi_dialogs_main_resources_output_label;
                    x = 66 * GRID_W;
                    w = 29 * GRID_W;
                };

                class ResourcesProduceCaption : ResourcesNameCaption
                {
                    text = $STR_antistasi_dialogs_main_resources_produce_label;
                    x = 96 * GRID_W;
                    w = 50 * GRID_W;
                };

                // Same rectangle as ResourcesEmpty on purpose: "update" shows this one when the faction holds at least
                // one resource site, ResourcesEmpty otherwise. Four rows fit, more scroll
                class ResourcesRowsGroup : A3A_ControlsGroupNoHScrollbars
                {
                    idc = A3A_IDC_RESOURCESROWSGROUP;
                    x = 8 * GRID_W;
                    y = 23 * GRID_H;
                    w = 144 * GRID_W;
                    h = 39 * GRID_H;

                    class Controls {};
                };

                // Same rectangle as ResourcesRowsGroup, see there
                class ResourcesEmpty : A3A_StructuredText
                {
                    idc = A3A_IDC_RESOURCESEMPTY;
                    text = "";
                    x = 8 * GRID_W;
                    y = 23 * GRID_H;
                    w = 144 * GRID_W;
                    h = 39 * GRID_H;
                };

                // What all listed sites make in one income tick, written by "update"
                class ResourcesTotals : A3A_StructuredText
                {
                    idc = A3A_IDC_RESOURCESTOTALS;
                    text = "";
                    colorBackground[] = A3A_COLOR_BACKGROUND;
                    x = 8 * GRID_W;
                    y = 64 * GRID_H;
                    w = 144 * GRID_W;
                    h = 5 * GRID_H;
                };

                class ResourcesTableLabel : A3A_SectionLabelLeft
                {
                    text = $STR_antistasi_dialogs_main_resources_table_title;
                    x = 8 * GRID_W;
                    y = 71 * GRID_H;
                    w = 144 * GRID_W;
                    h = 4 * GRID_H;
                };

                class ResourcesTableBackground : A3A_Background
                {
                    x = 8 * GRID_W;
                    y = 76 * GRID_H;
                    w = 144 * GRID_W;
                    h = 14 * GRID_H;
                };

                // Output per level: "update" creates four lines of cells (level, cash, fuel, munitions), 3.4 apart
                class ResourcesTableGroup : A3A_ControlsGroupNoScrollbars
                {
                    idc = A3A_IDC_RESOURCESTABLEGROUP;
                    x = 8 * GRID_W;
                    y = 76 * GRID_H;
                    w = 144 * GRID_W;
                    h = 14 * GRID_H;

                    class Controls {};
                };
            };
        };

        // Close and Back buttons
        class BackButton : A3A_BackButton
        {
            idc = A3A_IDC_MAINDIALOGBACKBUTTON;
            x = DIALOG_X + DIALOG_W * GRID_W - 12 * GRID_W;
            y = DIALOG_Y - 10 * GRID_H;
        };

        class CloseButton : A3A_CloseButton
        {
            idc = -1;
            x = DIALOG_X + DIALOG_W * GRID_W - 5 * GRID_W;
            y = DIALOG_Y - 10 * GRID_H;
        };
    };
};


class A3A_AdminCopyUID
{
    idd = A3A_IDD_ADMINCOPY;
    onLoad = "['onLoad'] spawn A3A_GUI_fnc_adminCopyUIDDialog";

    class Controls
    {
        class Titlebar : A3A_TitlebarText
        {
            idc = -1;
            text = $STR_antistasi_admincopyid_title;
            colorBackground[] = A3A_COLOR_TITLEBAR_BACKGROUND;
            x = CENTER_X(48);
            y = CENTER_Y(31) - 5 * GRID_H;
            w = 48 * GRID_W;
            h = 5 * GRID_H;
        };
        class Background : A3A_Background
        {
            idc = -1;
            x = CENTER_X(48);
            y = CENTER_Y(31);
            w = 48 * GRID_W;
            h = 31 * GRID_H;
        };
        class TransferInfoText : A3A_StructuredText
        {
            text = $STR_antistasi_admincopyid_main;
            idc = A3A_IDC_ADMINCOPY_INFO;
            x = CENTER_X(48) + 2 * GRID_W;
            y = CENTER_Y(31) + 2 * GRID_H;
            w = 44 * GRID_W;
            h = 14 * GRID_H;
        };
        class UIDBox : A3A_Edit
        {
            text = "";
            idc = A3A_IDC_ADMINCOPY_UIDTEXT;
            x = CENTER_X(48) + 2 * GRID_W;
            y = CENTER_Y(31) + 16 * GRID_H;
            w = 44 * GRID_W;
            h = 6 * GRID_H;
            canModify = 0;
        };
        class CancelButton : A3A_Button
        {
            idc = A3A_IDC_ADMINCOPY_CANCEL;
            text = $STR_antistasi_dialogs_setup_confirm_cancel;
            onButtonClick = "closeDialog 0";
            x = CENTER_X(48) + 2 * GRID_W;
            y = CENTER_Y(31) + 24 * GRID_H;
            w = 18 * GRID_W;
            h = 5 * GRID_H;
        };
    };
};

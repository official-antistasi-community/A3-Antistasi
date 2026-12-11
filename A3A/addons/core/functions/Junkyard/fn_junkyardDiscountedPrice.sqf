/*
Maintainer: Shoter
    What a junkyard wreck or a repaired vehicle costs right now: the listed price with the Workshop discount off.
    Every rebel-held, working factory of level 3 or more takes A3A_siteUpgradeWorkshopDiscount off, up to
    A3A_siteUpgradeVehicleDiscountCap together. The listed prices in A3A_junkyardStock and A3A_junkyardRepairs
    stay undiscounted, so the discount follows the factories held at the moment of the purchase.
    Scrap pay is not affected, it uses A3A_fnc_junkyardPrice.

Arguments:
    <SCALAR> Listed price in €

Return Value:
    <ARRAY> [<SCALAR> price to pay in €, <SCALAR> discount 0 to 1]

Scope: Any (site levels and the discount numbers are broadcast)
Environment: Any
Public: Yes
Dependencies: A3A_fnc_siteLevel, A3A_siteUpgradeWorkshopDiscount, A3A_siteUpgradeVehicleDiscountCap

Example:
    ([_listedPrice] call A3A_fnc_junkyardDiscountedPrice) params ["_cost", "_discount"];
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params [["_price", 0, [0]]];

if (isNil "A3A_siteLevels" or {isNil "A3A_siteUpgradeWorkshopDiscount"}) exitWith { [_price, 0] };
private _workshops = { [_x] call A3A_fnc_siteLevel >= 3 } count factories;
private _discount = (A3A_siteUpgradeWorkshopDiscount * _workshops) min A3A_siteUpgradeVehicleDiscountCap;
if (_discount <= 0) exitWith { [_price, 0] };

// Rounded in the brackets of the listed prices, to the nearest step so float noise cannot add one, never above the listed price
private _cost = _price * (1 - _discount);
_cost = call {
    if (_cost > 2000) exitWith { round (_cost / 100) * 100 };
    if (_cost > 200) exitWith { round (_cost / 10) * 10 };
    round _cost;
};
[_cost min _price, _discount];

/*
Maintainer: Shoter
    Junkyard price of a wrecked vehicle. Tier table by faction category, with a fallback by vehicle kind
    for classes that belong to no faction in the conflict. Armament and armor raise the price: the strongest weapon
    sets a multiplier by weapon tier (see A3A_fnc_getVehicleWeaponTiers) with a little extra per additional weapon,
    and the config armor value adds a capped premium. The result is then compressed at the top end: 300 € stays
    300 €, 200000 € becomes a third of that, smoothly in between. Adds a small random jitter and rounds.
    Tune the numbers in this file only. Civilian tiers are priced at 3x and everything else at 2x of the original table.
    The tier table and the fallback hold prices before the compression.

Arguments:
    <STRING> Vehicle class name

Return Value:
    <SCALAR> Price in €, 0 if the class does not exist

Scope: Anywhere (faction hashmaps and civilian lists are broadcast)
Environment: Any
Public: Yes
Dependencies: A3A_fnc_getVehicleWeaponTiers

Example:
    ["O_MBT_02_cannon_F"] call A3A_fnc_junkyardPrice;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

#define OccAndInv(VAR) (FactionGetOrDefault(occ, VAR, []) + FactionGetOrDefault(inv, VAR, []))
#define Reb(VAR) FactionGetOrDefault(reb, VAR, [])

params [["_class", "", [""]]];
private _cfg = configFile >> "CfgVehicles" >> _class;
if !(isClass _cfg) exitWith { 0 };

// Armament: multiplier by tier of the strongest weapon (1 = machine guns, 2 = autocannons and rockets, 3 = missiles and tank guns),
// plus an extra per additional weapon, capped
private _weaponTierMultipliers = [1.25, 1.5, 2];
private _extraPerWeapon = 0.125;
private _extraPerWeaponMax = 0.5;

// Armor: 1 + armor / divisor, capped. Cars sit around 50, MRAPs 200, APCs 400 and tanks 1000, giving about 1.1x, 1.4x, 1.8x and 3x.
private _armorDivisor = 500;
private _armorMultiplierMax = 3;

// [classes, base price]. First match wins, so civilian tiers come first.
private _tiers = [
    [Reb("vehiclesCivCar") + arrayCivVeh, 300],
    [Reb("vehiclesCivBoat") + civBoats, 450],
    [Reb("vehiclesCivTruck") + Reb("vehiclesCivSupply"), 600],
    [Reb("vehiclesCivHeli"), 10500],
    [Reb("vehiclesCivPlane"), 15000],

    [Reb("vehiclesBasic"), 400],
    [Reb("vehiclesLightUnarmed"), 800],
    [Reb("vehiclesTruck"), 1200],
    [Reb("vehiclesBoat"), 1600],
    [Reb("vehiclesMedical"), 3000],
    [Reb("vehiclesLightArmed") + Reb("vehiclesAT"), 5000],
    [Reb("vehiclesAA"), 6000],
    [Reb("vehiclesPlane"), 10000],

    [OccAndInv("vehiclesPolice") + OccAndInv("vehiclesMilitiaCars") + OccAndInv("vehiclesBasic"), 600],
    [OccAndInv("vehiclesLightUnarmed"), 800],
    [OccAndInv("vehiclesMilitiaTrucks"), 1000],
    [OccAndInv("vehiclesTrucks"), 1200],
    [OccAndInv("vehiclesCargoTrucks") + OccAndInv("vehiclesTransportBoats"), 1600],
    [OccAndInv("vehiclesAmmoTrucks") + OccAndInv("vehiclesRepairTrucks") + OccAndInv("vehiclesFuelTrucks") + OccAndInv("vehiclesMedical"), 3000],
    [OccAndInv("vehiclesMilitiaLightArmed"), 4000],
    [OccAndInv("vehiclesLightArmed"), 5000],
    [OccAndInv("vehiclesGunBoats"), 6000],

    // Military ground vehicles, before the armament and armor multipliers and the top end compression
    [OccAndInv("vehiclesLightAPCs"), 5000],
    [OccAndInv("vehiclesAPCs") + OccAndInv("vehiclesAmphibious") + OccAndInv("vehiclesRadar"), 8000],
    [OccAndInv("vehiclesIFVs"), 11000],
    [OccAndInv("vehiclesLightTanks"), 12000],
    [OccAndInv("vehiclesAA"), 14000],
    [OccAndInv("vehiclesSAM"), 17000],
    [OccAndInv("vehiclesTanks") + OccAndInv("vehiclesArtillery"), 24000],
    [OccAndInv("vehiclesHeavyTanks"), 34000],

    // Air
    [OccAndInv("vehiclesHelisLight"), 16000],
    [OccAndInv("vehiclesHelisTransport"), 30000],
    [OccAndInv("vehiclesAirPatrol"), 40000],
    [OccAndInv("vehiclesHelisLightAttack"), 50000],
    [OccAndInv("vehiclesPlanesTransport"), 60000],
    [OccAndInv("vehiclesHelisAttack"), 110000],
    [OccAndInv("vehiclesPlanesCAS"), 160000],
    [OccAndInv("vehiclesPlanesAA"), 200000]
];

private _base = -1;
{
    if (_class in (_x#0)) exitWith { _base = _x#1 };
} forEach _tiers;

private _weaponTiers = [_class] call A3A_fnc_getVehicleWeaponTiers;

// Fallback for vehicles outside the conflict factions (junkyard wildcard): by kind and armament
if (_base == -1) then {
    private _armed = _weaponTiers isNotEqualTo [];
    _base = call {
        if (getNumber (_cfg >> "isUav") > 0) exitWith { 10000 };
        if (_class isKindOf "Tank") exitWith { 24000 };
        if (_class isKindOf "Wheeled_APC_F" or _class isKindOf "Tracked_APC") exitWith { 9000 };
        if (_class isKindOf "Helicopter") exitWith { [20000, 80000] select _armed };
        if (_class isKindOf "Plane") exitWith { [60000, 160000] select _armed };
        if (_class isKindOf "Ship") exitWith { [1600, 6000] select _armed };
        if (_class isKindOf "Car") exitWith { [1000, 5000] select _armed };
        2000;
    };
};

// Armament multiplier: strongest weapon's tier, plus a little per additional weapon
if (_weaponTiers isNotEqualTo []) then {
    private _multiplier = _weaponTierMultipliers # ((_weaponTiers # 0) - 1);
    _multiplier = _multiplier + ((_extraPerWeapon * (count _weaponTiers - 1)) min _extraPerWeaponMax);
    _base = _base * _multiplier;
};

// Armor premium
_base = _base * ((1 + (getNumber (_cfg >> "armor") / _armorDivisor)) min _armorMultiplierMax);

// Top end compression: prices above the floor are pulled down on a log scale, so a civilian car keeps its price
// and the 200000 € reference (a jet before multipliers) costs a third. A3A_fnc_junkyardComplexity uses the same
// floor and the compressed reference, keep the three numbers in step.
private _compressFloor = 300;
private _compressReference = 200000;
private _compressDivisor = 3;
if (_base > _compressFloor) then {
    private _exponent = 1 - (log _compressDivisor) / (log (_compressReference / _compressFloor));
    _base = _compressFloor * ((_base / _compressFloor) ^ _exponent);
};

// Jitter and rounding, same brackets as the gun shop
private _price = _base * (0.85 + random 0.3);
_price = call {
    if (_price > 2000) exitWith { ceil (_price / 100) * 100 };
    if (_price > 200) exitWith { ceil (_price / 10) * 10 };
    ceil _price;
};
_price max 50;

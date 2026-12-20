/*  Clear & fill crate or vehicle object with specified items
    Sets max load so that it fits everything without overload

Scope: Server or HC
Environment: Spawned

Arguments:
    <OBJECT> Vehicle or crate
    <ARRAY> Contains [classname, amount] pairs
    <BOOLEAN> Flag for randomly reducing the amount of items as a penalty
*/

params ["_vehicle", "_items", "_penalty"];
_vehicle setVariable ["A3A_cargoLoaded", false, true];

clearMagazineCargoGlobal _vehicle;
clearWeaponCargoGlobal _vehicle;
clearItemCargoGlobal _vehicle;
clearBackpackCargoGlobal _vehicle;

{
    _x params ["_key", "_amount"];
    
    if (_penalty) then {
        private _reducePercentage = random 0.8;
        _amount = ceil(_amount * (1 - _reducePercentage));
    };

    _vehicle addItemCargoGlobal [_key, _amount];

    sleep 0.01;    // sleep here in case someone buys 1000 of something
} forEach _items;

if (load _vehicle > 1) then {
    private _reqMaxLoad = load _vehicle * maxLoad _vehicle;
    [_vehicle, _reqMaxLoad] remoteExec ["setMaxLoad", 2];
};

_vehicle setVariable ["A3A_cargoLoaded", true, true];

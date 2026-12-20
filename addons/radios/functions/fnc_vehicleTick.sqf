#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
private _remove = [];
{
    if (parseNumber _x < 6000000) then {
    _y params ["_vehicle","_class"];
    if (isNull _vehicle || {!alive _vehicle}) then {
        FIELDLINK_EXTENSION callExtension format ["revoke %1",_x];
        _remove pushBack _x;
    } else {
        private _s = FIELDLINK_VAR(radios,states) getOrDefault [_class,[_class] call FIELDLINK_FUNC(radios,defaults)];
        _s params ["_p","_a","_lp","_cp","_la","_ca","_v","_ep","_ea","_speaker"];
        private _pos = (getPosASL _vehicle) vectorAdd [0,0,1];
        FIELDLINK_EXTENSION callExtension format ["vehicle_radio %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 1 %12 %13",_x,netId _vehicle,_pos select 0,_pos select 1,_pos select 2,parseNumber (_speaker && {!([_vehicle] call FIELDLINK_FUNC(main,empDisabled))}),_p,[-1,parseNumber _cp] select _lp,_a,[-1,parseNumber _ca] select _la,_v/10,FIELDLINK_LR_RANGE * FIELDLINK_VAR(radios,vehicleRangeCoefficient),FIELDLINK_LR_MAX_CHANNEL];
    };
};
} forEach FIELDLINK_VAR(radios,vehicleReceivers);
{FIELDLINK_VAR(radios,vehicleReceivers) deleteAt _x;} forEach _remove;

#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit"];
private _station = [_unit] call FIELDLINK_FUNC(radios,vehicleStation);
if (_station isEqualTo [] || {!isClass (configFile >> "CfgWeapons" >> FIELDLINK_LR_BASE)}) exitWith {""};
_station params ["_vehicle","_seat","_label"];
private _id = netId _vehicle;
if (_id in ["","0:0"]) exitWith {""};
private _identity = FIELDLINK_VEHICLE_RADIO_PREFIX + _id + ":" + _seat;
if (isServer) then {
    private _stations = _vehicle getVariable [FIELDLINK_QVAR(radios,stations),createHashMap];
    if (isNil {_stations get _seat}) then {
        private _peer = FIELDLINK_VAR(radios,nextVehicleReceiver) toFixed 0;
        FIELDLINK_VAR(radios,nextVehicleReceiver) = FIELDLINK_VAR(radios,nextVehicleReceiver) + 1;
        _stations set [_seat,_peer];
        _vehicle setVariable [FIELDLINK_QVAR(radios,stations),_stations];
        private _speakers = _vehicle getVariable [FIELDLINK_QVAR(radios,speakerPeers),[]];
        _speakers pushBackUnique _peer;
        _vehicle setVariable [FIELDLINK_QVAR(radios,speakerPeers),_speakers,true];
        FIELDLINK_VAR(radios,vehicleReceivers) set [_peer,[_vehicle,_identity]];
    };
};
_identity

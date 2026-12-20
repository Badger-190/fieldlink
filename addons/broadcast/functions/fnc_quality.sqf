#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_station","_receiver",["_probe",false]];
private _p = _station getVariable ["fieldlink_broadcast_profile",["",100,5000,false,true]];
private _d = _station distance _receiver;private _range = _p select 2;
if (isNull _station || {damage _station >= 1} || {!alive _receiver} || {[_station] call FIELDLINK_FUNC(main,empDisabled)} || {[_receiver] call FIELDLINK_FUNC(main,empDisabled)} || {_d > _range} || {_p select 0 == ""}) exitWith {0};
if !(_p select 3) exitWith {1};
// Cache expensive terrain work for moving receiver pairs; never alter proximity/music paths.
private _cache = _receiver getVariable ["fieldlink_broadcast_path",[objNull,-10,[],0]];
private _pos = getPosASL _receiver;
private _loss = _cache select 3;
if (_probe) exitWith {
 private _path = [(getPosASL _station) vectorAdd [0,0,2],_pos vectorAdd [0,0,1],_station,_receiver] call FIELDLINK_FUNC(radios,pathLoss);
 _loss = (_path param [0,0]) + ((_path param [1,0])-(_path param [0,0]))*(((_p select 1)-30)/482);_receiver setVariable ["fieldlink_broadcast_path",[_station,diag_tickTime,_pos,_loss]];
};
if ((_cache select 0) != _station || {diag_tickTime-(_cache select 1)>3} || {(_cache select 2) distance _pos > 20}) then {fieldlink_broadcast_probes pushBackUnique [_station,_receiver];};
if ((_cache select 0) != _station) then {_loss=0;};
private _quality = (1-((_d+_loss)/_range)^2) max 0 min 1;
{
 private _jam = _y;private _s = _jam getVariable ["fieldlink_jamming_state",[false,false,0,0,0,0,-1,false]];
 private _freq = round ((_p select 1)*10);
 if (alive _jam && {_s select 0} && {_s select 1} && {!([_jam] call FIELDLINK_FUNC(main,empDisabled))} && {_freq >= (_s select 4)} && {_freq <= (_s select 5)}) then {
  private _warm = ((serverTime-(_s select 6))/30) max 0 min 1;
  private _pressure = (1-(_receiver distance _jam)/((_s select 2) max 1)) max 0;
  _quality = _quality * (1-_pressure*_warm);
 };
} forEach (missionNamespace getVariable ["fieldlink_jamming_registry",createHashMap]);
_quality max 0 min 1

#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isNull player}) exitWith {};
private _records = missionNamespace getVariable ["fieldlink_personal_lights",[]];
if (diag_tickTime >= (missionNamespace getVariable ["fieldlink_personal_lightScan",-1])) then {
 fieldlink_personal_lightScan = diag_tickTime+1;
 {
  private _beacon = _x;
  if (_records findIf {(_x select 0) isEqualTo _beacon} < 0) then {
   private _lights = [];
   {
    private _ir = _x;
    private _light = "#lightpoint" createVehicleLocal [0,0,0];
    _light setLightColor ([[1,0.01,0.01],[1,1,1]] select _ir);
    _light setLightAmbient [0,0,0];_light setLightIntensity 0;
    _light setLightIR _ir;_light setLightDayLight true;
    _light setLightUseFlare true;_light setLightFlareSize 0.12;_light setLightFlareMaxDistance 1200;
    _light setLightAttenuation [0,0,0,1,15,30];
    _light attachTo [_beacon,[0,0,0.105]];
    _lights pushBack _light;
   } forEach [false,true];
   _records pushBack [_beacon,_lights];
  };
 } forEach (nearestObjects [player,["fieldlink_personal_beacon"],1500]);
};
private _keep = [];
{
 _x params ["_beacon","_lights"];
 if (isNull _beacon || {player distance _beacon > 1600}) then {{deleteVehicle _x;} forEach _lights;} else {
  private _active = alive _beacon && {_beacon getVariable ["fieldlink_beacon_active",false]} && {!([_beacon] call FIELDLINK_FUNC(main,empDisabled))} && {!isObjectHidden _beacon} && {alive (_beacon getVariable ["fieldlink_personal_activator",objNull])};
  private _pulse = _active && {[serverTime-(_beacon getVariable ["fieldlink_personal_epoch",serverTime])] call fieldlink_fnc_beacon_personalPulse};
  (_lights select 0) setLightIntensity ([0,150] select (_pulse && {_beacon getVariable ["fieldlink_personal_red",true]}));
  (_lights select 1) setLightIntensity ([0,150] select _pulse);
  _keep pushBack _x;
 };
} forEach _records;
fieldlink_personal_lights = _keep;

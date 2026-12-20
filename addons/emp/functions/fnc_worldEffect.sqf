#include "\z\fieldlink\addons\main\script_function.hpp"
// Original local, non-damaging effect using Arma particle assets. No voice/music effects.
params ["_position","_radius"];
private _origin = ASLToAGL (_position vectorAdd [0,0,1.5]);
private _light = "#lightpoint" createVehicleLocal _origin;
_light setLightColor [0.3,0.65,1];_light setLightAmbient [0.12,0.3,0.6];
_light setLightDayLight true;_light setLightBrightness 12;
private _wave = "#particlesource" createVehicleLocal _origin;
_wave setParticleParams [["\A3\data_f\ParticleEffects\Universal\Refract.p3d",1,0,1],"","Billboard",1,1.4,[0,0,0],[0,0,0],0,1,1,0,[3,(_radius min 1000)*2],[[1,1,1,0.8],[1,1,1,0]],[1],0,0,"","",_wave];
_wave setDropInterval 0.05;
private _glow = "#particlesource" createVehicleLocal _origin;
_glow setParticleParams [["\A3\data_f\koule",1,0,1],"","SpaceObject",1,1.2,[0,0,0],[0,0,0],0,1,1,0,[1,(_radius min 1000)*2],[[0.2,0.55,1,0.16],[0.2,0.55,1,0]],[1],0,0,"","",_glow];
_glow setDropInterval 0.05;
[{params ["_wave","_glow"];deleteVehicle _wave;deleteVehicle _glow;},[_wave,_glow],0.07] call CBA_fnc_waitAndExecute;
[{params ["_light"];_light setLightBrightness 2;},[_light],0.15] call CBA_fnc_waitAndExecute;
[{deleteVehicle (_this select 0);},[_light],0.5] call CBA_fnc_waitAndExecute;

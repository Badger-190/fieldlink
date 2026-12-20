#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_kind","_index"];
private _choices = switch (_kind) do {
 case "ring": {[["ringtone1",93.759751],["ringtone2",1.226667],["ringtone3",1.703560]]};
 case "vibrate": {[["vibration1",16],["vibration2",3.165556]]};
 default {[]};
};
_choices param [_index,[]]

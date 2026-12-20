#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_value"];
if !(_value isEqualType [] && {count _value == 5}) exitWith {[]};
_value params ["_name","_frequency","_range","_realism","_microphone"];
if !(_name isEqualType "" && {_frequency isEqualType 0} && {_range isEqualType 0} && {_realism isEqualType true} && {_microphone isEqualType true}) exitWith {[]};
if (count _name < 1 || {count _name > 48} || {toArray _name findIf {_x < 32} >= 0} || {!finite _frequency} || {!finite _range} || {_frequency < 88} || {_frequency > 108} || {_range < 100} || {_range > 100000}) exitWith {[]};
[_name,round (_frequency*10)/10,_range,_realism,_microphone]

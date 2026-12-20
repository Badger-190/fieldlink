#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_text","",[""]],["_code",false,[true]]];
private _result = [];
private _dot = false;
private _fraction = false;
{
    if (_x >= 48 && {_x <= 57}) then {
        if (_code) then {
            if (count _result < 4) then {_result pushBack _x;};
        } else {
            if (!_fraction) then {
                if (!_dot && {count _result == 3}) then {_result pushBack 46; _dot = true;};
                _result pushBack _x;
                if (_dot) then {_fraction = true;};
            };
        };
    } else {
        if (_x == 46 && {!_code} && {!_dot} && {count _result in [2,3]}) then {_result pushBack 46; _dot = true;};
    };
} forEach toArray _text;
toString _result

#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_key","_mods","_bindings"];
private _actual = +_mods;
private _modifier = switch (true) do {
    case (_key in [FIELDLINK_KEY_LSHIFT,FIELDLINK_KEY_RSHIFT]): {0};
    case (_key in [FIELDLINK_KEY_LCTRL,FIELDLINK_KEY_RCTRL]): {1};
    case (_key in [FIELDLINK_KEY_LALT,FIELDLINK_KEY_RALT]): {2};
    default {-1};
};
if (_modifier >= 0) then {_actual set [_modifier,true];};
(_bindings findIf {
    _x params ["_bound","_mods"];
    private _expected = +_mods;
    if (_modifier >= 0) then {_expected set [_modifier,true];};
    _bound > 1 && {_bound == _key} && {_expected isEqualTo _actual}
}) >= 0

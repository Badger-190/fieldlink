#include "\z\fieldlink\addons\main\script_function.hpp"
// CBA marks a modifier key's own modifier as held. Normalize both stored and native forms.
params ["_key","_mods","_bindings"];
private _own = switch (true) do {
 case (_key in [FIELDLINK_KEY_LSHIFT,FIELDLINK_KEY_RSHIFT]): {0};
 case (_key in [FIELDLINK_KEY_LCTRL,FIELDLINK_KEY_RCTRL]): {1};
 case (_key in [FIELDLINK_KEY_LALT,FIELDLINK_KEY_RALT]): {2};
 default {-1};
};
private _actual = +_mods;if (_own >= 0) then {_actual set [_own,true];};
(_bindings findIf {
 _x params ["_boundKey","_boundMods"];
 private _expected = +_boundMods;if (_own >= 0) then {_expected set [_own,true];};
 _boundKey == _key && {_expected isEqualTo _actual}
}) >= 0

#include "\z\fieldlink\addons\main\script_function.hpp"
// Call on the server with a backpack object. No cargo or capacity is changed.
params [["_backpack",objNull,[objNull]],["_enabled",true,[true]],["_range",FIELDLINK_LR_RANGE,[0]]];
if (!isServer || {isNull _backpack} || {!(_backpack isKindOf "Bag_Base")}) exitWith {false};
if (!finite _range || {_range < 500} || {_range > FIELDLINK_RADIO_MAX_NOMINAL_RANGE}) exitWith {false};
_backpack setVariable [FIELDLINK_QVAR(radios,range),_range,true];
_backpack setVariable [FIELDLINK_QVAR(radios,builtin),_enabled,true];
true

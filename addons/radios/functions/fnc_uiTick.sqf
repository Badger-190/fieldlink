#include "..\script_component.hpp"
// UI failures must not interrupt the native radio heartbeat.
disableSerialization;
if (!hasInterface || {isNull player}) exitWith {};
call FIELDLINK_FUNC(radios,presetWatch);
private _display = findDisplay FIELDLINK_RADIO_IDD;
if (!isNull _display) then {["draw",_display] call FIELDLINK_FUNC(radios,programmer);};

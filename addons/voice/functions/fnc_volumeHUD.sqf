#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_display"];
private _level = missionNamespace getVariable [FIELDLINK_QVAR(voice,level), FIELDLINK_VOICE_DEFAULT_LEVEL];
(_display displayCtrl FIELDLINK_VOICE_HUD_LABEL) ctrlSetText format ["%1  |  %2 m", FIELDLINK_VOICE_LABELS select _level, FIELDLINK_VOICE_RANGES select _level];
{
    private _color = +_x;
    if (_forEachIndex > _level) then {_color set [3, 0.16];};
    (_display displayCtrl (FIELDLINK_VOICE_HUD_SEGMENT + _forEachIndex)) ctrlSetBackgroundColor _color;
} forEach FIELDLINK_VOICE_COLORS;

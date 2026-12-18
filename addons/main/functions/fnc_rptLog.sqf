#include "..\script_component.hpp"
// Pass message-producing code to avoid formatting or diagnostic work when off.
// No buffering: messages emitted before settings initialize are discarded.
if !(missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false]) exitWith {false};
params ["_message"];
if (_message isEqualType {}) then {_message = call _message;};
diag_log _message;
true

#include "\z\fieldlink\addons\main\script_function.hpp"
// Only untouched devices may skip grants. Previously used/paused devices still need
// source cleanup, revocation, seat handoff and reconnect behavior from the full path.
params ["_object"];
!isNil {_object getVariable "fieldlink_speaker_source"} ||
{(_object getVariable ["fieldlink_broadcast_tuned",0]) > 0} ||
{_object getVariable ["fieldlink_speaker_playing",false]} ||
{_object getVariable ["fieldlink_speaker_stream",false]}

#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_message","",[""]]];
if (isRemoteExecuted && {remoteExecutedOwner != 2}) exitWith {};
if (hasInterface) then {cutText [_message,"PLAIN DOWN",0.3];};

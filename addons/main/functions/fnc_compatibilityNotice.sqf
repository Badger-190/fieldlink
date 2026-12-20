#include "..\script_component.hpp"
if !(uiNamespace getVariable ["fieldlink_main_incompatible",false]) exitWith {};
[{format ["[Fieldlink] Disabled by incompatible mods: %1. Remove these mods and restart Arma.",uiNamespace getVariable ["fieldlink_main_incompatibilities",[]]]}] call FIELDLINK_FUNC(main,rptLog);
if (!hasInterface) exitWith {};
[{!isNull findDisplay 46},{
    private _reasons = (uiNamespace getVariable ["fieldlink_main_incompatibilities",[]]) apply {format ["%1: %2",_x select 0,_x select 1]};
    private _message = format ["Fieldlink has disabled itself because these loaded mods are not supported alongside it: %1. Fieldlink voice, radios, tablet and other systems will not run on this machine. Remove the listed mods from your launch preset and restart Arma to use Fieldlink.",_reasons joinString "; "];
    [_message,"Fieldlink disabled: incompatible mods"] spawn BIS_fnc_guiMessage;
},[],60] call CBA_fnc_waitUntilAndExecute;

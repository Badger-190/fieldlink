#include "\z\fieldlink\addons\main\script_function.hpp"
if (isServer) then {
    FIELDLINK_VAR(phone,numbers) = createHashMap;
    FIELDLINK_VAR(phone,calls) = createHashMap;
    FIELDLINK_VAR(phone,nextNumber) = 1; FIELDLINK_VAR(phone,nextCall) = 0; FIELDLINK_VAR(phone,missed) = createHashMap;
    [{[objNull,"tick"] call FIELDLINK_FUNC(phone,server);},.2] call CBA_fnc_addPerFrameHandler;
};
FIELDLINK_VAR(phone,audibleRings) = []; FIELDLINK_VAR(phone,audibleAt) = -100;
if (!hasInterface) exitWith {};
FIELDLINK_VAR(phone,directory) = [];
FIELDLINK_VAR(phone,call) = [];
FIELDLINK_VAR(phone,number) = "-----";
FIELDLINK_VAR(phone,dial) = "";
FIELDLINK_VAR(phone,page) = "home";
FIELDLINK_VAR(phone,snake) = [];
FIELDLINK_VAR(phone,paused) = true;
FIELDLINK_VAR(phone,over) = false;
FIELDLINK_VAR(phone,score) = 0;
FIELDLINK_VAR(phone,prefs) = [(call FIELDLINK_FUNC(main,storageNamespace)) getVariable [FIELDLINK_QVAR(phone,prefs),[0,0,3]]] call FIELDLINK_FUNC(phone,prefs);
FIELDLINK_VAR(phone,missedCalls) = [];
FIELDLINK_VAR(phone,selection) = 0; FIELDLINK_VAR(phone,rows) = [];
FIELDLINK_VAR(phone,ringSounds) = createHashMap; FIELDLINK_VAR(phone,progressKey) = ""; FIELDLINK_VAR(phone,progressSound) = -1; FIELDLINK_VAR(phone,suppressedCall) = -1;
FIELDLINK_VAR(phone,browserAction) = compileFinal "params ['_control','_action']; _control ctrlWebBrowserAction _action";
FIELDLINK_VAR(phone,highScore) = (call FIELDLINK_FUNC(main,storageNamespace)) getVariable [FIELDLINK_QVAR(phone,highScore),0];
[FIELDLINK_PHONE_CATEGORY,"openPhone","Open Fieldlink phone",{call FIELDLINK_FUNC(phone,open)},{false},[FIELDLINK_KEY_P,[true,true,false]]] call CBA_fnc_addKeybind;
// The phone display reads these CBA bindings too, because game key handlers may be suppressed by dialogs.
[FIELDLINK_PHONE_CATEGORY,"snakeUp","Snake: up",{false},{false},[FIELDLINK_KEY_UP,[false,false,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_PHONE_CATEGORY,"snakeDown","Snake: down",{false},{false},[FIELDLINK_KEY_DOWN,[false,false,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_PHONE_CATEGORY,"snakeLeft","Snake: left",{false},{false},[FIELDLINK_KEY_LEFT,[false,false,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_PHONE_CATEGORY,"snakeRight","Snake: right",{false},{false},[FIELDLINK_KEY_RIGHT,[false,false,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_PHONE_CATEGORY,"snakePause","Snake: pause/resume",{false},{false},[FIELDLINK_KEY_SPACE,[false,false,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_FUNC(phone,tick),0.05] call CBA_fnc_addPerFrameHandler;

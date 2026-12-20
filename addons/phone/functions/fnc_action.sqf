#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_action",["_digit",""]];
private _display = findDisplay FIELDLINK_PHONE_IDD;
if (isNull _display || {!(([player] call FIELDLINK_FUNC(voice,communication)) select 3)}) exitWith {};
private _page = FIELDLINK_VAR(phone,page);
private _selected = FIELDLINK_VAR(phone,selection);
private _rows = FIELDLINK_VAR(phone,rows);
private _call = FIELDLINK_VAR(phone,call);
switch (_action) do {
    case "volUp";
    case "volDown": {FIELDLINK_VAR(phone,prefs) set [2,((FIELDLINK_VAR(phone,prefs) select 2)+([-1,1] select (_action == "volUp"))) max 0 min 5];};
    case "save": {(call FIELDLINK_FUNC(main,storageNamespace)) setVariable [FIELDLINK_QVAR(phone,prefs),+FIELDLINK_VAR(phone,prefs)]; call FIELDLINK_FUNC(main,storageFlush);};
    case "digit": {
        if (_page == "snake") exitWith {};
        FIELDLINK_VAR(phone,page) = "home";
        if (_digit == "*") then {FIELDLINK_VAR(phone,dial) = "";} else {
            if (_digit == "#") then {["call"] call FIELDLINK_FUNC(phone,action);} else {
                if (count FIELDLINK_VAR(phone,dial) < 5) then {FIELDLINK_VAR(phone,dial) = FIELDLINK_VAR(phone,dial) + _digit;};
            };
        };
    };
    case "open": {
        if (_call isNotEqualTo [] && {(_call select 0) == "ring"}) exitWith {["cancel"] call FIELDLINK_FUNC(phone,audio); ["accept"] call FIELDLINK_FUNC(phone,request);};
        if (_page == "snake") exitWith {["pause"] call FIELDLINK_FUNC(phone,action);};
        if (_page == "home") then {
            FIELDLINK_VAR(phone,page) = ["directory","snake","missed","settings"] select (_selected min 3 max 0);
            if (FIELDLINK_VAR(phone,page) == "snake" && {FIELDLINK_VAR(phone,snake) isEqualTo []}) then {["restart"] call FIELDLINK_FUNC(phone,action);};
         FIELDLINK_VAR(phone,selection) = 0;
        } else {if (_page in ["directory","missed"]) then {["call"] call FIELDLINK_FUNC(phone,action);};};
    };
    case "call": {
        if (_page == "snake" && {_call isEqualTo [] || {(_call select 0) != "ring"}}) exitWith {["restart"] call FIELDLINK_FUNC(phone,action);};
        if (_call isNotEqualTo [] && {(_call select 0) == "ring"}) then {["cancel"] call FIELDLINK_FUNC(phone,audio); ["accept"] call FIELDLINK_FUNC(phone,request);} else {
            if (_page == "home" && {FIELDLINK_VAR(phone,dial) != ""}) then {
                private _match = FIELDLINK_VAR(phone,directory) findIf {(_x select 2) == FIELDLINK_VAR(phone,dial)};
                if (_match >= 0) then {["call",(FIELDLINK_VAR(phone,directory) select _match) select 0] call FIELDLINK_FUNC(phone,request);} else {systemChat "Fieldlink: that number is not available on this server.";};
            } else {
                if (_page in ["directory","missed"] && {_selected >= 0} && {_selected < count _rows}) then {[["call","callback"] select (_page == "missed"),(_rows select _selected) select 0] call FIELDLINK_FUNC(phone,request);} else {FIELDLINK_VAR(phone,page) = "directory";};
            };
        };
    };
    case "end": {["cancel"] call FIELDLINK_FUNC(phone,audio); ["end"] call FIELDLINK_FUNC(phone,request);};
    case "back": {FIELDLINK_VAR(phone,paused) = true;FIELDLINK_VAR(phone,dial) = "";if (_page == "home") then {closeDialog 0;} else {FIELDLINK_VAR(phone,page) = "home";};};
    case "restart": {
        if (_page != "snake") exitWith {};
        FIELDLINK_VAR(phone,snake) = [[5,7],[4,7],[3,7]];
        FIELDLINK_VAR(phone,direction) = [1,0];
        FIELDLINK_VAR(phone,nextDirection) = [1,0];
        FIELDLINK_VAR(phone,turnQueued) = false;
        FIELDLINK_VAR(phone,food) = [10,7];
        FIELDLINK_VAR(phone,score) = 0;
        FIELDLINK_VAR(phone,over) = false;
        FIELDLINK_VAR(phone,paused) = false;
        FIELDLINK_VAR(phone,nextStep) = diag_tickTime + 0.18;
    };
    case "pause": {if (_page == "snake" && {!FIELDLINK_VAR(phone,over)}) then {FIELDLINK_VAR(phone,paused) = !FIELDLINK_VAR(phone,paused);FIELDLINK_VAR(phone,nextStep) = diag_tickTime + 0.18;};};
    default {
        private _directions = createHashMapFromArray [["up",[0,-1]],["down",[0,1]],["left",[-1,0]],["right",[1,0]]];
        if (_page == "snake") then {
            if (!FIELDLINK_VAR(phone,paused) && {!FIELDLINK_VAR(phone,over)} && {!FIELDLINK_VAR(phone,turnQueued)}) then {
                private _next = _directions getOrDefault [_action,[0,0]];
                private _old = FIELDLINK_VAR(phone,direction);
                if (_next isNotEqualTo [0,0] && {_next isNotEqualTo [0-(_old select 0),0-(_old select 1)]}) then {FIELDLINK_VAR(phone,nextDirection) = _next;FIELDLINK_VAR(phone,turnQueued) = true;};
            };
        } else {
            if (_action in ["up","down"]) then {FIELDLINK_VAR(phone,selection) = ((_selected + ([-1,1] select (_action == "down"))) max 0) min ((count _rows - 1) max 0);};
        };
    };
};
if (!(_action in ["up","down","left","right"])) then {playSound "fieldlink_phone_key";};
[] call FIELDLINK_FUNC(phone,render);

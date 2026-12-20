#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
if (diag_tickTime >= FIELDLINK_VAR(radios,nextTowerScan) && {!FIELDLINK_VAR(radios,towerScanRunning)}) then {[] spawn FIELDLINK_FUNC(radios,towerScan);};
private _remove = [];
{
    private _tower = _y;
    private _active = !([_tower] call FIELDLINK_FUNC(main,empDisabled)) && {!isNull _tower} && {alive _tower} && {!isObjectHidden _tower} && {!(_tower getVariable ["fieldlink_hacking_disabled",false])};
    private _position = [0,0,0];
    if (_active) then {
        private _box = boundingBoxReal _tower;
        private _top = (((_box select 1) select 2) - 1) max 2 min 120;
        _position = AGLToASL (_tower modelToWorld [0,0,_top]);
    };
    FIELDLINK_EXTENSION callExtension format ["tower %1 %2 %3 %4 %5",_x,_position select 0,_position select 1,_position select 2,parseNumber _active];
    if (isNull _tower) then {_remove pushBack _x;};
} forEach FIELDLINK_VAR(radios,towerObjects);
{FIELDLINK_VAR(radios,towerObjects) deleteAt _x;} forEach _remove;

call FIELDLINK_FUNC(radios,towerMarkers);

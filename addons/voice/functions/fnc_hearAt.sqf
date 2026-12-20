#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_range",["_volume",1],["_vehicleSpeaker",false]];
if (!isServer || {isNull _unit} || {!FIELDLINK_VAR(voice,aiHearing)} || {_volume <= 0}) exitWith {};
private _sourcePos = if (_vehicleSpeaker) then {(getPosASL _unit) vectorAdd [0,0,1]} else {eyePos _unit};
{
    if (!isPlayer _x && {alive _x} && {simulationEnabled _x}) then {
        private _vehiclePath = [_unit,_x,_sourcePos distance (eyePos _x),_vehicleSpeaker] call FIELDLINK_FUNC(voice,vehiclePath);
        if (!(_vehiclePath select 0)) then {
        private _acoustics = [_sourcePos, eyePos _x, _unit, _x] call FIELDLINK_FUNC(voice,obstruction);
        private _cabinLoss = _vehiclePath select 2;
        private _obstruction = (_acoustics select 0) max _cabinLoss;
        _acoustics set [2,(_acoustics select 2) * (0.65 ^ _cabinLoss)];
        private _heardRange = _range * ((FIELDLINK_VOICE_BARRIER_RANGE ^ _obstruction) max FIELDLINK_VOICE_MIN_RANGE_SCALE);
        private _distance = (eyePos _x) distance _sourcePos;
        // Same distance envelope as native playback, before the frequency filter.
        private _direct = ((1 - _distance / _heardRange) max 0) ^ 1.5;
        private _transmission = FIELDLINK_VOICE_TRANSMISSION_GAIN / (1 + 0.5 * _obstruction) * (((1 - _distance / _range) max 0) ^ 2);
        private _audibility = (_direct max _transmission) * (_acoustics select 2) * _volume;
        if (_distance < _range && {_audibility >= FIELDLINK_VOICE_AI_AUDIBILITY}) then {
            private _amount = linearConversion [FIELDLINK_VOICE_AI_AUDIBILITY, 1, _audibility, 0.2, 1.5, true];
            private _heardPosition = getPosATL _unit;
            if (_obstruction > 0) then {
                // Muffled speech gives an approximate search area, not target identification through walls.
                _amount = 0;
                private _error = (3 + _obstruction * 3 + _distance * 0.15) min 15;
                private _angle = random 360;
                _heardPosition = _heardPosition vectorAdd [sin _angle * _error, cos _angle * _error, 0];
                _heardPosition set [2, 0];
            };
            if (local _x) then {
                if (_amount > 0 && {_x knowsAbout _unit < _amount}) then {_x reveal [_unit, _amount];};
                [_x, _unit, _heardPosition] call FIELDLINK_FUNC(voice,investigate);
            } else {
                [_x, _unit, _amount, _heardPosition] remoteExecCall [FIELDLINK_QFUNC(voice,revealLocal), _x];
            };
        };
        };
    };
} forEach (_unit nearEntities ["CAManBase", _range]);

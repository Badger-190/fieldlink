params ["_d"];
private _handle=_d getVariable ["ib_halo_renderHandle",-1];
if (_handle >= 0) then {[_handle] call CBA_fnc_removePerFrameHandler;_d setVariable ["ib_halo_renderHandle",-1];};

#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure scope rule; live provider eligibility is checked separately on the server.
params ["_requestSide","_author","_type","_status","_viewerSide","_viewerUID"];
_requestSide == _viewerSide && {_author == _viewerUID} && {_type in ["CAS","Medevac","Transport","Air Resupply"]} && {_status in ["Accepted","En route","On station"]}

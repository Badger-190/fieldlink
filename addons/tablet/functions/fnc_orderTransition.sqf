#include "..\script_component.hpp"
params ["_old","_next","_cancelled"];
!_cancelled && {_old in ["New","Acknowledged","Unable"]} && {_next in ["Acknowledged","Unable","Complete"]} && {_old != _next}

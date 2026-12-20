#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure selection. Optional medical packages never make ACE mandatory.
params ["_ace","_kat","_acm"];
if (!_ace) exitWith {"Vanilla"};
if (_acm) exitWith {"ACM"};
if (_kat) exitWith {"KAT"};
"ACE"

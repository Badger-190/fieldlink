#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_mask"];
((_mask*2) mod 16) + floor (_mask/8)

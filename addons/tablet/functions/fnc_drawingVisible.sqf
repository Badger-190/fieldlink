#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_record","_side","_group"];
(_record select 1) == _side && {!(_record select 7)} && {(_record select 3) == "side" || {(_record select 2) == _group}}

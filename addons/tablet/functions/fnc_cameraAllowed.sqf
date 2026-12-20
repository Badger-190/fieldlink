#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_viewer","_source"];
!isNull _viewer && {!isNull _source} && {alive _viewer} && {alive _source} && {group _viewer == group _source} && {side group _viewer == side group _source} && {"fieldlink_helmetCamera" in items _source}

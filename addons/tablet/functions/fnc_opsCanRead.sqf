#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_recordSide","_recordOwner","_viewerSide","_viewer","_commander","_draft"];
_recordSide == _viewerSide && {!_draft || {_commander && {_recordOwner == _viewer}}}

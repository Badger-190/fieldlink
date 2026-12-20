#include "\z\fieldlink\addons\main\script_function.hpp"
FIELDLINK_EXTENSION callExtension "debug_capture 0";
FIELDLINK_VAR(voice,debugActive) = false;
FIELDLINK_VAR(voice,debugRecording) = false;
FIELDLINK_VAR(voice,debugRadioSlot) = 0;
deleteVehicle FIELDLINK_VAR(voice,debugObject);
FIELDLINK_VAR(voice,debugObject) = objNull;
if (FIELDLINK_VAR(voice,debugMarker) != "") then {deleteMarkerLocal FIELDLINK_VAR(voice,debugMarker);};
FIELDLINK_VAR(voice,debugMarker) = "";

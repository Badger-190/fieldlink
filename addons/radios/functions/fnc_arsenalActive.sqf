#include "\z\fieldlink\addons\main\script_function.hpp"
// Keep inventory identities stable while either arsenal owns equipment editing.
!isNull (uiNamespace getVariable ["RscDisplayArsenal",displayNull]) || {!isNull (findDisplay FIELDLINK_ACE_ARSENAL_IDD)} || {!isNull (uiNamespace getVariable [FIELDLINK_QVAR(radios,aceArsenalDisplay),displayNull])}

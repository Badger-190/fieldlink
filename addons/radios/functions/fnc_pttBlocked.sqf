#include "\z\fieldlink\addons\main\script_function.hpp"
// Ordinary dialogs, ACE progress bars and the tablet must not block radio speech.
!isGameFocused || {call FIELDLINK_FUNC(radios,arsenalActive)}

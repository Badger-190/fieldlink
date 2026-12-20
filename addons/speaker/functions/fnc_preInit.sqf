#include "\z\fieldlink\addons\main\script_function.hpp"
["fieldlink_speaker_folder","EDITBOX",["BBB music folder","Client only. Absolute local folder containing MP3 files. Subfolders are named playlists. Up to 32 playlists and 4096 scanned tracks, shown in pages. The folder path is never sent to other players."],[FIELDLINK_SETTINGS_CLIENT_SERVER,"BBB Speakers"],"",FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;

fieldlink_speaker_browserAction = compileFinal "params ['_control','_action']; _control ctrlWebBrowserAction _action";

["fieldlink_speaker_listen","CHECKBOX",["Hear music","Personal only. Turn off all BBB speaker and vehicle music without stopping playback for others."],[FIELDLINK_SETTINGS_CLIENT_SERVER,"BBB Speakers"],true,FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;
["fieldlink_speaker_master","SLIDER",["Personal music volume","Personal master limit for all speaker and vehicle music. Does not affect voice or other players."],[FIELDLINK_SETTINGS_CLIENT_SERVER,"BBB Speakers"],[0,1,1,2],FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;

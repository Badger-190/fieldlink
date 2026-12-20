#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(phone) {
        name = FIELDLINK_ADDON_NAME(Phone);
        author = FIELDLINK_AUTHOR; requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_voice","cba_common","A3_Weapons_F_Items","A3_UI_F"};
        units[] = {}; weapons[] = {FIELDLINK_PHONE_ITEM};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class fieldlink_phone: CBA_MiscItem {
        fieldlink_deviceType = "Phone";
        scope = 2; scopeArsenal = 2;
        displayName = "Fieldlink Phone";
        descriptionShort = "Phone directory, private voice calls and Snake. Open with Ctrl+Shift+P (rebindable).";
        model = FIELDLINK_RADIO_ITEM_MODEL;
        picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 3;};
    };
};
class CfgFunctions {
    class fieldlink {
        class phone {
            FIELDLINK_REGISTER_FUNCTION(phone,init);
            FIELDLINK_REGISTER_FUNCTION(phone,open);
            FIELDLINK_REGISTER_FUNCTION(phone,load);
            FIELDLINK_REGISTER_FUNCTION(phone,action);
            FIELDLINK_REGISTER_FUNCTION(phone,render);
            FIELDLINK_REGISTER_FUNCTION(phone,tick);
            FIELDLINK_REGISTER_FUNCTION(phone,step);
            FIELDLINK_REGISTER_FUNCTION(phone,request);
            FIELDLINK_REGISTER_FUNCTION(phone,server);
            FIELDLINK_REGISTER_FUNCTION(phone,response);
            FIELDLINK_REGISTER_FUNCTION(phone,prefs);
            FIELDLINK_REGISTER_FUNCTION(phone,timeline);
            FIELDLINK_REGISTER_FUNCTION(phone,audioCatalog);
            FIELDLINK_REGISTER_FUNCTION(phone,missed);
            FIELDLINK_REGISTER_FUNCTION(phone,serverTick);
            FIELDLINK_REGISTER_FUNCTION(phone,soundSync);
            FIELDLINK_REGISTER_FUNCTION(phone,audio);
            FIELDLINK_REGISTER_FUNCTION(phone,web);

        };
    };
};
class Extended_PostInit_EventHandlers {
    class FIELDLINK_ADDON(phone) {init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(phone,init));};
};
class CfgRemoteExec {
    class Functions {
        class FIELDLINK_FUNC(phone,server) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(phone,response) {allowedTargets = 1; jip = 0;};
        class FIELDLINK_FUNC(phone,soundSync) {allowedTargets = 0; jip = 0;};
    };
};
class CfgSounds {
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring1_volume1,sounds\ringtone1.ogg,0.25);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring1_volume2,sounds\ringtone1.ogg,0.5);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring1_volume3,sounds\ringtone1.ogg,0.75);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring1_volume4,sounds\ringtone1.ogg,1.0);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring1_volume5,sounds\ringtone1.ogg,1.25);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring2_volume1,sounds\ringtone2.ogg,0.25);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring2_volume2,sounds\ringtone2.ogg,0.5);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring2_volume3,sounds\ringtone2.ogg,0.75);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring2_volume4,sounds\ringtone2.ogg,1.0);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring2_volume5,sounds\ringtone2.ogg,1.25);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring3_volume1,sounds\ringtone3.ogg,0.25);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring3_volume2,sounds\ringtone3.ogg,0.5);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring3_volume3,sounds\ringtone3.ogg,0.75);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring3_volume4,sounds\ringtone3.ogg,1.0);
    FIELDLINK_PHONE_RING_SOUND(fieldlink_phone_ring3_volume5,sounds\ringtone3.ogg,1.25);
    class fieldlink_phone_key {name = "Fieldlink phone key"; sound[] = {FIELDLINK_QPATH(phone,sounds\key.wav),0.2,1}; titles[] = {};};
    class fieldlink_phone_eat {name = "Fieldlink Snake point"; sound[] = {FIELDLINK_QPATH(phone,sounds\eat.wav),0.2,1}; titles[] = {};};
};
class FIELDLINK_VAR(phone,dialog) {
    idd = FIELDLINK_PHONE_IDD; movingEnable = 0; enableSimulation = 1;
    onLoad = FIELDLINK_STRINGIFY(_this call FIELDLINK_FUNC(phone,load));
    onUnload = FIELDLINK_STRINGIFY(FIELDLINK_VAR(phone,paused) = true; ['previewStop'] call FIELDLINK_FUNC(phone,audio); saveProfileNamespace);
    class controls {};
};

class RscButton;
class FIELDLINK_VAR(phone,button): RscButton {
    colorText[] = {0,0,0,0};
    colorBackground[] = {0,0,0,0};
    colorBackgroundActive[] = {0,0,0,0};
    colorBackgroundDisabled[] = {0,0,0,0};
    colorFocused[] = {0,0,0,0};
    colorShadow[] = {0,0,0,0};
    borderSize = 0;
};

class fieldlink_phone_browser {
 type = 106; idc = -1; style = 0; deletable = 1;
 x = 0; y = 0; w = 1; h = 1;
 colorBackground[] = {0,0,0,0}; allowExternalURL = 0; url = "";
};

class RscText;
class RscTitles {
    class FIELDLINK_VAR(voice,volumeHUD) {
        idd = -1;
        duration = 2.5;
        fadeIn = 0;
        fadeOut = 0.35;
        movingEnable = 0;
        onLoad = FIELDLINK_STRINGIFY(_this call FIELDLINK_FUNC(voice,volumeHUD));
        class controls {
            class Label: RscText {
                idc = FIELDLINK_VOICE_HUD_LABEL;
                style = 2;
                x = "safeZoneX + safeZoneW * 0.4";
                y = "safeZoneY + safeZoneH * 0.89";
                w = "safeZoneW * 0.2";
                h = "safeZoneH * 0.03";
                sizeEx = "safeZoneH * 0.022";
                colorBackground[] = {0,0,0,0.65};
                text = "";
            };
            class Whisper: RscText {
                idc = FIELDLINK_VOICE_HUD_SEGMENT;
                x = "safeZoneX + safeZoneW * 0.4";
                y = "safeZoneY + safeZoneH * 0.923";
                w = "safeZoneW * 0.0485";
                h = "safeZoneH * 0.008";
                colorBackground[] = {0.2,0.85,0.25,1};
                text = "";
            };
            class Normal: Whisper {
                idc = FIELDLINK_VOICE_HUD_SEGMENT + 1;
                x = "safeZoneX + safeZoneW * 0.4505";
            };
            class Yelling: Whisper {
                idc = FIELDLINK_VOICE_HUD_SEGMENT + 2;
                x = "safeZoneX + safeZoneW * 0.501";
            };
            class Shouting: Whisper {
                idc = FIELDLINK_VOICE_HUD_SEGMENT + 3;
                x = "safeZoneX + safeZoneW * 0.5515";
            };
        };
    };
};

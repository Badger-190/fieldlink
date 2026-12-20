#include "..\script_component.hpp"
// Inspect loaded identities only, not paths to shared textures or mission text.
params [["_identities",[],[[]]]];
private _matches = [];
{
    private _tokens = (toLower _x) splitString " _-./\()[]:@'";
    // CZA ships this optional adapter even when TFAR is absent.
    private _optionalTfarAdapter = toLower _x == "crowsza_tfar";
    private _entry = [];
    if ((_tokens findIf {(_x find "ctab") == 0}) >= 0) then {
        _entry = ["cTab", "overlapping tablet and BFT systems"];
    } else {
        if ("tfar" in _tokens && {"scribbles" in _tokens}) then {
            _entry = ["TFAR Scribbles", "requires the unsupported TFAR radio framework"];
        } else {
            if ("tfar" in _tokens && {"setter" in _tokens}) then {
                _entry = ["TFAR Radio Setter", "requires the unsupported TFAR radio framework"];
            } else {
                if (("tfar" in _tokens && {!_optionalTfarAdapter}) || {"task" in _tokens && {"force" in _tokens} && {"radio" in _tokens}}) then {
                    _entry = ["TFAR", "overlapping radio and voice frameworks"];
                } else {
                    if ("acre" in _tokens || {"acre2" in _tokens}) then {
                        _entry = ["ACRE", "overlapping radio and voice frameworks"];
                    } else {
                        if ("crowsew" in _tokens || {("crows" in _tokens || {"crow" in _tokens}) && {"ew" in _tokens}}) then {
                            _entry = ["Crows EW", "overlapping electronic warfare and EMP systems"];
                        };
                    };
                };
            };
        };
    };
    if (_entry isNotEqualTo []) then {_matches pushBackUnique _entry;};
} forEach _identities;
_matches

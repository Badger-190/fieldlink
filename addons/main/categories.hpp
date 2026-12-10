// Central ownership for editor categories. Add module/vehicle categories here
// in their appropriate config namespaces when an actual consumer needs them.
class CfgEditorCategories {
    class FIELDLINK_CATEGORY {
        displayName = FIELDLINK_NAME;
    };
};
class CfgEditorSubcategories {
    class fieldlink_equipment { displayName = "Communications Equipment"; };
};

class CfgFactionClasses {
 class NO_CATEGORY;
 class fieldlink_modules: NO_CATEGORY {displayName = FIELDLINK_NAME;};
};

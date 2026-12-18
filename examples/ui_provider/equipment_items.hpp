class fieldlink_booster_antenna;
class ib_example_booster: fieldlink_booster_antenna {
 displayName = "Example Booster";
 fieldlink_booster_object = "ib_example_booster_deployed";
};
class fieldlink_personal_green;
class ib_example_personal: fieldlink_personal_green {
 displayName = "Example Personal Beacon";
 baseWeapon = "ib_example_personal";
 ace_arsenal_uniqueBase = "ib_example_personal";
 fieldlink_personal_object = "ib_example_personal_deployed";
 fieldlink_personal_variants[] = {"ib_example_personal_0","ib_example_personal_1","ib_example_personal_2","ib_example_personal_3"};
};
class ib_example_personal_0: ib_example_personal {scope=1;scopeArsenal=0;fieldlink_personal_side=0;};
class ib_example_personal_1: ib_example_personal {scope=1;scopeArsenal=0;fieldlink_personal_side=1;};
class ib_example_personal_2: ib_example_personal {scope=1;scopeArsenal=0;fieldlink_personal_side=2;};
class ib_example_personal_3: ib_example_personal {scope=1;scopeArsenal=0;fieldlink_personal_side=3;};

    // Sounds. Included in CfgStorm_EffectPresets

    // hailstones that patter down everywhere around the player. The single large ones are in fx_debris
    class GVAR(AmbienceHail): EGVAR(core_sound,base) {
        scope = 2;
        type = "ambience";
        sounds[] = {QGVAR(AmbienceHail1), QGVAR(AmbienceHail2), QGVAR(AmbienceHail3)};
        volume = 1.8;
    };

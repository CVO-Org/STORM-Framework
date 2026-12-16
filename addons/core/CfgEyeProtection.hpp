// storm_core_eyeProtection: 1 the item protects the eyes in a storm, 0 it doesn't. Other mods can set it in their own classes.
// Only for items where ACE_Protection and the armour of the face give the wrong answer, see storm_core_fnc_isEyeProtection
class CfgGlasses {
    class None;

    class G_Goggles_VR: None {
        GVAR(eyeProtection) = 1;
    };
    class G_RegulatorMask_base_F: None {
        GVAR(eyeProtection) = 1;
    };
};

class CfgWeapons {
    class H_HelmetHBK_base_F;

    // only covers the jaw
    class H_HelmetHBK_chops_base_F: H_HelmetHBK_base_F {
        GVAR(eyeProtection) = 0;
    };
};

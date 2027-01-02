#define COMPONENT fx_lightning


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Effects: Lightning


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"

// the thunders in CfgSounds, by the distance of the listener: a crack near the strike, a rumble far away.
// The server chooses one of each pool per strike, every player hears the one for his own distance
#define THUNDER_POOLS [ \
    [ \
        QGVAR(ThunderNear01), QGVAR(ThunderNear02), QGVAR(ThunderNear03), QGVAR(ThunderNear04), \
        QGVAR(ThunderNear05), QGVAR(ThunderNear06) \
    ], \
    [ \
        QGVAR(ThunderMiddle01), QGVAR(ThunderMiddle02), QGVAR(ThunderMiddle03), QGVAR(ThunderMiddle04), \
        QGVAR(ThunderMiddle05), QGVAR(ThunderMiddle06), QGVAR(ThunderMiddle07), QGVAR(ThunderMiddle08), \
        QGVAR(ThunderMiddle09), QGVAR(ThunderMiddle10), QGVAR(ThunderMiddle11), QGVAR(ThunderMiddle12), \
        QGVAR(ThunderMiddle13), QGVAR(ThunderMiddle14), QGVAR(ThunderMiddle15), QGVAR(ThunderMiddle16), \
        QGVAR(ThunderMiddle17), QGVAR(ThunderMiddle18), QGVAR(ThunderMiddle19), QGVAR(ThunderMiddle20), \
        QGVAR(ThunderMiddle21), QGVAR(ThunderMiddle22), QGVAR(ThunderMiddle23), QGVAR(ThunderMiddle24), \
        QGVAR(ThunderMiddle25) \
    ], \
    [ \
        QGVAR(ThunderFar01), QGVAR(ThunderFar02), QGVAR(ThunderFar03), QGVAR(ThunderFar04), \
        QGVAR(ThunderFar05), QGVAR(ThunderFar06), QGVAR(ThunderFar07), QGVAR(ThunderFar08), \
        QGVAR(ThunderFar09), QGVAR(ThunderFar10), QGVAR(ThunderFar11), QGVAR(ThunderFar12), \
        QGVAR(ThunderFar13), QGVAR(ThunderFar14), QGVAR(ThunderFar15), QGVAR(ThunderFar16), \
        QGVAR(ThunderFar17), QGVAR(ThunderFar18) \
    ] \
]

// what burns after a strike, see storm_fx_lightning_fnc_getFire
#define FIRE_NONE 0
#define FIRE_GROUND 1
#define FIRE_TREE 2

// m/s. Below, the strikes of directionMode 1 have no wind to follow and keep their last direction
#define WIND_LEAST 1

// metres up to which the near and the middle pool are used. Further away: the far pool
#define THUNDER_NEAR 500
#define THUNDER_MIDDLE 2000

// pitch of the thunder, chosen per strike. Lower is deeper and a little longer
#define THUNDER_PITCH_MIN 0.85
#define THUNDER_PITCH_MAX 1.1

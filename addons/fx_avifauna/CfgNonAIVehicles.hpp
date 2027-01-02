// The crow of the game without its own voice: a flock would call all the time, and the calls of this addon wouldn't be heard.
// camCreate makes it on one machine only
class CfgNonAIVehicles {
    class SeaGull;
    class Crowe: SeaGull {};
    class GVAR(Crow): Crowe {
        singSound[] = {"", 0, 1, 1};
    };
};

// AI skill: the AI sees and shoots worse in the storm.
// Every value is what is left of the skill: 1 is all of it, 0.4 is 40 %.
class storm_sfx_skill_base;

class mytag_ai_skill_RedDust: storm_sfx_skill_base {
    scope = 2;

    general = 0.5;
    courage = 0.5;
    aimingAccuracy = 0.2;
    aimingShake = 0.5;
    aimingSpeed = 0.5;
    commanding = 0.5;
    spotDistance = 0.15;    // how far it sees
    spotTime = 0.15;        // how fast it notices somebody
    reloadSpeed = 0.7;
};

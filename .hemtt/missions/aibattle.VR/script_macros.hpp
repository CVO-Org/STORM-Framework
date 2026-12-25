// metres between two battles. More than the view distance: the AI can't know anything beyond that
#define BATTLE_DISTANCE 2000
#define VIEW_DISTANCE 1200
// battles that fit on the map: 4 x 4
#define BATTLES_PER_ROW 4
#define BATTLES_MAX 16
#define FIRST_BATTLE 1096

// metres from the middle to where a side starts, and between the middle and a squad
#define START_DISTANCE 200
#define SQUAD_OFFSET 30
#define UNIT_SPACING 5

// of every soldier, as in the measurement "How well the AI sees and hits" in extras\design\DESIGN.md
#define SKILL 0.7
// the same on both sides. No grenades and no launchers, so every shot is a bullet
#define SQUAD ["B_Soldier_SL_F", "B_Soldier_F", "B_soldier_AR_F", "B_Soldier_F", "B_Soldier_F", "B_soldier_AR_F", "B_Soldier_F", "B_Soldier_F"]

// upper ends in metres of the distance classes for shots and hits, the last class is everything above
#define DISTANCE_CLASSES [25, 50, 100, 200]

// index in the arrays with one value per side
#define SIDES [west, east]

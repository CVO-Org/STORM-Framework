#define COMPONENT sfx_blink


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED SFX Blink


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Limits that no preset and no setting can change, so that blinks never flicker.
// Seconds between two series of blinks, at least, in real time
#define MIN_PAUSE 3
// Seconds a blink takes, at most. The duration of the layer in RscTitles.hpp has to be longer
#define MAX_DURATION 1

// Seconds between two runs of the timer
#define TICK 0.5

// The eye irritation, 0..100 (see DESIGN.md)
#define IRRITATION_MAX 100
// a series of blinks starts at UPPER and ends below LOWER
#define SERIES_UPPER 70
#define SERIES_LOWER 40
// points per second the eyes recover without wind, in cover or with eye protection
#define DECAY 2
// points per second once nothing irritates the eyes any more (no storm, no wind): after a storm they are clear within seconds
#define DECAY_CALM 10
// during a series the eyes get irritated half as fast, so that a dense storm doesn't keep the player blinking forever
#define SERIES_RATE 0.5
// points one blink takes away, random in between. A blink on the key takes away more
#define RELIEF_MIN 5
#define RELIEF_MAX 20
#define KEY_RELIEF_MIN 10
#define KEY_RELIEF_MAX 25
// seconds between two blinks on the key, at least, in real time
#define KEY_COOLDOWN 1

// One blink: seconds, random in between
#define BLINK_DURATION_MIN 0.15
#define BLINK_DURATION_MAX 0.5
// chance that a blink only flutters: the lids close to FLUTTER_MIN..FLUTTER_MAX of what squinting leaves open
#define FLUTTER_CHANCE 0.2
#define FLUTTER_MIN 0.4
#define FLUTTER_MAX 0.7
// Seconds between two blinks of a series, random in between
#define GAP_MIN 0.3
#define GAP_MAX 1.2
// a double blink: the next one follows after DOUBLE_GAP_MIN..MAX, the lids only open to DOUBLE_OPEN_MIN..MAX closed in between.
// Never two double blinks in a row: at most two fast blinks
#define DOUBLE_CHANCE 0.25
#define DOUBLE_GAP_MIN 0.1
#define DOUBLE_GAP_MAX 0.2
#define DOUBLE_OPEN_MIN 0.25
#define DOUBLE_OPEN_MAX 0.5

// Grit: with badly irritated eyes, sand and dirt stay in them. Blinking and waiting don't bring the irritation below the grit,
// only rubbing the eyes takes it out at once. It grows while the irritation is above GRIT_START, in parts of the rate of the storm
#define GRIT_START 50
#define GRIT_RATE 0.25
#define GRIT_MAX 55
// points of grit per second that go away by themselves: in cover or with eye protection, and once nothing irritates the eyes any more
#define GRIT_DECAY 0.5
#define GRIT_DECAY_CALM 2
// rubbing the eyes: points it takes away on top of the grit, seconds with closed eyes, seconds until the next time (real time)
#define RUB_RELIEF 40
#define RUB_DURATION 1
#define RUB_COOLDOWN 5
// the ACE action is there from this irritation on
#define RUB_START 20

// Tears: the picture gets soft from TEARS_START on, most at 100
#define TEARS_START 40
#define TEARS_BLUR 0.5
// size of the waves in parts of the screen
#define TEARS_WAVES 0.002

// Aiming: seconds the eyes can stay open although a series is due. Recovers as fast once no series is due
#define HOLD_MAX 8
// seconds that make the first blink afterwards longer, after the full HOLD_MAX. Together with BLINK_DURATION_MAX at most MAX_DURATION
#define STRAIN_DURATION 0.5

// The pictures of the lids: height in parts of the screen, and the line in the picture (0 top, 1 bottom, in the middle of its width)
// where two overlapping soft edges are about as dark as one lid. The lines meet at LID_MEET, in parts of the screen from the top
#define LID_HEIGHT 0.9
#define LID_LINE 0.683
#define LID_MEET 0.58

// Squinting: the lids start to close at SQUINT_START and are at SQUINT_MAX at 100. 1 would be closed. Up to about a third, only
// their soft edge is on the screen. They close fast at first (power below 1), so they show as soon as some sand is in the eyes
#define SQUINT_START 20
#define SQUINT_MAX 0.6
#define SQUINT_POWER 0.5
// how dark the lids are while squinting
#define SQUINT_ALPHA 0.9

// goggle dust: points for one more stage of dust on the lens
#define DUST_STAGE 100

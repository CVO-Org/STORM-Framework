#define COMPONENT fx_blink


// This is being used for the Addon's Name and can be "My Addon Template Framework"
#define COMPONENT_BEAUTIFIED Effects: Blink


#include "\zrn\storm\addons\main\script_mod.hpp"
#include "\zrn\storm\addons\main\script_macros.hpp"


// Limits that no preset and no setting can change, so that blinks never flicker.
// Seconds between two series of blinks, at least, in real time
#define MIN_PAUSE 3
// Seconds a blink takes, at most. LID_TIMEOUT has to be longer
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
// During a blink and right after it, only this part of the irritation counts. Then it goes back to all of it within CALM_MIN
// to CALM_MAX seconds, random after every blink.
// So a blink helps for a while, and a dense storm doesn't keep the player blinking forever
#define CALM_RATE 0.1
#define CALM_MIN 4
#define CALM_MAX 14
// points one blink takes away, random in between. A blink on the key takes away less, but there are always several
#define RELIEF_MIN 5
#define RELIEF_MAX 20
#define KEY_RELIEF_MIN 4
#define KEY_RELIEF_MAX 8
// how many blinks one press of the key makes, and the seconds between two of them
#define KEY_BLINKS_MIN 2
#define KEY_BLINKS_MAX 4
#define KEY_GAP_MIN 0.12
#define KEY_GAP_MAX 0.5
// seconds after the blinks of the key until it works again, in real time
#define KEY_COOLDOWN 1
// how dark it gets, no matter which storm
#define KEY_DARKNESS 0.9

// One blink: seconds, random in between
#define BLINK_DURATION_MIN 0.15
#define BLINK_DURATION_MAX 0.5
// chance of a heavy blink, and the seconds it takes longer
#define HEAVY_CHANCE 0.15
#define HEAVY_DURATION 0.3
// Every blink moves differently. Parts of its time: closing, and closed at least and at most. The rest is for opening
#define CLOSING_MIN 0.2
#define CLOSING_MAX 0.36
#define CLOSED_MIN 0.08
#define CLOSED_MAX 0.28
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

// The lids are a dark ellipse around the open part of the eye, see storm_fx_blink_fnc_getLids. The look is from Zorn, made with the
// post process editor. In parts of the screen, so 0.5 is from the middle to its side
// Half the width of the ellipse when the lids are nearly closed, and how much wider it is when they are open: squinting narrows it from
// the sides, too
#define LID_WIDTH 0.32
#define LID_WIDTH_OPEN 0.32
// how it gets darker from the middle to the edge of the ellipse: distance ^ LID_SOFTNESS. A higher number has a harder edge
#define LID_SOFTNESS 3
// brightness and contrast outside of it, for a darkness of LID_DARKNESS
#define LID_DARKNESS 0.95
#define LID_BRIGHTNESS 0.21
#define LID_CONTRAST 0.39
// how far below the middle of the screen the lids meet: the upper one comes further down
#define LID_CENTER 0.08
// seconds after which the lids disappear if no script shows them any more. Longer than TICK and MAX_DURATION
#define LID_TIMEOUT 2

// Squinting: the lids start to close at SQUINT_START and are at SQUINT_MAX at 100. 1 would be closed. Up to about 0.1
// nothing of them can be seen. They close fast at first (power below 1), so they show as soon as some sand is in the eyes
#define SQUINT_START 20
#define SQUINT_MAX 0.6
#define SQUINT_POWER 0.5
// Seconds the lids take to the next value of the timer. A bit longer than TICK, so they never stand still in between
#define SQUINT_COMMIT (1.2 * TICK)
// The lids are never quite still: now and then they go to another place, at most this far from where they should be. Random strength
// and speed. Seconds in between, on average: with slightly and with badly irritated eyes
#define WAVER_MAX 0.05
#define WAVER_PAUSE_START 6
#define WAVER_PAUSE_END 2
// blur of the picture while squinting, at 100. It grows slowly at first (power above 1)
#define SQUINT_BLUR 0.8
#define SQUINT_BLUR_POWER 1.5

// goggle dust: points for one more stage of dust on the lens
#define DUST_STAGE 100

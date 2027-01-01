/*
* Author: Zorn
* Sets the signal "wind" to a fixed speed. The wind of the game needs many seconds to get to what setWind has set, and turns as it likes.
* The wind itself doesn't change.
*
* Arguments:
* 0: Wind speed in m/s, -1 for the real wind again <NUMBER> (default: -1)
*
* Return Value:
* None
*
* Example:
* [20] call autotest_helper_fnc_windSignal;
*
* Public: No
*/

params [ ["_speed", -1, [0]] ];

if ( isNil "autotest_windSignal" ) then { autotest_windSignal = storm_core_signals get "wind" };

storm_core_signals set ["wind", [compile str _speed, autotest_windSignal] select (_speed < 0)];

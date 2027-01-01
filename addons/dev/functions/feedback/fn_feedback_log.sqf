#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Writes a line for tools\feedback-report.ps1 to the RPT:  [storm][feedback] <kind>|<value>|...
*   start|<round>|<values>   a round begins
*   storm|<round>|<preset>|<values>
*                            a storm starts, also after "play again"
*   part|<round>|...         a part of a rating, see fn_logRating.sqf
*   skip|<round>|<preset>    skipped without a rating
*   reset|<round>            the ratings were reset, see fn_reset.sqf
*   done|<round>|<ratings>   the round is over
*
* Arguments:
* Values, the first is the kind <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["storm", storm_dev_feedback_round, "storm_presets_Sandstorm"] call storm_dev_fnc_feedback_log;
*
* Public: No
*/

diag_log text ("[storm][feedback] " + (_this joinString "|"));

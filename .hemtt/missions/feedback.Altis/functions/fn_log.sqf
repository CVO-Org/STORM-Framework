/*
* Author: Zorn
* Writes a line for tools\feedback-report.ps1 to the RPT:  [storm][feedback] <kind>|<value>|...
*   start|<round>|<values>   a round begins
*   storm|<round>|<preset>   a storm starts, also after "play again"
*   rating|<JSON>            a rating, see fn_save.sqf
*   skip|<round>|<preset>    skipped without a rating
*   done|<round>|<ratings>   the round is over
*
* Arguments:
* Values, the first is the kind <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["storm", feedback_round, "storm_presets_Sandstorm"] call feedback_fnc_log;
*
* Public: No
*/

diag_log text ("[storm][feedback] " + (_this joinString "|"));

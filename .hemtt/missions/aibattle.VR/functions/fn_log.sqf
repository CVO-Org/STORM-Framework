/*
* Author: Zorn
* Writes a line for tools\aibattle-report.ps1 to the RPT:  [storm][aibattle] <kind>|<value>|...
*   start|<run>|<values>      the mission begins
*   pass|<run>|<values>       a pass begins: all battles at the same time with one condition
*   battle|<JSON>             the result of a battle, see fn_battleOver.sqf
*   passDone|<run>|<values>   all battles of the pass are over
*   warning|<run>|<text>      something that makes a result doubtful
*   done|<run>|<battles>      the mission is over
*
* Arguments:
* Values, the first is the kind <ARRAY>
*
* Return Value:
* None
*
* Example:
* ["done", aibattle_run, "90"] call aibattle_fnc_log;
*
* Public: No
*/

diag_log text ("[storm][aibattle] " + (_this joinString "|"));

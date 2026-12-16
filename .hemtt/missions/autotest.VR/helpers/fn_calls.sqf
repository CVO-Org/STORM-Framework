/*
* Author: Zorn
* Returns the logged calls of the fake effects (autotest_helper_fnc_fakeEffects).
*
* Arguments:
* 0: "onapply", "onupdate" or "onremove" <STRING>
* 1: Slot ID, "" for all <STRING> (default: "")
*
* Return Value:
* [entry, arguments, CBA_missionTime] per call <ARRAY>
*
* Example:
* ["onapply", "autotest_excl"] call autotest_helper_fnc_calls;
*
* Public: No
*/

params ["_entry", ["_slot", ""]];

autotest_calls select { (_x select 0) isEqualTo _entry && { _slot isEqualTo "" || { ((_x select 1) select 0) isEqualTo _slot } } }

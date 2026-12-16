/*
* Author: Zorn
* Counts the running loops of core in the list of CBA.
*
* Arguments:
* None
*
* Return Value:
* Loops <NUMBER>
*
* Example:
* call autotest_helper_fnc_loops;
*
* Public: No
*/

{ (_x select 0) isEqualTo storm_core_fnc_loop } count cba_common_perFrameHandlerArray

/*
* Author: Zorn
* What a client that joins now gets from storm_core_placement for one type, when it asks for the whole lists.
*
* Arguments:
* 0: Type <STRING>
*
* Return Value:
* [number of the last change, list]. [0, []] if nothing was ever sent <ARRAY>
*
* Example:
* ["fires"] call autotest_helper_fnc_placementAnswer;
*
* Public: No
*/

params ["_type"];

private _result = [0, []];
// in one go, so the answer can only be the one to this question. The owner 2 is the server, so nothing leaves this machine
isNil {
    autotest_placementAnswer = [];
    private _handler = ["storm_core_placement_lists", { autotest_placementAnswer = _this select 0 }] call CBA_fnc_addEventHandler;
    [2] call storm_core_placement_fnc_sendAll;
    ["storm_core_placement_lists", _handler] call CBA_fnc_removeEventHandler;
    {
        _x params ["_name", "_revision", "_list"];
        if ( _name isEqualTo _type ) then { _result = [_revision, _list] };
    } forEach autotest_placementAnswer;
    autotest_placementAnswer = nil;
};
_result

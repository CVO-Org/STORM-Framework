#include "..\script_component.hpp"

/*
* Author: Zorn
* Client: the values of the post process effect "ColorCorrections" that draws the lids. The picture gets darker from the middle to the edge of
* an ellipse, and is dark outside of it. One effect for both lids, so nothing can overlap and get darker twice.
*
* Notes:
* - The ellipse is wider than the screen while the lids are open. Then its corners close first, and at last it is a line.
*
* Arguments:
* 0: How far the lids are closed, 0 to 1 <NUMBER>
* 1: How dark they are, 1 is black <NUMBER>
*
* Return Value:
* Values for ppEffectAdjust <ARRAY>
*
* Example:
* [0.5, 0.9] call storm_sfx_blink_fnc_getLids
*
* Public: No
*/

params ["_closure", "_darkness"];

private _open = 1 - ((_closure max 0) min 1);

// half of the ellipse in both directions. Fully open it is so large that the corners of the screen stay bright, too
private _height = 0.68 * _open + 1.6 * _open ^ 8;
private _width  = LID_WIDTH + LID_WIDTH_OPEN * _open + 1.6 * _open ^ 6;
private _dark = _darkness / LID_DARKNESS;

[
    1 - (1 - LID_BRIGHTNESS) * _dark,
    1 - (1 - LID_CONTRAST) * _dark,
    0,
    [0, 0, 0, 0],
    [1, 1, 1, 1],
    [0.299, 0.587, 0.114, 0],
    [_width, _height, 0, 0, LID_CENTER * (1 - _open), 0, LID_SOFTNESS + 3 * _open ^ 6]
]

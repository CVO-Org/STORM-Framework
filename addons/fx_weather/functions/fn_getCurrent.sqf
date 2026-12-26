#include "..\script_component.hpp"

/*
* Author: Zorn
* Returns the weather values of this machine right now, as far as the weather effect changes them.
*
* Arguments:
* None
*
* Return Value:
* "overcast", "rain", "gusts", "waves", "lightnings", "humidity": 0..1, "wind": vector in m/s <HASHMAP>
*
* Example:
* [] call storm_fx_weather_fnc_getCurrent
*
* Public: No
*/

createHashMapFromArray [
    ["overcast",   overcast  ],
    ["rain",       rain      ],
    ["gusts",      gusts     ],
    ["waves",      waves     ],
    ["lightnings", lightnings],
    ["humidity",   humidity  ],
    ["wind",       wind      ]
]

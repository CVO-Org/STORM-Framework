#include "..\script_component.hpp"


// After preInit, so all types and handlers are there. The machine of the server gets every change from the first one on
if ( hasInterface && { !isServer } && { !isNil QGVAR(types) } ) then { [] call FUNC(requestAll) };

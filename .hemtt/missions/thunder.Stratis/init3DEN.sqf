// Starts the preview by itself, once per game session. Back in the editor, Play starts it again.
if ( uiNamespace getVariable ["thunder_started", false] ) exitWith {};
uiNamespace setVariable ["thunder_started", true];

[] spawn {
    waitUntil { !isNull findDisplay 313 };
    uiSleep 3;
    if !( is3DEN ) exitWith {};
    do3DENAction "MissionPreview";
};

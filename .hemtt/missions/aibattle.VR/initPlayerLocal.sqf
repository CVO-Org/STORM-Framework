// singleplayer only: the server and the player are the same machine
if !( isServer ) exitWith {
    systemChat "The AI battle mission is for singleplayer.";
};

[] spawn aibattle_fnc_run;

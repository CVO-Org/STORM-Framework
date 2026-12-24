// singleplayer only: the server and the player are the same machine
if !( isServer ) exitWith {
    systemChat "The feedback mission is for singleplayer.";
};

[] spawn feedback_fnc_run;

// The storm list, made in functions\fn_list.sqf
class GVAR(feedback_list) {
    idd = IDD_LIST;
    movingEnable = 0;
    enableSimulation = 1;
    class controls {};
};

// The rating dialog. Its controls are made in functions\fn_dialog.sqf, so the list of effects can follow the preset
class GVAR(feedback_dialog) {
    idd = IDD_DIALOG;
    movingEnable = 0;
    enableSimulation = 1;
    class controls {};
};

// The game only opens pages on this list. The button "New GitHub issue" of the list needs the page of STORM (ctrlSetURL)
class CfgCommands {
    allowedHTMLLoadURIs[] += {"https://github.com/CVO-Org/STORM-Framework/*"};
};

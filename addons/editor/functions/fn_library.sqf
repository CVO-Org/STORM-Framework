#include "..\script_component.hpp"

/*
* Author: Zorn
* Actions of the library. The entries are in profileNamespace, which is saved after every change. See "Library" in
* extras\design\DESIGN.md.
*
* Notes:
* - save: the storm of the dialog, under its name. An entry with the same name is replaced.
* - load: the selected entry into the dialog. What no longer fits is left out, with a message.
* - duplicate, delete (asks first): the selected entry.
* - rename: the selected entry gets the name from the storm area.
* - exportConfig, exportAll: config text for description.ext. exportText: editor text, to share an entry and import it again.
*   All three go into the text field and to the clipboard.
* - import: editor text from the text field, or from the clipboard if the field is empty. One entry or a list of entries.
*
* Arguments:
* 0: Action <STRING>
*
* Return Value:
* Action was done <BOOL>
*
* Example:
* ["save"] call storm_editor_fnc_library
*
* Public: No
*/

params [ ["_action", "", [""]] ];

private _display = findDisplay IDD_EDITOR;
private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
private _library = +(profileNamespace getVariable [LIBRARY_VARIABLE, []]);
private _index = lbCurSel (_display displayCtrl IDC_EDITOR_LIB_LIST);
private _selected = if ( _index < 0 ) then { [] } else { _library param [_index, []] };

private _fnc_store = {
    params ["_library", "_select"];
    profileNamespace setVariable [LIBRARY_VARIABLE, _library];
    saveProfileNamespace;
    [findDisplay IDD_EDITOR, _select] call FUNC(fillLibrary);
};
private _fnc_indexOf = {
    params ["_library", "_name"];
    _library findIf { (_x select 1) == _name }
};
private _fnc_freeName = {
    params ["_library", "_name"];
    private _free = _name;
    private _number = 2;
    while { ([_library, _free] call _fnc_indexOf) isNotEqualTo -1 } do {
        _free = format ["%1_%2", _name, _number];
        _number = _number + 1;
    };
    _free
};
private _fnc_output = {
    params ["_text"];
    (findDisplay IDD_EDITOR displayCtrl IDC_EDITOR_LIB_TEXT) ctrlSetText _text;
    copyToClipboard _text;
    hint LLSTRING(lib_copied);
};

switch ( _action ) do {
    case "save": {
        private _entry = [] call FUNC(toEntry);
        if ( (_entry select 1) isEqualTo "" ) exitWith { hint LLSTRING(lib_noName); false };
        private _existing = [_library, _entry select 1] call _fnc_indexOf;
        if ( _existing isEqualTo -1 ) then { _existing = _library pushBack _entry } else { _library set [_existing, _entry] };
        [_library, _existing] call _fnc_store;
        hint format [LLSTRING(lib_saved), _entry select 1];
        true
    };
    case "load": {
        if ( _selected isEqualTo [] ) exitWith { false };
        ([_selected] call FUNC(fromEntry)) params ["_loaded", "_messages"];
        if ( _loaded ) then {
            [_display] call FUNC(refresh);
            // as any other change of the storm
            if ( (_settings getOrDefault ["live", false]) && { !isNil QGVAR(running) } ) then { ["live"] call FUNC(request) };
        };
        private _lines = if ( _loaded ) then { [format [LLSTRING(lib_loaded), _selected select 1]] } else { [] };
        hint ((_lines + _messages) joinString toString [10]);
        _loaded
    };
    case "duplicate": {
        if ( _selected isEqualTo [] ) exitWith { false };
        private _copy = +_selected;
        _copy set [1, [_library, _selected select 1] call _fnc_freeName];
        [_library, _library pushBack _copy] call _fnc_store;
        true
    };
    case "rename": {
        if ( _selected isEqualTo [] ) exitWith { false };
        private _name = _settings getOrDefault ["name", ""];
        if ( _name isEqualTo "" ) exitWith { hint LLSTRING(lib_noName); false };
        private _existing = [_library, _name] call _fnc_indexOf;
        if ( _existing isNotEqualTo -1 && { _existing isNotEqualTo _index } ) exitWith { hint format [LLSTRING(lib_nameTaken), _name]; false };
        _selected set [1, _name];
        [_library, _index] call _fnc_store;
        true
    };
    case "delete": {
        if ( _selected isEqualTo [] ) exitWith { false };
        // asks first. The answer comes later, so the entry is found again by its name
        [_selected select 1, _fnc_store, _fnc_indexOf] spawn {
            params ["_name", "_fnc_store", "_fnc_indexOf"];
            if !( [format [LLSTRING(lib_deleteAsk), _name], LLSTRING(lib_delete), true, true, findDisplay IDD_EDITOR] call BIS_fnc_guiMessage ) exitWith {};
            private _library = +(profileNamespace getVariable [LIBRARY_VARIABLE, []]);
            private _found = [_library, _name] call _fnc_indexOf;
            if ( _found isEqualTo -1 ) exitWith {};
            _library deleteAt _found;
            [_library, _found - 1] call _fnc_store;
        };
        true
    };
    case "exportConfig": {
        if ( _selected isEqualTo [] ) exitWith { false };
        [[[_selected], _settings getOrDefault ["prefix", "custom_"]] call FUNC(exportConfig)] call _fnc_output;
        true
    };
    case "exportAll": {
        if ( _library isEqualTo [] ) exitWith { false };
        [[_library, _settings getOrDefault ["prefix", "custom_"]] call FUNC(exportConfig)] call _fnc_output;
        true
    };
    case "exportText": {
        if ( _selected isEqualTo [] ) exitWith { false };
        [str _selected] call _fnc_output;
        true
    };
    case "import": {
        private _text = trim ctrlText (_display displayCtrl IDC_EDITOR_LIB_TEXT);
        if ( _text isEqualTo "" ) then { _text = trim copyFromClipboard };
        // parseSimpleArray gives [] for anything it can't read
        if !( _text regexMatch "\[[\s\S]*\]" ) exitWith { hint LLSTRING(load_broken); false };
        private _parsed = parseSimpleArray _text;
        if ( _parsed isEqualTo [] ) exitWith { hint LLSTRING(load_broken); false };
        // one entry starts with its version, a list with an entry
        private _entries = [_parsed, [_parsed]] select ((_parsed param [0, []]) isEqualType 0);
        private _messages = [];
        private _added = 0;
        {
            private _entry = _x;
            if !( _entry isEqualType [] ) then { continue };
            ([_entry, true] call FUNC(fromEntry)) params ["_fits", "_problems", "_clean"];
            _messages append _problems;
            if ( !_fits ) then { continue };
            // only what fits is stored
            private _copy = _clean;
            _copy set [1, [_library, _clean select 1] call _fnc_freeName];
            _library pushBack _copy;
            _added = _added + 1;
        } forEach _entries;
        if ( _added > 0 ) then { [_library, count _library - 1] call _fnc_store };
        hint (([format [LLSTRING(lib_imported), _added]] + _messages) joinString toString [10]);
        _added > 0
    };
    default { false };
}

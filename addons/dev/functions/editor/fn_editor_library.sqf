#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Actions of the library. The entries are in profileNamespace, which is saved after every change. See "Library" in
* extras\design\DESIGN.md.
*
* Notes:
* - new: the base storm of the dialog without changes, under a name that is free.
* - save: the storm of the dialog, under its name. It replaces an entry with the same name, and asks first if the dialog doesn't hold
*   that entry: "entry" in the settings is the name of the one that was loaded or saved last.
* - load: the selected entry into the dialog. What no longer fits is left out, with a message.
* - duplicate, delete (asks first): the selected entry.
* - rename: the selected entry gets the name from the storm area.
* - exportConfig, exportAll: config text for description.ext, without what isn't loaded: a class of a missing mod would be an error
*   when the mission starts. exportText: editor text, to share an entry and import it again. All three go into the text field and to
*   the clipboard.
* - import: editor text from the text field, or from the clipboard if the field is empty or still holds an export. One entry or a list
*   of entries.
*
* Arguments:
* 0: Action <STRING>
*
* Return Value:
* Action was done <BOOL>
*
* Example:
* ["save"] call storm_dev_fnc_editor_library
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
    [findDisplay IDD_EDITOR, _select] call FUNC(editor_fillLibrary);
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
// one entry or a list of entries. Not with regexMatch: it needs forceUnicode for umlauts
private _fnc_isEditorText = {
    params ["_text"];
    private _count = count _text;
    _count > 1 && { (_text select [0, 1]) isEqualTo "[" } && { (_text select [_count - 1, 1]) isEqualTo "]" }
};
private _fnc_save = {
    params ["_entry"];
    private _library = +(profileNamespace getVariable [LIBRARY_VARIABLE, []]);
    private _index = [_library, _entry select 1] call _fnc_indexOf;
    if ( _index isEqualTo -1 ) then { _index = _library pushBack _entry } else { _library set [_index, _entry] };
    [_library, _index] call _fnc_store;
    (uiNamespace getVariable [EDITOR_SETTINGS, createHashMap]) set ["entry", _entry select 1];
    hint format [LLSTRING(editor_lib_saved), _entry select 1];
};
private _fnc_output = {
    params ["_text", ["_messages", []]];
    private _field = findDisplay IDD_EDITOR displayCtrl IDC_EDITOR_LIB_TEXT;
    _field ctrlSetText _text;
    // as the control gives it back, for the import
    _field setVariable [QGVAR(editor_exported), ctrlText _field];
    // without it, umlauts arrive as other characters
    forceUnicode 1;
    copyToClipboard _text;
    hint (([LLSTRING(editor_lib_copied)] + _messages) joinString toString [10]);
};
private _fnc_exportConfig = {
    params ["_entries"];
    private _fitting = [];
    private _messages = [];
    {
        ([_x, true] call FUNC(editor_fromEntry)) params ["_fits", "_problems", "_clean"];
        _messages append _problems;
        if ( _fits ) then { _fitting pushBack _clean };
    } forEach _entries;
    if ( _fitting isEqualTo [] ) exitWith { hint (_messages joinString toString [10]); false };
    [[_fitting, _settings getOrDefault ["prefix", "custom_"]] call FUNC(editor_exportConfig), _messages] call _fnc_output;
    true
};

switch ( _action ) do {
    case "new": {
        _settings set ["name", [_library, "myStorm"] call _fnc_freeName];
        ["base", _settings getOrDefault ["base", ""]] call FUNC(editor_changed);
        [_display] call FUNC(editor_refresh);
        true
    };
    case "save": {
        private _entry = [] call FUNC(editor_toEntry);
        private _name = _entry select 1;
        if ( _name isEqualTo "" ) exitWith { hint LLSTRING(editor_lib_noName); false };
        // another storm with the same name, for example with the one from the start of the editor
        if ( ([_library, _name] call _fnc_indexOf) isNotEqualTo -1 && { (_settings getOrDefault ["entry", ""]) != _name } ) exitWith {
            [_entry, _fnc_save, _fnc_store, _fnc_indexOf] spawn {
                params ["_entry", "_fnc_save", "_fnc_store", "_fnc_indexOf"];
                if ( [format [LLSTRING(editor_lib_replaceAsk), _entry select 1], LLSTRING(editor_lib_save), true, true, findDisplay IDD_EDITOR] call BIS_fnc_guiMessage ) then {
                    [_entry] call _fnc_save;
                };
            };
            true
        };
        [_entry] call _fnc_save;
        true
    };
    case "load": {
        if ( _selected isEqualTo [] ) exitWith { false };
        ([_selected] call FUNC(editor_fromEntry)) params ["_loaded", "_messages"];
        if ( _loaded ) then {
            _settings set ["entry", _selected select 1];
            [_display] call FUNC(editor_refresh);
            // as any other change of the storm
            if ( (_settings getOrDefault ["live", false]) && { !isNil QGVAR(editor_running) } ) then { ["live"] call FUNC(editor_request) };
        };
        private _lines = if ( _loaded ) then { [format [LLSTRING(editor_lib_loaded), _selected select 1]] } else { [] };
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
        if ( _name isEqualTo "" ) exitWith { hint LLSTRING(editor_lib_noName); false };
        private _existing = [_library, _name] call _fnc_indexOf;
        if ( _existing isNotEqualTo -1 && { _existing isNotEqualTo _index } ) exitWith { hint format [LLSTRING(editor_lib_nameTaken), _name]; false };
        if ( (_settings getOrDefault ["entry", ""]) == (_selected select 1) ) then { _settings set ["entry", _name] };
        _selected set [1, _name];
        [_library, _index] call _fnc_store;
        true
    };
    case "delete": {
        if ( _selected isEqualTo [] ) exitWith { false };
        // asks first. The answer comes later, so the entry is found again by its name
        [_selected select 1, _fnc_store, _fnc_indexOf] spawn {
            params ["_name", "_fnc_store", "_fnc_indexOf"];
            if !( [format [LLSTRING(editor_lib_deleteAsk), _name], LLSTRING(editor_lib_delete), true, true, findDisplay IDD_EDITOR] call BIS_fnc_guiMessage ) exitWith {};
            private _library = +(profileNamespace getVariable [LIBRARY_VARIABLE, []]);
            private _found = [_library, _name] call _fnc_indexOf;
            if ( _found isEqualTo -1 ) exitWith {};
            _library deleteAt _found;
            [_library, _found - 1] call _fnc_store;
            private _settings = uiNamespace getVariable [EDITOR_SETTINGS, createHashMap];
            if ( (_settings getOrDefault ["entry", ""]) == _name ) then { _settings set ["entry", ""] };
        };
        true
    };
    case "exportConfig": {
        if ( _selected isEqualTo [] ) exitWith { false };
        [[_selected]] call _fnc_exportConfig
    };
    case "exportAll": {
        if ( _library isEqualTo [] ) exitWith { false };
        [_library] call _fnc_exportConfig
    };
    case "exportText": {
        if ( _selected isEqualTo [] ) exitWith { false };
        [str _selected] call _fnc_output;
        true
    };
    case "import": {
        private _field = _display displayCtrl IDC_EDITOR_LIB_TEXT;
        private _text = trim ctrlText _field;
        // the last export is still in the field, but there is another editor text in the clipboard
        if ( _text isEqualTo "" || { ctrlText _field isEqualTo (_field getVariable [QGVAR(editor_exported), ""]) } ) then {
            forceUnicode 1;
            private _clipboard = copyFromClipboard;
            _clipboard = trim _clipboard;
            if ( _text isEqualTo "" || { [_clipboard] call _fnc_isEditorText } ) then { _text = _clipboard };
        };
        // parseSimpleArray gives [] for anything it can't read
        if !( [_text] call _fnc_isEditorText ) exitWith { hint LLSTRING(editor_load_broken); false };
        private _parsed = parseSimpleArray _text;
        if ( _parsed isEqualTo [] ) exitWith { hint LLSTRING(editor_load_broken); false };
        // one entry starts with its version, a list with an entry
        private _entries = [_parsed, [_parsed]] select ((_parsed param [0, []]) isEqualType 0);
        private _messages = [];
        private _added = 0;
        {
            if ( isNil "_x" || { !(_x isEqualType []) } ) then { _messages pushBack LLSTRING(editor_load_broken); continue };
            ([_x, true] call FUNC(editor_fromEntry)) params ["_fits", "_problems", "_clean"];
            _messages append _problems;
            if ( !_fits ) then { continue };
            // only what fits is stored
            private _copy = _clean;
            _copy set [1, [_library, _clean select 1] call _fnc_freeName];
            _library pushBack _copy;
            _added = _added + 1;
        } forEach _entries;
        if ( _added > 0 ) then { [_library, count _library - 1] call _fnc_store };
        hint (([format [LLSTRING(editor_lib_imported), _added]] + _messages) joinString toString [10]);
        _added > 0
    };
    default { false };
}

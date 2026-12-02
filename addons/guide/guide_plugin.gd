@tool
extends EditorPlugin

const GuideDock = preload("res://addons/guide/guide_dock.gd")

var dock: GuideDock
var code_edit: CodeEdit


func _enter_tree() -> void:
	dock = GuideDock.new()
	dock.name = "Guide"
	# shortcut: add_control_to_dock is deprecated in Godot 4.6+ but still works; switch to add_dock(EditorDock) if it gets removed.
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)
	var se := EditorInterface.get_script_editor()
	se.editor_script_changed.connect(_on_script_changed)
	_on_script_changed(se.get_current_script())


func _exit_tree() -> void:
	EditorInterface.get_script_editor().editor_script_changed.disconnect(_on_script_changed)
	_unhook()
	remove_control_from_docks(dock)
	dock.queue_free()


func _on_script_changed(script: Script) -> void:
	_unhook()
	var editor := EditorInterface.get_script_editor().get_current_editor()
	if editor:
		code_edit = editor.get_base_editor() as CodeEdit
	if code_edit:
		code_edit.text_changed.connect(dock.on_text_changed)
	dock.watch(script, code_edit)


func _unhook() -> void:
	if is_instance_valid(code_edit) and code_edit.text_changed.is_connected(dock.on_text_changed):
		code_edit.text_changed.disconnect(dock.on_text_changed)
	code_edit = null

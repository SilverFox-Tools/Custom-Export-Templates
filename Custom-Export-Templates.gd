@tool
extends EditorPlugin

const DIRECTORY_SETTING := "addons/custom_export_templates/directory"
const MANAGED_SETTING := "addons/custom_export_templates/managed_values"
const EXPORT_CONFIG_PATH := "res://export.cfg"

var _panel: VBoxContainer
var _path_edit: LineEdit
var _status_label: Label
var _file_dialog: FileDialog


func _enter_tree() -> void:
	_build_panel()
	var saved_directory: Variant = EditorInterface.get_editor_settings().get_setting(DIRECTORY_SETTING)
	if saved_directory is String:
		_path_edit.text = saved_directory
	add_control_to_bottom_panel(_panel, "Export Templates")


func _exit_tree() -> void:
	remove_control_from_bottom_panel(_panel)
	_panel.queue_free()
	_file_dialog.queue_free()


func _build_panel() -> void:
	_panel = VBoxContainer.new()
	_panel.name = "CustomExportTemplates"
	_panel.custom_minimum_size = Vector2(420, 100)

	var description := Label.new()
	description.text = (
		"选择包含 Godot 导出模板的文件夹，然后自动匹配并应用到项目导出预设。"
		+ "\nSelect a folder containing Godot export templates, then map them to project export presets."
	)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(description)

	var path_row := HBoxContainer.new()
	_panel.add_child(path_row)

	_path_edit = LineEdit.new()
	_path_edit.placeholder_text = "模板文件夹路径 / Template folder path"
	_path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	path_row.add_child(_path_edit)

	var browse_button := Button.new()
	browse_button.text = "浏览… / Browse..."
	browse_button.pressed.connect(_open_directory_dialog)
	path_row.add_child(browse_button)

	var apply_button := Button.new()
	apply_button.text = "应用到导出预设 / Apply to Export Presets"
	apply_button.pressed.connect(_apply_templates)
	_panel.add_child(apply_button)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel.add_child(_status_label)

	_file_dialog = FileDialog.new()
	_file_dialog.title = "选择导出模板文件夹 / Select Export Template Folder"
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_file_dialog.dir_selected.connect(_on_directory_selected)
	EditorInterface.get_base_control().add_child(_file_dialog)


func _open_directory_dialog() -> void:
	if not _path_edit.text.strip_edges().is_empty():
		_file_dialog.current_dir = _to_absolute_path(_path_edit.text.strip_edges())
	_file_dialog.popup_centered_ratio()


func _on_directory_selected(path: String) -> void:
	_path_edit.text = path


func _apply_templates() -> void:
	var selected_path := _path_edit.text.strip_edges()
	if selected_path.is_empty():
		_show_error("请先选择模板文件夹。 / Select a template folder first.")
		return

	var absolute_directory := _to_absolute_path(selected_path)
	if not DirAccess.dir_exists_absolute(absolute_directory):
		_show_error("模板文件夹不存在：%s" % absolute_directory)
		return

	var template_directory := _resolve_template_directory(absolute_directory)
	var export_config := ConfigFile.new()
	var load_error := export_config.load(EXPORT_CONFIG_PATH)
	if load_error != OK:
		_show_error(
			"无法读取 res://export.cfg（错误 %d）。请先在项目中创建导出预设。"
			% load_error
		)
		return

	var editor_settings := EditorInterface.get_editor_settings()
	var all_managed_values: Dictionary = {}
	var stored_managed_values: Variant = editor_settings.get_setting(MANAGED_SETTING)
	if stored_managed_values is Dictionary:
		all_managed_values = stored_managed_values
	var project_path := ProjectSettings.globalize_path("res://").simplify_path()
	var previous_values: Dictionary = all_managed_values.get(project_path, {})
	var next_values: Dictionary = {}
	var changed := false

	for section_variant in previous_values:
		var section := str(section_variant)
		var section_values: Dictionary = previous_values[section]
		for option_variant in section_values:
			var option := str(option_variant)
			var previous_path := str(section_values[option])
			if (
				export_config.has_section_key(section, option)
				and str(export_config.get_value(section, option)) == previous_path
			):
				export_config.erase_section_key(section, option)
				changed = true

	var applied_count := 0
	var conflict_count := 0
	for section in export_config.get_sections():
		if not section.begins_with("preset."):
			continue

		var platform := str(export_config.get_value(section, "platform", ""))
		var architecture := str(
			export_config.get_value(section, "binary_format/architecture", "x86_64")
		)
		var expected_files := _get_expected_template_files(platform, architecture)
		if expected_files.is_empty():
			continue

		var section_values: Dictionary = {}
		for mode in ["debug", "release"]:
			var filename: String = expected_files.get(mode, "")
			if filename.is_empty():
				continue
			var template_path := template_directory.path_join(filename)
			if not FileAccess.file_exists(template_path):
				continue

			var option := "custom_template/%s" % mode
			var current_value: Variant = export_config.get_value(section, option, "")
			var previous_path := str(previous_values.get(section, {}).get(option, ""))
			if not str(current_value).is_empty() and str(current_value) != previous_path:
				conflict_count += 1
				continue

			export_config.set_value(section, option, template_path)
			section_values[option] = template_path
			applied_count += 1
			changed = true

		if not section_values.is_empty():
			next_values[section] = section_values

	if changed:
		var save_error := export_config.save(EXPORT_CONFIG_PATH)
		if save_error != OK:
			_show_error("无法保存 res://export.cfg（错误 %d）。" % save_error)
			return

	editor_settings.set_setting(DIRECTORY_SETTING, absolute_directory)
	all_managed_values[project_path] = next_values
	editor_settings.set_setting(MANAGED_SETTING, all_managed_values)
	_path_edit.text = absolute_directory
	_status_label.text = (
		"已应用 %d 个模板路径。%s\nApplied %d template path(s).%s"
		% [
			applied_count,
			"跳过 %d 个已有自定义路径。" % conflict_count if conflict_count > 0 else "",
			applied_count,
			" Skipped %d existing custom path(s)." % conflict_count
			if conflict_count > 0
			else "",
		]
	)
	if applied_count == 0:
		_status_label.text += (
			"\n未找到与导出预设匹配的模板文件。请检查 Godot 版本目录及模板文件名。"
			+ "\nNo matching templates found. Check the Godot version folder and template filenames."
		)


func _get_expected_template_files(platform: String, architecture: String) -> Dictionary:
	var normalized_platform := platform.to_lower()
	var safe_architecture := architecture.strip_edges().to_lower()
	if safe_architecture.is_empty():
		safe_architecture = "x86_64"

	if normalized_platform.contains("windows"):
		return {
			"debug": "windows_debug_%s.exe" % safe_architecture,
			"release": "windows_release_%s.exe" % safe_architecture,
		}
	if normalized_platform.contains("linux"):
		return {
			"debug": "linux_debug.%s" % safe_architecture,
			"release": "linux_release.%s" % safe_architecture,
		}
	if normalized_platform.contains("android"):
		return {"debug": "android_debug.apk", "release": "android_release.apk"}
	if normalized_platform.contains("web"):
		return {"debug": "web_debug.zip", "release": "web_release.zip"}
	if normalized_platform.contains("macos") or normalized_platform.contains("mac os"):
		return {"debug": "macos.zip", "release": "macos.zip"}
	if normalized_platform.contains("ios"):
		return {"debug": "ios.zip", "release": "ios.zip"}
	return {}


func _resolve_template_directory(directory: String) -> String:
	var version_info := Engine.get_version_info()
	var version_directory := "%d.%d.%d.%s" % [
		int(version_info.get("major", 0)),
		int(version_info.get("minor", 0)),
		int(version_info.get("patch", 0)),
		str(version_info.get("status", "stable")),
	]
	var nested_directory := directory.path_join(version_directory)
	if (
		DirAccess.dir_exists_absolute(nested_directory)
		and _contains_supported_template(nested_directory)
	):
		return nested_directory
	return directory


func _contains_supported_template(directory: String) -> bool:
	var template_files := [
		"android_debug.apk",
		"android_release.apk",
		"web_debug.zip",
		"web_release.zip",
		"macos.zip",
		"ios.zip",
	]
	for architecture in ["x86_32", "x86_64", "arm32", "arm64"]:
		template_files.append("windows_debug_%s.exe" % architecture)
		template_files.append("windows_release_%s.exe" % architecture)
		template_files.append("linux_debug.%s" % architecture)
		template_files.append("linux_release.%s" % architecture)
	for filename in template_files:
		if FileAccess.file_exists(directory.path_join(filename)):
			return true
	return false


func _to_absolute_path(path: String) -> String:
	if path.begins_with("res://") or path.begins_with("user://"):
		return ProjectSettings.globalize_path(path)
	return path.simplify_path()


func _show_error(message: String) -> void:
	_status_label.text = message
	push_error(message)

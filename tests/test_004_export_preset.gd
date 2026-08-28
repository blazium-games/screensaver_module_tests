extends AutoworkTest

func test_export_presets_cover_scr_and_zip() -> void:
	assert_true(FileAccess.file_exists("res://export_presets.cfg"), "Missing export_presets.cfg")
	var text := FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_true(text.contains("name=\"Windows Screensaver\""), "Missing Windows Screensaver preset")
	assert_true(text.contains("name=\"Windows Screensaver Zip\""), "Missing Windows Screensaver Zip preset")
	assert_true(text.contains("name=\"Windows Desktop Pack\""), "Missing Windows Desktop Pack fallback preset")
	assert_true(text.contains("platform=\"Windows Screensaver\""), "Preset platform must be Windows Screensaver")
	assert_true(text.contains("export/screensaver_module_tests.scr"), "Missing .scr export path")
	assert_true(text.contains("export/screensaver_module_tests.zip"), "Missing .zip export path")
	assert_true(text.contains("res://examples/configure.tscn"))
	assert_true(text.contains("res://examples/unlock.tscn"))
	assert_true(text.contains("res://examples/change_password.tscn"))
	assert_true(text.contains("screensaver/quit_on_mouse_move_threshold"), "Preset must pack mouse-move threshold")
	assert_false(text.contains("../" + "blazium"), "Export presets must not hardcode a sibling engine path")

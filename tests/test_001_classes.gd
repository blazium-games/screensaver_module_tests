extends AutoworkTest

const SETTING_KEYS := [
	"blazium/screensaver/enabled",
	"blazium/screensaver/configure_scene",
	"blazium/screensaver/unlock_scene",
	"blazium/screensaver/change_password_scene",
	"blazium/screensaver/password_enabled",
	"blazium/screensaver/lock_workstation_on_exit",
	"blazium/screensaver/quit_on_input",
	"blazium/screensaver/quit_on_mouse_move_threshold",
	"blazium/screensaver/cover_all_screens",
	"blazium/screensaver/cover_mode",
	"blazium/screensaver/screen",
]

const EXAMPLE_SCENES := [
	"res://examples/main.tscn",
	"res://examples/configure.tscn",
	"res://examples/unlock.tscn",
	"res://examples/change_password.tscn",
]

func test_runtime_classes_exist() -> void:
	assert_true(ClassDB.class_exists("Screensaver"), "Build Blazium with the screensaver module enabled")
	assert_true(ClassDB.class_exists("Autowork"))
	assert_true(ClassDB.class_exists("EditorExportPlatformWindowsScreensaver"))

func test_screensaver_singleton() -> void:
	assert_true(Engine.has_singleton("Screensaver"))
	assert_not_null(Screensaver)
	assert_eq(Screensaver.get_mode(), Screensaver.MODE_DISABLED)

func test_screensaver_project_settings_exist() -> void:
	for key in SETTING_KEYS:
		assert_true(ProjectSettings.has_setting(key), "Missing %s" % key)

func test_does_not_steal_script_flag() -> void:
	# Autowork itself is launched with -s / --script. Screensaver must leave that switch alone.
	assert_eq(Screensaver.get_mode(), Screensaver.MODE_DISABLED)
	assert_false(Screensaver.is_preview())

func test_example_scenes_exist() -> void:
	for path in EXAMPLE_SCENES:
		assert_true(ResourceLoader.exists(path), "Missing %s" % path)

extends AutoworkTest

const EXAMPLE_SCENES := [
	"res://examples/main.tscn",
	"res://examples/configure.tscn",
	"res://examples/unlock.tscn",
	"res://examples/change_password.tscn",
]

func test_example_scenes_instantiate() -> void:
	for path in EXAMPLE_SCENES:
		var packed: PackedScene = load(path)
		assert_not_null(packed, "Failed to load %s" % path)
		var inst := packed.instantiate()
		assert_not_null(inst, "Failed to instantiate %s" % path)
		inst.free()

func test_set_password_enabled_method_exists() -> void:
	assert_true(Screensaver.has_method("set_password_enabled"))
	assert_true(Screensaver.has_method("is_password_enabled"))

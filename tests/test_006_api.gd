extends AutoworkTest

func test_setting_values() -> void:
	assert_true(bool(ProjectSettings.get_setting("blazium/screensaver/enabled")))
	assert_eq(str(ProjectSettings.get_setting("blazium/screensaver/cover_mode")), "virtual")
	assert_eq(int(ProjectSettings.get_setting("blazium/screensaver/screen")), -1)
	assert_false(bool(ProjectSettings.get_setting("blazium/screensaver/password_enabled")))
	assert_false(bool(ProjectSettings.get_setting("blazium/screensaver/lock_workstation_on_exit")))

func test_mode_enum() -> void:
	assert_eq(Screensaver.MODE_DISABLED, 0)
	assert_true(Screensaver.MODE_RUN != Screensaver.MODE_DISABLED)
	assert_true(Screensaver.MODE_PREVIEW != Screensaver.MODE_RUN)
	assert_true(Screensaver.MODE_CONFIGURE != Screensaver.MODE_PREVIEW)
	assert_true(Screensaver.MODE_CHANGE_PASSWORD != Screensaver.MODE_CONFIGURE)

func test_disabled_runtime_state() -> void:
	# Autowork launches with --script. Screensaver must stay disabled and not quit the runner.
	assert_eq(Screensaver.get_mode(), Screensaver.MODE_DISABLED)
	assert_false(Screensaver.is_preview())
	assert_true(Screensaver.has_method("request_exit"))
	assert_true(Screensaver.has_signal("unlock_succeeded"))
	assert_true(Screensaver.has_signal("unlock_failed"))

func test_unlock_scene_emits_verify_signals() -> void:
	if Screensaver.has_password():
		Screensaver.clear_password("module-tests-secret")
	assert_eq(Screensaver.set_password("", "module-tests-secret"), OK)

	var ok := [0]
	var fail := [0]
	var on_ok := func(): ok[0] += 1
	var on_fail := func(): fail[0] += 1
	Screensaver.unlock_succeeded.connect(on_ok)
	Screensaver.unlock_failed.connect(on_fail)

	var packed: PackedScene = load("res://examples/unlock.tscn")
	assert_not_null(packed, "Failed to load res://examples/unlock.tscn")
	var inst := packed.instantiate()
	assert_not_null(inst, "Failed to instantiate unlock scene")
	# Do not add to the tree: _ready connects unlock_succeeded to request_exit.
	var password: LineEdit = inst.get_node("Panel/VBox/Password")
	password.text = "wrong"
	inst._on_unlock_pressed()
	assert_eq(fail[0], 1)
	password.text = "module-tests-secret"
	inst._on_unlock_pressed()
	assert_eq(ok[0], 1)
	inst.free()

	Screensaver.unlock_succeeded.disconnect(on_ok)
	Screensaver.unlock_failed.disconnect(on_fail)
	assert_eq(Screensaver.clear_password("module-tests-secret"), OK)

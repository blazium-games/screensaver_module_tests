extends AutoworkTest

var _changed := 0

func _before_each() -> void:
	_changed = 0
	if Screensaver.has_password():
		# Best-effort cleanup if a previous run left a hash.
		Screensaver.clear_password("module-tests-secret")
		Screensaver.clear_password("module-tests-next")

func _after_each() -> void:
	if Screensaver.has_password():
		Screensaver.clear_password("module-tests-secret")
		Screensaver.clear_password("module-tests-next")

func test_set_verify_clear_password() -> void:
	Screensaver.password_changed.connect(_on_password_changed)
	assert_false(Screensaver.has_password())
	assert_eq(Screensaver.set_password("", "module-tests-secret"), OK)
	assert_true(Screensaver.has_password())
	assert_true(Screensaver.verify_password("module-tests-secret"))
	assert_false(Screensaver.verify_password("wrong"))
	assert_eq(Screensaver.set_password("wrong", "module-tests-next"), ERR_INVALID_PARAMETER)
	assert_eq(Screensaver.set_password("module-tests-secret", "module-tests-next"), OK)
	assert_true(Screensaver.verify_password("module-tests-next"))
	assert_eq(Screensaver.clear_password("wrong"), ERR_INVALID_PARAMETER)
	assert_eq(Screensaver.clear_password("module-tests-next"), OK)
	assert_false(Screensaver.has_password())
	assert_gt(_changed, 0)
	Screensaver.password_changed.disconnect(_on_password_changed)

func test_set_password_enabled_persists() -> void:
	assert_true(Screensaver.has_method("set_password_enabled"))
	var prev: bool = Screensaver.is_password_enabled()
	Screensaver.set_password_enabled(true)
	assert_true(Screensaver.is_password_enabled())
	Screensaver.set_password_enabled(false)
	assert_false(Screensaver.is_password_enabled())
	Screensaver.set_password_enabled(prev)

func _on_password_changed() -> void:
	_changed += 1

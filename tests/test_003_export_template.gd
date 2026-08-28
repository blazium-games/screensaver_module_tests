extends AutoworkTest

func test_screensaver_template_present() -> void:
	var template := OS.get_environment("BLAZIUM_TEMPLATE")
	if template.is_empty():
		pending("Set BLAZIUM_TEMPLATE to the flavored screensaver export template")
		return
	assert_file_exists(template)

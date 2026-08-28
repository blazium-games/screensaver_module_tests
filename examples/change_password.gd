extends Control

func _on_save_pressed() -> void:
	var current: String = $Panel/VBox/Current.text
	var next: String = $Panel/VBox/New.text
	var confirm: String = $Panel/VBox/Confirm.text
	if next != confirm:
		$Panel/VBox/Status.text = "New passwords do not match"
		return
	if Screensaver.set_password(current, next) != OK:
		$Panel/VBox/Status.text = "Current password is incorrect"
		return
	Screensaver.request_exit()

func _on_cancel_pressed() -> void:
	Screensaver.request_exit()

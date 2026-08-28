extends Control

func _ready() -> void:
	$Panel/VBox/PasswordProtect.button_pressed = Screensaver.is_password_enabled()

func _on_password_protect_toggled(pressed: bool) -> void:
	Screensaver.set_password_enabled(pressed)

func _on_change_password_pressed() -> void:
	get_tree().change_scene_to_file("res://examples/change_password.tscn")

func _on_ok_pressed() -> void:
	Screensaver.request_exit()

extends Control

func _on_unlock_pressed() -> void:
	if Screensaver.verify_password($Panel/VBox/Password.text):
		Screensaver.emit_signal("unlock_succeeded")
	else:
		Screensaver.emit_signal("unlock_failed")

func _ready() -> void:
	Screensaver.unlock_failed.connect(func(): $Panel/VBox/Status.text = "Incorrect password")
	Screensaver.unlock_succeeded.connect(func(): Screensaver.request_exit())

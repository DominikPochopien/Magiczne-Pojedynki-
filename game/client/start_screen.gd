extends Control
## Ekran startowy z etapu P01: sprawdza, czy gra działa w przeglądarce telefonu.
## Po dotknięciu przycisku pokazuje FPS i rozdzielczość okna.

@onready var _start_button: Button = %StartButton
@onready var _info_label: Label = %InfoLabel


func _ready() -> void:
	_info_label.visible = false
	_start_button.pressed.connect(_on_start_pressed)
	set_process(false)


func _on_start_pressed() -> void:
	_start_button.visible = false
	_info_label.visible = true
	set_process(true)


func _process(_delta: float) -> void:
	var window_size := DisplayServer.window_get_size()
	var view_size := get_viewport_rect().size
	_info_label.text = "FPS: %d\nOkno: %d x %d\nWidok gry: %d x %d" % [
		Engine.get_frames_per_second(),
		window_size.x, window_size.y,
		int(view_size.x), int(view_size.y),
	]

extends GutTest
## Sprawdza ustawienia projektu z etapu P01 i to, że scena startowa się wczytuje.


func test_window_is_1280x720() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 1280)
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 720)


func test_stretch_is_canvas_items_expand() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "canvas_items")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/aspect"), "expand")


func test_renderer_is_compatibility() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method"), "gl_compatibility")


func test_start_screen_has_start_button() -> void:
	var scene: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	assert_not_null(scene, "Scena startowa powinna się wczytać")
	var screen: Control = scene.instantiate()
	add_child_autofree(screen)
	var button: Button = screen.get_node("%StartButton")
	assert_eq(button.text, "Dotknij, aby zacząć")
	button.pressed.emit()
	assert_true(screen.get_node("%InfoLabel").visible, "Po kliknięciu widać FPS i rozdzielczość")

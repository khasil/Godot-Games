extends Control

@onready var buttonStart= $Background/GridContainer/ButtonStart
@onready var buttonControls = $Background/GridContainer/ButtonControls
@onready var buttonQuit = $Background/GridContainer/ButtonQuit

# rutas de las escenas, ajusta si tus archivos estan en otra carpeta
const GAME_SCENE = "res://scenes/game.tscn"
const CONTROLS_SCENE = "res://scenes/controls.tscn"

func _ready() -> void:
	MusicManager.play_menu_music() # para que suene la musica
	buttonStart.pressed.connect(_on_btn_start_pressed) #conectar acciones
	buttonControls.pressed.connect(_on_btn_controls_pressed)
	buttonQuit.pressed.connect(_on_btn_quit_pressed) #para cerrar le juego

func _on_btn_start_pressed():
	MusicManager.fade_out(3.0)  
	get_tree().change_scene_to_file(GAME_SCENE)  # carga la escena del juego

func _on_btn_controls_pressed():
	get_tree().change_scene_to_file(CONTROLS_SCENE)  # muestra los controles

func _on_btn_quit_pressed():
	get_tree().quit()  # cierra el juego

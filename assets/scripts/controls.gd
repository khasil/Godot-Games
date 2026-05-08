extends Control
const main_menu_scene = "res://scenes/main_menu.tscn" #referencia el menu principal
@onready var back = $BackgroundControls/MarginContainer/Back #referencia al boton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	MusicManager.play_menu_music() #continua la musica


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(main_menu_scene)

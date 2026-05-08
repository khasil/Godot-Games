extends Node
@onready var music_player = $MusicPlayer   #hare un singleton para la musica

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func play_menu_music():
	if not music_player.playing:  # si ya suena no la reinicia
		music_player.play()

func stop():  #detiene la musica
	music_player.stop()

func fade_out(duration = 3.0):
	var tween = create_tween() # baja el volumen y detiene — corre en paralelo sin bloquear nada
	tween.tween_property(music_player, "volume_db", -20.0, duration)
	tween.tween_callback(music_player.stop)

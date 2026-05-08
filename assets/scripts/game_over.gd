extends Control
@onready var score = $Panel/Score
@onready var highScore = $Panel/HighScore

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_re_try_button_pressed() -> void:
	get_tree().reload_current_scene() #Recargar la escena 

func set_score(value):
	score.text="Score: "+ str(value)

func set_highscore(value):
	highScore.text= "High Score: "+ str(value)

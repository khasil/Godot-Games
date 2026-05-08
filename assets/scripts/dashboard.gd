extends Control
@onready var score_label = $Score 
@onready var hearts = [
	$HBoxContainer/Heart1,
	$HBoxContainer/Heart2,
	$HBoxContainer/Heart3
]  #referencia a las vidas o "corazones" del jugador

func _set_score(new_score):
	if score_label:  # verificamos que el nodo existe antes de asignar
		score_label.text = "Score: " + str(new_score)  #cambiamos la propiedad text para mostrar el puntaje

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _set_lives(lives_remaining: int):
	for i in range(hearts.size()):
		if i < lives_remaining:  #le daremos el color normal cuando pierda una vida
			hearts[i].modulate = Color(1.0, 1.0, 1.0, 1.0)  #color a full
		else:
			hearts[i].modulate = Color(0.4, 0.4, 0.4, 0.5) 			# Vida perdida → gris oscuro semitransparente

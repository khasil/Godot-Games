class_name LifePickup extends Area2D
@export var rapidez = 350.0  # velocidad a la que baja el power-up por pantalla

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _physics_process(delta):
	global_position.y += rapidez * delta  # mueve el power-up hacia abajo cada frame

func _on_body_entered(body):
	if body is Player:     # verifica que quien lo toca es el jugador
		body.gain_life()   # llama la funcion del jugador para sumar una vida
		queue_free()       # elimina el power-up al ser recogido

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()           # elimina el power-up si sale de pantalla sin ser recogido

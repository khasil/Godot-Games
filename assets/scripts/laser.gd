extends Area2D
@export var rapidez =600
@export var damage =1 #daño del laser
@export var direction = -1  # -1 sube (jugador), 1 baja (enemigo)

func _physics_process(delta):
	global_position.y += direction * rapidez * delta #Solo nos intereza la posicion de Y del laser


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()  # para borrar el laser cuando sale de la pantalla 


func _on_area_entered(area):
	if area is Enemy and direction == -1: #verifica si la clase del enemigo es la que se comprueba
		area.take_damage(damage)
		queue_free() #y elimina el nodo del laser

func _on_body_entered(body):
	if body is Player and direction == 1:  # solo el laser enemigo daña al jugador
		body._die()
		queue_free()

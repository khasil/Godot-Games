class_name Enemy extends Area2D
signal killed (points)# señal que nos ayudara para saber cuando muere un enemigo para hacer el puntaje y se envia el puntaje 
signal hit #señal para cuando recibe un golpe emita un sonido
signal laser_shot(laser_scene, location) 
@export var rapidez = 200  #variable para editar la velocidad del enemigo
@export var hp =  2 # definir la vida de los enemigos ( cuantos disparos necesitan para destruirlos)
@export var points = 100
@export var fire_rate =2.0 #cada cuantos segundos disparas
@onready var boquilla = $Boquilla
@export var can_shoot: = true #para desactivar los enemigos que no disparen
@export var zigzag := false        # activa el zigzag, false por defecto
@export var amplitud = 80.0        # ancho del zigzag en píxeles
@export var frecuencia = 2.0       # velocidad de oscilación 
var laser_scene = preload("res://scenes/laser.tscn") #precargar la escena del laser
var tiempo := 0.0  #variable auxiliar para el enemigo zigzag
var posicion_x_inicial := -1.0     # -1 = aun no inicializado

func _physics_process(delta) :
	global_position.y += rapidez *delta
	if zigzag:                                          # en caso de ser el enemigo que hace zigzag
		if posicion_x_inicial < 0:
			posicion_x_inicial = global_position.x      # captura X al primer frame
		tiempo += delta
		global_position.x = posicion_x_inicial + sin(tiempo * frecuencia) * amplitud #oscila en funcion seno

func _die():  #funcion para la muerte del enemigo
	queue_free() #Eliminar el nodo de Enemy
	
func take_damage(amount):  #funcion que evalua el daño y resta el valor de la vida de los enemigos
	hp -= amount  
	if hp <= 0:  # si la vida es igual o menor a 0
		killed.emit(points) #enviar los puntos al destruir al enemigo
		_die()  #se Elimina el nodo enemigo
	else:
		hit.emit()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if can_shoot:
		_start_shooting() 

func _start_shooting():  #funcion para que los enemigos disparen
	while is_inside_tree():  #mientras este en la escena                           
		await get_tree().create_timer(fire_rate).timeout #dispare a la tasa dada
		if is_inside_tree() and can_shoot:
			shoot() #dispara

func shoot(): #funcion para disparar desde la boquilla
	laser_shot.emit(laser_scene, boquilla.global_position) 

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body):  #comprobar si el jugador colisiona con un enemigo
	if  body is Player: #si es jugador
		body._die() #muere
		_die()


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free() #Eliminamos el nodo del enemigo cuando sale de la vista del jugador

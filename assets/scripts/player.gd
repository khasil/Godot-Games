class_name Player extends CharacterBody2D
@export var rate_of_fire := 0.25 #velocidad de disparo  
@export var rapidez=300
@onready var boquilla = $Boquilla   #referencia al nodo Boquilla
@export var lives := 3                 # vidas iniciales
@export var invincibility_time := 2.0  # segundos de parpadeo
signal laser_shot (laser_scene,location) #señal que nos servira para el laser
signal killed #para saber en que momento muere el jugador
signal life_lost(lives_remaining)      # avisa cuantas vidas quedan
signal life_gained  # señal exclusiva para cuando gana una vida
var laser_scene = preload("res://scenes/laser.tscn") #precargar la escena del laser para disparar
var shoot_cooldown := false #variable que nos sirve para controlar el disparo
var is_invincible := false             #flag de invencibilidad

func _physics_process(delta):   
	var direccion = Vector2(Input.get_axis("move_left",
	"move_right"),	Input.get_axis("move_up","move_down"))  #Funcion para darnos la direccion del movimiento
	#aumenta o disminuye en funcion de la direccion del jugador
	velocity= direccion * rapidez #propiedad del vector en pixels por segundo que haremos mover en funcion del valor de rapidez
	move_and_slide() #mueve el cuerpo en funcion de la velocity
	global_position=global_position.clamp(Vector2.ZERO, get_viewport_rect().size) #queda dentro de la ventana para que el jugador no salga de los limites

func _process(delta):   # se ejecuta en cada fotograma
	if Input.is_action_pressed("shoot"):
		if !shoot_cooldown:
			shoot_cooldown = true
			shoot()  # verifica si se presiono la tecla de disparo y entra a la funcion 	
			await get_tree().create_timer(rate_of_fire).timeout #espera en segundos para cambiar el valor de la variable
			shoot_cooldown = false  #se actualiza el valor, todo para crear una "corrutina" para disparar continuamente
			
		
		
	

func shoot():  #funcion para disparar cuando se presiona la tecla space
	laser_shot.emit(laser_scene,boquilla.global_position)

func _die():
	if is_invincible:
		return
	lives -= 1
	if lives <= 0:
		life_lost.emit(0) #avisa que quedan 0 vidas
		killed.emit()  #emite la señal al morir
		queue_free() #Elimina el nodo del Player
	else:
		life_lost.emit(lives)
		_start_invincibility()


func _start_invincibility():  #funcion que hace intangible al jugador
	is_invincible = true  #es invencible
	var tween = create_tween()  #parpadea 8 veces antes de aparecer
	tween.set_loops(8)  #8 ciclos
	tween.tween_property(self, "modulate:a", 0.15, 0.12) #propiedadesgraficas
	tween.tween_property(self, "modulate:a", 1.0,  0.12)
	await get_tree().create_timer(invincibility_time).timeout # ascaba el tiempo y quita la invencibilidad
	is_invincible = false
	modulate.a = 1.0                   # asegura que quede completamente visible
	
func gain_life(): #para que gane vidas
	if lives >= 3:
		return              # ya tiene el maximo de vidas, no hace nada xd porque pa que
	lives += 1              # suma una vida
	life_gained.emit()      # avisa que gano una vida
	life_lost.emit(lives)   # avisa al dashboard para mostrar el corazon ganado

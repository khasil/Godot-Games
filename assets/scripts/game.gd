extends Node2D
@onready var player_position_spawn = $SpawnPlayerPosition #referencia al punto de spawn del jugador al iniciar
@onready var conteiner_laser= $ContainerLaser #nodo contenedor donde se instancia el laser para dar mas orden al proyecto
@export var enemy_scenes : Array[PackedScene] = []  #para gestionar mejor los enemigos ( escenas de diferentes tipos de enemigos heredados) se cambia en el inspector para elegir los tipos de enemigos
@onready var timer = $EnemySpawnTi  #referencia para el temporizador del spawn de enemigos
@onready var enemy_container =$EnemyContainer   
@onready var dashboard =$UI/Dashboard   #referencia al dashboard de la puntuacion
@onready var gameOver = $UI/GameOver  #referencia a la pantalla de gameover
@onready var parallaxbg =  $ParallaxBackground #referencia para usar el efecto parallax en el fondo
@onready var laser_sound = $SoundsEffects/Laser_sound  #referencia a los sonidos
@onready var hit_sound= $SoundsEffects/Hit_sound
@onready var explo_sound = $SoundsEffects/Explo_sound
@onready var mainThemeMusic = $SoundsEffects/MainMusicTheme  #tema principal
@onready var life_pickup_timer = $LifePickupTimer
@onready var powerup = $SoundsEffects/powerup
@export var life_pickup_scene: PackedScene          # asignar life_pickup.tscn en el Inspector
var player = null
var score :=0
var highScore
var scroll_speed = 100

func _ready():
	var save_file = FileAccess.open("user://save.data",FileAccess.READ) #lee el archivo para buscar la puntuacion alta
	if save_file != null:
		highScore = save_file.get_32() #si existe leemos la variable para el puntaje alto.
	else: 
		highScore=0 
		save_game()
	mainThemeMusic.volume_db =-40 #volumen en db's de la musica
	mainThemeMusic.play()
	var tween = create_tween()
	tween.tween_property(mainThemeMusic, "volume_db", -15.0, 5.0)
	dashboard._set_score(0)
	player = get_tree().get_first_node_in_group("player") #busca todos los grupos y devuelve el nodo con el nombre player
	assert(player!=null) #error si no encuentra el jugador
	player.global_position = player_position_spawn.global_position #posicion del jugador para referencia global de spawn
	player.laser_shot.connect(_on_player_laser_shot)
	player.killed.connect(_on_player_killed) #conectar la señal al morir el jugador
	player.life_lost.connect(_on_player_life_lost) 
	player.life_gained.connect(_on_player_life_gained) #señal para el sonido de ganar una vida

func save_game(): 
	var save_file = FileAccess.open("user://save.data",FileAccess.WRITE)  #nos servira para mantener persistente la puntuacion alta
	save_file.store_32(highScore)  #guarda un numero de 32 bits 
	
func _on_player_laser_shot(laser_scene,location):
	var laser= laser_scene.instantiate()
	laser.global_position = location  #tenemos una instancia de la posicion del laser
	conteiner_laser.add_child(laser) #crear hijo para conteinerlaser
	laser_sound.play()
func _process(delta):
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	elif Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
	elif Input.is_action_just_pressed("Menu"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	
	if timer.wait_time > 0.5:  #el tiempo para respawn de los enemigos
		timer.wait_time -= delta*0.009   #esto hara que el tiempo de reaparicion de los enemigos disminuya ocasionando que aparezcan mas 
	elif timer.wait_time < 0.5:
		timer.wait_time =0.5  #el objetivo es que no baje de 0.3s porque seria demasiado dificil
	parallaxbg.scroll_offset.y += delta*scroll_speed
	if parallaxbg.scroll_offset.y >= 960: #para que se resetee la repeticion del fondo hasta llegar al limite de pixeles
		parallaxbg.scroll_offset.y=0

func _on_enemy_killed(points):
	hit_sound.play()
	score += points  
	if score > highScore :
		highScore = score
	_set_score(score)


func _on_enemy_spawn_ti_timeout():
	var enemyInstance = enemy_scenes.pick_random().instantiate() #Instanciar una escena de enemigo aletoriamente
	enemyInstance.global_position =Vector2(randf_range(50,500),-20)  #posicion aleatoria de aparicion X variable pero Y por encima de la ventana
	if enemyInstance.has_signal("laser_shot"):          # ← protege al asteroide
		enemyInstance.laser_shot.connect(_on_enemy_laser_shot)
	enemyInstance.killed.connect(_on_enemy_killed) # conectar la señal cuando el enemigo muere
	enemyInstance.hit.connect(_on_enemy_hit)
	enemy_container.add_child(enemyInstance) #agregar como Hija del nodo 
	
func _on_enemy_laser_shot(laser_scene, location):
	var laser = laser_scene.instantiate()
	laser.direction = 1
	laser.global_position = location
	conteiner_laser.add_child(laser)
func _set_score(new_score):   #funcion para asignar el valor de la puntuacion
	score =new_score
	dashboard._set_score(score)

func _on_enemy_hit():
	hit_sound.play()

func _on_player_killed():
	explo_sound.play()
	var tween = create_tween() #para bajar el volumen del tema principal
	tween.tween_property(mainThemeMusic, "volume_db", -40.0, 1.5)  # baja en 1.5 segundos
	tween.tween_callback(mainThemeMusic.stop)  # la detiene al final
	gameOver.set_score(score) #asignar la puntuacion
	gameOver.set_highscore(highScore) #asignar la puntuacion mas alta
	save_game()
	await get_tree().create_timer(0.2).timeout  #esperamos N segundos para mostrar la pantalla y que no sea tan rapido
	gameOver.visible =true

func _on_player_life_lost(lives_remaining: int):
	explo_sound.play()
	dashboard._set_lives(lives_remaining)
	# si el jugador no tiene las 3 vidas, reactiva el timer para el siguiente power-up
	if lives_remaining < 3 and not life_pickup_timer.time_left > 0:
		life_pickup_timer.start()



func _on_life_pickup_timer_timeout():
	if player == null or not is_instance_valid(player): 	# no spawnea si el jugador ya murio o no existe
		return
	var pickup = life_pickup_scene.instantiate()
	pickup.global_position = Vector2(randf_range(50, 500), -20) #posicion aleatoria
	enemy_container.add_child(pickup) #lo ponemos en el contenedor de enemigos (me da pereza hacer otro)
	life_pickup_timer.stop() 	# detiene el timer hasta que el jugador pierda una vida 

func _on_player_life_gained():  #emite el sonido al ganar una vida
	powerup.play()

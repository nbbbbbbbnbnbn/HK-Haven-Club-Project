extends CharacterBody2D

@onready var player: CharacterBody2D = get_parent().get_node("Player")
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@export var sugar_cube_scene: PackedScene = preload("res://Scene/sugar_cubes.tscn")

var speed: float = 250.0
var health: float = 100
var tutorialEnemyPos = Vector2(27635.0, 1369.0)

func _ready() -> void:
	# Automatically add every spawned ant to the "enemies" group
	add_to_group("enemies")
	# position = tutorialEnemyPos

func _physics_process(_delta: float) -> void:
	if player.reset:
		queue_free()
	
	position = Vector2(27260, 1234)
	
	# 3. Move the enemy
	floor_max_angle = deg_to_rad(60.0) # Allows walking up slopes up to 60 degrees
	move_and_slide()
	
	# 4. Update the ant's animation based on movement
	handle_enemy_animation()

func handle_enemy_animation() -> void:
	if velocity.x > 10.0:
		animated_sprite.play("move right")
	elif velocity.x < -10.0:
		animated_sprite.play("move left")
	else:
		animated_sprite.pause()

func take_damage(amount: float) -> void:
	health -= amount
	print("Enemy took ", amount, " damage! Remaining health: ", health)
	
	if health <= 0:
		pass
		
	else:
		pass

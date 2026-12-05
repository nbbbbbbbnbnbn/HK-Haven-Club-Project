extends Area2D

@export var sugar_restore_amount: float = 50.0
@export var lifetime: float = 15.0
@export var flash_warning_duration: float = 5.0
@export var flash_speed: float = 12.0

@onready var player: CharacterBody2D = get_node_or_null("../Player")
@onready var eat_sfx : AudioStreamPlayer = $"../sugar cube eat"

var elapsed_time: float = 0.0

func _process(delta: float) -> void:
	if player and player.reset:
		queue_free()
		return

	# Keep tutorial sugar cubes steady so casual players never lose them mid-tutorial
	if player and not player.tutorialDone:
		modulate.a = 1.0
		return

	elapsed_time += delta
	var time_left := lifetime - elapsed_time

	if time_left <= 0.0:
		queue_free()
		return

	# Start flashing during the final 5 seconds
	if time_left <= flash_warning_duration:
		var flash_wave := sin(elapsed_time * flash_speed * TAU)
		modulate.a = 0.25 if flash_wave < 0.0 else 1.0
	else:
		modulate.a = 1.0

func _on_body_entered(body: Node2D) -> void:
	# Check if the player entered the sugar cube area
	if body.is_in_group("player") or body.name == "Player":
		var target_player := player if player else (body as CharacterBody2D)

		# ONLY consume the sugar cube if the player is uncurled
		if target_player and not target_player.is_curled:
			var bar = get_node_or_null("/root/Main/CanvasLayer/Control/Sugar meter")
			if bar:
				bar.value = min(bar.value + sugar_restore_amount, bar.max_value)
				print("Sugar consumed! Restored ", sugar_restore_amount)
				target_player.sugarEaten += 1
				eat_sfx.play()
				var main_node = get_tree().current_scene
				if main_node and main_node.has_method("register_gain"):
					main_node.register_gain(5)

			# Remove the sugar cube from the game
			queue_free()

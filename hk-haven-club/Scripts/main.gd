extends Node2D

# Preload your enemy scene so we can spawn copies of it
@export var enemy_scene: PackedScene = preload("res://Scene/enemy.tscn")
@export var combo_window: float = 2.5

@onready var player = $Player
@onready var timer: Timer = $SpawnTimer
@onready var first4Enemy: = 0
@onready var menu = $CanvasLayer/Menu
@onready var ui_control: Control = $CanvasLayer/Control
@onready var score_label: Label = $"CanvasLayer/Control/Score and Highscore/Score"
@onready var high_score_label: Label = $"CanvasLayer/Control/Score and Highscore/High Score"
@onready var combo_up : AudioStreamPlayer = $"combo up"
@onready var game_over_sfx : AudioStreamPlayer = $"game over sfx"
@onready var bgm : AudioStreamPlayer = $bgm

var score: int = 0
var high_score: int = 0
var combo_multiplier: int = 1
var combo_timer: float = 0.0
var combo_popup_label: Label
var combo_base_pos: Vector2 = Vector2(1800.0, 400.0)
var popup_tween: Tween
var game_over_sfx_played: bool = false

func _ready() -> void:
	# Randomize the random number generator seed
	randomize()
	_setup_combo_popup()
	_update_score_ui()
	start_spawn_timer()
	menu.visible = true
	if bgm and bgm.stream:
		if not bgm.finished.is_connected(bgm.play):
			bgm.finished.connect(bgm.play)
		bgm.play()
	else:
		push_warning("BGM node or stream is missing!")


func _process(delta: float) -> void:
	
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			_reset_combo()

	if player and player.tutorialDone and player.sugarBar and player.sugarBar.value <= 0.0:
		if not game_over_sfx_played:
			game_over_sfx_played = true
			game_over_sfx.play()
	else:
		if player and player.sugarBar and player.sugarBar.value > 0.0:
			game_over_sfx_played = false
	


func _setup_combo_popup() -> void:
	if not ui_control:
		return

	combo_popup_label = Label.new()
	combo_popup_label.name = "ComboPopupLabel"
	combo_popup_label.position = combo_base_pos
	combo_popup_label.modulate.a = 0.0
	combo_popup_label.add_theme_font_size_override("font_size", 16)
	ui_control.add_child(combo_popup_label)


func register_gain(base_points: int) -> void:
	combo_up.play()
	var gained := base_points * combo_multiplier
	score += gained
	if score > high_score:
		high_score = score

	_show_combo_gain(gained, combo_multiplier)
	combo_multiplier += 1
	combo_timer = combo_window
	_update_score_ui()


func _show_combo_gain(gained: int, mult: int) -> void:
	if not combo_popup_label:
		return

	combo_popup_label.text = "+%d  x%d" % [gained, mult]
	combo_popup_label.modulate = Color(1.0, 0.92, 0.25, 1.0) if mult >= 2 else Color(1.0, 1.0, 1.0, 1.0)
	combo_popup_label.position = combo_base_pos + Vector2(0.0, 8.0)
	combo_popup_label.scale = Vector2(6, 6)

	if popup_tween and popup_tween.is_valid():
		popup_tween.kill()

	popup_tween = create_tween()
	popup_tween.set_parallel(true)
	popup_tween.tween_property(combo_popup_label, "position", combo_base_pos, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	popup_tween.tween_property(combo_popup_label, "scale", Vector2(3, 3), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	popup_tween.chain().tween_interval(max(combo_window - 0.55, 0.2))
	popup_tween.chain().tween_property(combo_popup_label, "modulate:a", 0.0, 0.4)


func _reset_combo() -> void:
	combo_multiplier = 1
	combo_timer = 0.0
	if popup_tween and popup_tween.is_valid():
		popup_tween.kill()
	if combo_popup_label:
		combo_popup_label.modulate.a = 0.0


func _update_score_ui() -> void:
	if score_label:
		score_label.text = "Score  %d" % score
	if high_score_label:
		high_score_label.text = "High Score  %d" % high_score


func start_spawn_timer() -> void:
	# Pick a random wait time between 5 and 10 seconds
	var random_time = 0.001
	if first4Enemy > 4:
		random_time = randf_range(1.0, 3.0)
	
	# Configure and start the existing Timer node
	timer.wait_time = random_time
	timer.one_shot = true
	timer.start()
	first4Enemy += 1

func _on_spawn_timer_timeout() -> void:
	spawn_ant()
	# Restart the timer for the next spawn
	start_spawn_timer()

func spawn_ant() -> void:
	if not enemy_scene:
		return
		
	if not player.tutorialDone:
		return
	
	# Instantiate a new ant
	var ant = enemy_scene.instantiate()
	
	# Define your spawn points in an array
	var spawn_points = [
		Vector2(5071.0, -821.0),
		Vector2(-11807.0, 344.0),
		Vector2(-4572.0, 349.0),
		Vector2(2018.0, 441.0),
		Vector2(-4344.0, 321.0),
		Vector2(-6845.0, 283.0),
		Vector2(-3219.0, -269.0),
		Vector2(-2190.0, 411.0),
		Vector2(382.0, 552.0)
	]
	
	# Randomly pick one of the positions from the array
	ant.global_position = spawn_points.pick_random()
	
	# Add the ant as a child of the Main scene
	print("spawned ant")
	get_tree().current_scene.add_child(ant)


func _on_button_button_down() -> void:
	menu.visible = false


func _on_retry_button_down() -> void:
	first4Enemy = 0
	score = 0
	_reset_combo()
	_update_score_ui()

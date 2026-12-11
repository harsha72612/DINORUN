extends Node

# Game variables
const DINO_START_POS: Vector2 = Vector2(150, 485)
const CAM_START_POS: Vector2 = Vector2(576, 324)

var score: float = 0.0
var speed: float = 0.0
const START_SPEED: float = 5.0
const SPEED_MODIFIER : int = 500
const MAX_SPEED: int = 15

var screen_size: Vector2
var high_score: int = 0

@onready var score_label: Label = $HUD/ScoreLabel
@onready var high_score_label: Label = $HUD/HighScoreLabel
@export var barrel_scene: PackedScene
@export var rock_scene: PackedScene
@export var stump_scene: PackedScene
@onready var obstacle_timer: Timer = $ObstacleTimer
var game_started: bool = false

# Called when the node enters the scene tree
func _ready() -> void:
	screen_size = Vector2(get_window().size)
	game_started = false
	new_game()
	obstacle_timer.timeout.connect(spawn_obstacle)
func new_game() -> void:
		# Reset variables
		score = 0
		score_label.text = "SCORE: " + str(score)
		high_score_label.text = "HIGH SCORE: " + str(high_score)
		
		# Reset the nodes
		$DINO.position = DINO_START_POS
		$DINO.velocity = Vector2.ZERO
		$Camera2D.position = CAM_START_POS
		$GROUND.position = Vector2.ZERO
		
func _input(event: InputEvent) -> void:
	if not game_started and event.is_action_pressed("ui_accept"):
		game_started = true
		$HUD/StartLabel.hide()
		obstacle_timer.start()

# Called every frame
func _process(_delta: float) -> void:
	
	# Wait until SPACE is pressed
	if not game_started:
		return
		
	speed = START_SPEED + score / SPEED_MODIFIER
	print(speed)
	
	# Move dino and camera
	$DINO.position.x += speed
	$Camera2D.position.x += speed
	
	# Update score
	score += speed * _delta
	
	# Update high score
	if int(score) > high_score:
		high_score = int(score)
	
	# Display score
	score_label.text = "SCORE: " + str(int(score))
	high_score_label.text = "HIGH SCORE: " + str(high_score)
	
	# Update ground position
	if $Camera2D.position.x - $GROUND.position.x > screen_size.x * 1.5:
		$GROUND.position.x += screen_size.x
		
func spawn_obstacle() -> void:
	if not game_started:
		return
	
	var obstacle_types: Array[PackedScene] = [
		barrel_scene,
		rock_scene,
		stump_scene
	]
	
	var selected_scene = obstacle_types.pick_random()
	
	if selected_scene == null:
		return
		
	var obstacle = selected_scene.instantiate()
	obstacle.body_entered.connect(_on_obstacle_body_entered)
	add_child(obstacle)
	
	obstacle.position = Vector2(
		$DINO.position.x + screen_size.x,
		DINO_START_POS.y
	)
func _on_obstacle_body_entered(body: Node2D) -> void:
	if body == $DINO:
		game_over()

func game_over() -> void:
	game_started = false
	obstacle_timer.stop()
	print("GAME OVER!")
	
@export var obstacle_scene: PackedScene

func _on_timer_timeout():
	var obstacle = obstacle_scene.instantiate()
	
	# Randomize the vertical spawn position
	var random_y = randf_range(100.0, 500.0)
	obstacle.position = Vector2(1200, random_y)
	
	add_child(obstacle)

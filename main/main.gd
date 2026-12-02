# main.gd
extends Node3D

#
enum GameState { PLAYING, WON, LOST }

#
@onready var overview_camera: Camera3D = $Camera3D
@onready var aiming_camera: Camera3D = $Cue/Camera3D
@onready var table = $Table
@onready var balls_container: Node3D = $Balls
@onready var cue_ball: RigidBody3D = $Balls/CueBall
var cue_ball_spawn: Transform3D
var game_state := GameState.PLAYING

#
func _ready() -> void:
	overview_camera.make_current()
	_setup_ball_groups()
	cue_ball_spawn = cue_ball.global_transform
	table.ball_potted.connect(_on_ball_potted)

#
func _process(_delta: float) -> void:
	# Switch cameras
	if Input.is_action_just_pressed("switch_camera"):
		_switch_camera()

#
func _switch_camera() -> void:
	if overview_camera.is_current():
		aiming_camera.make_current()
	else:
		overview_camera.make_current()

#
func _setup_ball_groups() -> void:
	for ball in balls_container.get_children():

		if ball.name == "CueBall":
			ball.add_to_group("cue_ball")
		else:
			ball.add_to_group("object_ball")

#
#func _on_ball_potted(ball: Node3D) -> void:
#	if ball.is_in_group("cue_ball"):
#		_respawn_cue_ball()
#	else:
#		ball.queue_free()

#
func _on_ball_potted(ball: Node3D) -> void:
	# Don't process additional pockets after the game ends.
	if game_state != GameState.PLAYING:
		return

	# Check if the 8-ball was pocketed.
	if ball.is_in_group("eight_ball"):
		_check_eight_ball()
		return

	# Handle cue ball.
	if ball.is_in_group("cue_ball"):
		_respawn_cue_ball()
		return

	# Remove regular object balls.
	ball.queue_free()


func _check_eight_ball() -> void:
	var remaining_balls := 0

	# Count object balls that are still on the table,
	# excluding the 8-ball.
	for ball in get_tree().get_nodes_in_group("object_ball"):
		if ball.is_in_group("eight_ball"):
			continue

		remaining_balls += 1

	if remaining_balls == 0:
		_win_game()
	else:
		_lose_game()


func _win_game() -> void:
	game_state = GameState.WON
	get_tree().change_scene_to_file("res://menu/win.tscn")
	print("YOU WIN! You pocketed the 8-ball last!")


func _lose_game() -> void:
	game_state = GameState.LOST
	get_tree().change_scene_to_file("res://menu/game_over.tscn")
	print("GAME OVER! You pocketed the 8-ball too early!")

#
func _respawn_cue_ball() -> void:
	cue_ball.global_transform = cue_ball_spawn
	cue_ball.linear_velocity = Vector3.ZERO
	cue_ball.angular_velocity = Vector3.ZERO
	cue_ball.sleeping = false

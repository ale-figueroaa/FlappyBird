extends Node

@export var pipe_scene : PackedScene

var game_running = false
var game_over = false
var score = 0
var scroll = 0

const SCROLL_SPEED = 4
const PIPE_DELAY = 100
const PIPE_RANGE = 200

var screen_size
var ground_height
var pipes = []

func _ready():
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	$Score.text = "SCORE: " + str(score)
	$gameOver.hide()
	$bird.reset()
	get_tree().call_group("pipes", "queue_free")
	scroll = 0
	pipes.clear()
	generate_pipes()
	screen_size = get_viewport().size

func _process(delta):
	if game_running and not game_over:
		scroll += SCROLL_SPEED
		
		$Ground.position.x = -scroll

		if scroll >= screen_size.x:
			scroll = 0
		
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED


func _input(event):
	if game_over == false:
		if event is InputEventMouseButton or InputEventScreenTouch:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				
				if game_running == false:
					start_game()
				else:
					if $bird.flying:
						$bird.flap()
						check_top()


func start_game():
	game_running = true
	$bird.flying = true
	$bird.flap()
	$PipeTimer.start()

func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height)/2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)

func scored():
	score += 1
	$Score.text = "SCORE: " + str(score)

func bird_hit():
	$bird.falling = true
	stop_game()

func _on_pipe_timer_timeout() -> void:
	generate_pipes() 

func check_top():
	if $bird.position.y < 0 :
		$bird.falling = true
		stop_game()

func stop_game():
	$PipeTimer.stop()
	$bird.flying = false
	game_running = false
	game_over = false
	$gameOver.show()


func _on_ground_hit() -> void:
	$bird.falling = false
	stop_game() 


func _on_game_over_restart() -> void:
	new_game() # Replace with function body.

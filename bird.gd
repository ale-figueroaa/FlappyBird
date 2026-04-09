extends CharacterBody2D

const GRAVITY = 1000.0
const MAX_VEL = 600.0
const FLAP_SPEED = -400.0
const START_POS = Vector2(100, 400)

var flying = false
var falling = false

func _ready():
	reset()

func reset():
	falling = false
	flying = false
	position = START_POS
	rotation = 0
	velocity = Vector2.ZERO

func _physics_process(delta):
	if flying or falling:
		# Apply gravity
		velocity.y += GRAVITY * delta

		# Limit fall speed
		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL

		# Rotation + animation
		if flying:
			rotation = deg_to_rad(velocity.y * 0.05)
			$AnimatedSprite2D.play()
		elif falling:
			rotation = PI / 2
			$AnimatedSprite2D.stop()

		# Move
		move_and_collide(velocity * delta)
	else:
		$AnimatedSprite2D.stop()

# Called when player taps
func flap():
	flying = true
	velocity.y = FLAP_SPEED

# Example: call this on collision
func die():
	falling = true
	flying = false

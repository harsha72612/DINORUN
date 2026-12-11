extends CharacterBody2D

const GRAVITY : float = 4200.0
const JUMP_SPEED : float = -1800.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		
	if is_on_floor():

		
		if Input.is_action_just_pressed("ui_accept"):
			velocity.y = JUMP_SPEED
			
		elif Input.is_action_pressed("ui_down"):
			if animated_sprite.animation != "DUCK":
				animated_sprite.play("DUCK")

		else:
			if animated_sprite.animation != "RUN":
				animated_sprite.play("RUN")
				
	else:
		if animated_sprite.animation != "JUMP":
			animated_sprite.play("JUMP")
			
	move_and_slide()

extends CharacterBody2D

var input_up = "up_p1"
var input_down = "down_p1"
var input_left = "left_p1"
var input_right = "right_p1"
var input_jump = "up_p1"
var input_basic_attack = "basic_attack_p1"

var attack_direction = "right"
var can_attack = true

const MOVE_VELOCITY = 60.0
const MAX_MOVE_VELOCITY = 400.0
const JUMP_VELOCITY = -650.0
const FRICTION = 10
var ATTACK_KNOCKBACK = {
	"Attack_left": Vector2(-400.0, -170.0),
	"Attack_right": Vector2(400.0, -170.0),
	"Attack_down": Vector2(120.0, 400.0),
	"Attack_up": Vector2(120.0, -400.0)
}

var time = 0

func _ready() -> void:
	if name == "Player_2":
		input_up = "up_p2"
		input_down = "down_p2"
		input_left = "left_p2"
		input_right = "right_p2"
		input_jump = "jump_p2"
		input_basic_attack = "basic_attack_p2"

	if name == "Player_1":
		collision_layer = 2
		collision_mask = 3
	elif name == "Player_2":
		collision_layer = 4
		collision_mask = 5

	var death_zone = get_tree().current_scene.get_node_or_null("Death")
	if death_zone != null:
		death_zone.connect("body_entered", Callable(self, "_on_death_area_body_entered"))

func _physics_process(delta: float) -> void:
	time += delta
	
	do_movement()
	knockback_dir()
	
	do_attacks()
	
	grav_and_fric(delta)
	move_and_slide()
	
func grav_and_fric(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if velocity.x > FRICTION:
		velocity.x -= FRICTION
	elif velocity.x < -FRICTION:
		velocity.x += FRICTION
	else:
		velocity.x = 0
	
func do_movement():
	var jumptime = 0
	#MOVEMENT
	#--basic--
	if Input.is_action_pressed(input_jump):
		if is_on_floor():
			jumptime = 10
		if jumptime > 0:
			velocity.y = JUMP_VELOCITY
	if Input.is_action_pressed(input_up):
		attack_direction = "up"
	if Input.is_action_pressed(input_left):
		if velocity.x > -MAX_MOVE_VELOCITY:
			velocity.x -= MOVE_VELOCITY
		attack_direction = "left"
	if Input.is_action_pressed(input_right):
		if velocity.x < MAX_MOVE_VELOCITY:
			velocity.x += MOVE_VELOCITY
		attack_direction = "right"
	if Input.is_action_pressed(input_down):
		velocity.y -= JUMP_VELOCITY/15
		attack_direction = "down"
	
	#--expert--
	
	#--impossible--

func do_attacks():
	#ATTACKS
	#--basic--
	if Input.is_action_just_pressed(input_basic_attack) and can_attack:
		if attack_direction == "left":
			$Attack_left.visible = true
			$Attack_left/CollisionShape2D.disabled = false
			can_attack = false
			await get_tree().create_timer(0.4).timeout
			$Attack_left/CollisionShape2D.disabled = true
			$Attack_left.visible = false
			await get_tree().create_timer(0.2).timeout
			can_attack = true
			
		if attack_direction == "right":
			$Attack_right.visible = true
			$Attack_right/CollisionShape2D.disabled = false
			can_attack = false
			await get_tree().create_timer(0.4).timeout
			$Attack_right/CollisionShape2D.disabled = true
			$Attack_right.visible = false
			await get_tree().create_timer(0.2).timeout
			can_attack = true
			
		if attack_direction == "up":
			$Attack_up.visible = true
			$Attack_up/CollisionShape2D.disabled = false
			can_attack = false
			await get_tree().create_timer(0.4).timeout
			$Attack_up/CollisionShape2D.disabled = true
			$Attack_up.visible = false
			await get_tree().create_timer(0.2).timeout
			can_attack = true
			
		if attack_direction == "down":
			$Attack_down.visible = true
			$Attack_down/CollisionShape2D.disabled = false
			can_attack = false
			await get_tree().create_timer(0.4).timeout
			can_attack = true
			$Attack_down/CollisionShape2D.disabled = true
			$Attack_down.visible = false
			await get_tree().create_timer(0.2).timeout
			can_attack = true
	#--expert--
	
	#--impossible--

func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area == null:
		return
	if area.get_parent() == self:
		return
	if area.name.begins_with("Attack"):
		_register_hit_damage(20.0)
		_apply_knockback(area)

func _register_hit_damage(dmg) -> void:
	if name == "Player_1":
		GlobalStats.damage_p1 += dmg
	elif name == "Player_2":
		GlobalStats.damage_p2 += dmg

func knockback_dir():
	if velocity.x > 0:
		ATTACK_KNOCKBACK["Attack_down"].x = -170
		ATTACK_KNOCKBACK["Attack_up"].x = -170
	elif velocity.x < 0:
		ATTACK_KNOCKBACK["Attack_down"].x = 170
		ATTACK_KNOCKBACK["Attack_up"].x = 170
	else:
		ATTACK_KNOCKBACK["Attack_down"].x = 0
		ATTACK_KNOCKBACK["Attack_up"].x = 0
	if velocity.y > 0:
		ATTACK_KNOCKBACK["Attack_left"].y = 200
		ATTACK_KNOCKBACK["Attack_right"].y = 200
	elif velocity.y < 0:
		ATTACK_KNOCKBACK["Attack_left"].y = -200
		ATTACK_KNOCKBACK["Attack_right"].y = -200
	else:
		ATTACK_KNOCKBACK["Attack_left"].y = -120
		ATTACK_KNOCKBACK["Attack_right"].y = -120
	#print(ATTACK_KNOCKBACK["Attack_up"])

func _apply_knockback(area: Area2D) -> void:
	var knockback = ATTACK_KNOCKBACK.get(area.name, Vector2.ZERO)
	
	if name == "Player_1":
		velocity.x += knockback.x * (1.0 + (GlobalStats.damage_p1 / 100.0))
		velocity.y += knockback.y * (1.0 + (GlobalStats.damage_p1 / 100.0))
	elif name == "Player_2":
		velocity.x += knockback.x * (1.0 + (GlobalStats.damage_p2 / 100.0))
		velocity.y += knockback.y * (1.0 + (GlobalStats.damage_p2 / 100.0))

func _on_death_area_body_entered(body: Node2D) -> void:
	if body != self:
		return

	if name == "Player_1":
		GlobalStats.stocks_p1 -= 1
		GlobalStats.damage_p1 = 0
		if GlobalStats.stocks_p1 <= 0:
			GlobalStats.stocks_p1 = 3
			GlobalStats.stocks_p2 = 3
			GlobalStats.damage_p1 = 0
			GlobalStats.damage_p2 = 0
			GlobalStats.winner = "p2"
			await get_tree().create_timer(2).timeout
			get_tree().change_scene_to_file("res://UI/menu.tscn")
			return
	elif name == "Player_2":
		GlobalStats.stocks_p2 -= 1
		GlobalStats.damage_p2 = 0
		if GlobalStats.stocks_p2 <= 0:
			GlobalStats.stocks_p1 = 3
			GlobalStats.stocks_p2 = 3
			GlobalStats.damage_p1 = 0
			GlobalStats.damage_p2 = 0
			GlobalStats.winner = "p1"
			await get_tree().create_timer(2).timeout
			get_tree().change_scene_to_file("res://UI/menu.tscn")
			return

	position = Vector2(0, -300)
	velocity = Vector2.ZERO

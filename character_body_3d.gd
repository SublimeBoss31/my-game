extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const ROTATION_SPEED = 10.0 # Скорость разворота персонажа

# Ссылка на аниматор. Если выдает ошибку — перетащи узел с зажатым Ctrl сюда.
@onready var anim_player = $characterMedium/AnimationPlayer
# Ссылка на саму модель для вращения
@onready var visual_model = $characterMedium

func _physics_process(delta: float) -> void:
	# 1. Гравитация
	if not is_on_floor():
		velocity += get_gravity() * delta

	# 2. Прыжок
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# 3. Движение
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		
		# ПЛАВНЫЙ ПОВОРОТ:
		# Вычисляем угол, в который нужно смотреть
		var target_angle = atan2(direction.x, direction.z)
		# Мягко поворачиваем модель персонажа
		visual_model.rotation.y = lerp_angle(visual_model.rotation.y, target_angle, delta * ROTATION_SPEED)
		
		# Анимация БЕГА (проверь название в своем списке!)
		if anim_player and anim_player.current_animation != "run/Root|Run":
			anim_player.play("run/Root|Run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
		# Анимация ПОКОЯ
		if anim_player and anim_player.current_animation != "idle/Root|Idle":
			anim_player.play("idle/Root|Idle")

	move_and_slide()

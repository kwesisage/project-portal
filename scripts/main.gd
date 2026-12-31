extends Node3D

@onready var player: FirstPersonPlayer = $Player
@onready var hud: TouchHUD = $MobileHUD


func _ready() -> void:
	hud.movement_changed.connect(player.set_virtual_movement)
	hud.look_changed.connect(player.apply_look)
	hud.jump_pressed.connect(player.request_jump)
	hud.portal_fired.connect(player.request_portal_shot)
	player.portal_gun.aim_feedback.connect(hud.set_portal_feedback)

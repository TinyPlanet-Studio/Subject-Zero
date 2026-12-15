extends Node

var robots: Array[Dictionary] = []

var money: float = 0.0

var player_distance: float = 0.0
var player_multiplier: float = 1.0

var robot_speed: float = 50.0
var robot_money_multiplier: float = 1.0

var robot_cost: float = 100.0
var speed_upgrade_cost: float = 50.0
var money_upgrade_cost: float = 75.0

# Autosave
var autosave_interval: float = 60.0
var autosave_timer: float = 0.0


func _ready() -> void:
	load_progress()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_progress()


func save_progress() -> void:
	var data = {
		"money

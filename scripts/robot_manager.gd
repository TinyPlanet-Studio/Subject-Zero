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
var player_upgrade_cost: float = 100.0

var autosave_interval: float = 60.0
var autosave_timer: float = 0.0


func _ready() -> void:
	load_progress()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_progress()


func save_progress() -> void:
	# Preserve data owned by other systems, such as best_distance.
	var data: Dictionary = SaveManager.load_game()

	data["money"] = money
	data["robots"] = robots
	data["robot_speed"] = robot_speed
	data["robot_money_multiplier"] = robot_money_multiplier
	data["robot_cost"] = robot_cost
	data["speed_upgrade_cost"] = speed_upgrade_cost
	data["money_upgrade_cost"] = money_upgrade_cost
	data["player_multiplier"] = player_multiplier
	data["player_upgrade_cost"] = player_upgrade_cost

	SaveManager.save_game(data)


func load_progress() -> void:
	var data: Dictionary = SaveManager.load_game()
	if data.is_empty():
		return

	money = float(data.get("money", 0.0))
	robot_speed = float(data.get("robot_speed", 50.0))
	robot_money_multiplier = float(data.get("robot_money_multiplier", 1.0))
	robot_cost = float(data.get("robot_cost", 100.0))
	speed_upgrade_cost = float(data.get("speed_upgrade_cost", 50.0))
	money_upgrade_cost = float(data.get("money_upgrade_cost", 75.0))
	player_multiplier = float(data.get("player_multiplier", 1.0))
	player_upgrade_cost = float(data.get("player_upgrade_cost", 100.0))

	robots.clear()
	for robot_data in data.get("robots", []):
		if robot_data is Dictionary:
			robots.append(robot_data.duplicate(true))

	print("Progress loaded!")


func buy_robot() -> void:
	if money < robot_cost:
		print("Not enough money!")
		return

	money -= robot_cost
	robots.append({"distance": 0.0})
	robot_cost *= 1.5
	save_progress()
	print("Robot purchased!")


func upgrade_robot_speed() -> void:
	if money < speed_upgrade_cost:
		print("Not enough money!")
		return

	money -= speed_upgrade_cost
	robot_speed += 10.0
	speed_upgrade_cost *= 1.5
	save_progress()


func upgrade_robot_money() -> void:
	if money < money_upgrade_cost:
		print("Not enough money!")
		return

	money -= money_upgrade_cost
	robot_money_multiplier += 0.1
	money_upgrade_cost *= 1.5
	save_progress()


func buy_player_upgrade() -> void:
	if money < player_upgrade_cost:
		print("Not enough money!")
		return

	money -= player_upgrade_cost
	player_multiplier += 0.1
	player_upgrade_cost *= 1.5
	save_progress()
	print("Player earnings multiplier: ", player_multiplier)


func _process(delta: float) -> void:
	autosave_timer += delta
	if autosave_timer >= autosave_interval:
		autosave_timer = 0.0
		save_progress()

	for i in range(robots.size() - 1, -1, -1):
		var robot: Dictionary = robots[i]
		robot["distance"] = float(robot.get("distance", 0.0)) + robot_speed * delta

		if player_distance > 0.0 and robot["distance"] >= player_distance:
			var earnings := player_distance * player_multiplier
			var payout := earnings * 0.1 * robot_money_multiplier
			money += payout
			print("Robot exploded! Earned: $", payout)
			robots.remove_at(i)
			save_progress()
		else:
			robots[i] = robot

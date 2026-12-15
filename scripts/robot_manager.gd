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

var robot_level: int = 0
var speed_upgrade_level: int = 0
var money_upgrade_level: int = 0
var player_upgrade_level: int = 0

var autosave_interval: float = 60.0
var autosave_timer: float = 0.0


func _ready() -> void:
	load_progress()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_progress()


func save_progress() -> void:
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
	data["robot_level"] = robot_level
	data["speed_upgrade_level"] = speed_upgrade_level
	data["money_upgrade_level"] = money_upgrade_level
	data["player_upgrade_level"] = player_upgrade_level
	SaveManager.save_game(data)


func load_progress() -> void:
	var data: Dictionary = SaveManager.load_game()
	if data.is_empty():
		return
	money = maxf(0.0, float(data.get("money", 0.0)))
	robot_speed = maxf(1.0, float(data.get("robot_speed", 50.0)))
	robot_money_multiplier = maxf(0.1, float(data.get("robot_money_multiplier", 1.0)))
	robot_cost = maxf(1.0, float(data.get("robot_cost", 100.0)))
	speed_upgrade_cost = maxf(1.0, float(data.get("speed_upgrade_cost", 50.0)))
	money_upgrade_cost = maxf(1.0, float(data.get("money_upgrade_cost", 75.0)))
	player_multiplier = maxf(0.1, float(data.get("player_multiplier", 1.0)))
	player_upgrade_cost = maxf(1.0, float(data.get("player_upgrade_cost", 100.0)))
	robot_level = maxi(0, int(data.get("robot_level", 0)))
	speed_upgrade_level = maxi(0, int(data.get("speed_upgrade_level", 0)))
	money_upgrade_level = maxi(0, int(data.get("money_upgrade_level", 0)))
	player_upgrade_level = maxi(0, int(data.get("player_upgrade_level", 0)))
	robots.clear()
	var saved_robots: Variant = data.get("robots", [])
	if saved_robots is Array:
		for robot_data in saved_robots:
			if robot_data is Dictionary:
				robots.append({
					"distance": maxf(0.0, float(robot_data.get("distance", 0.0))),
					"total_distance": maxf(0.0, float(robot_data.get("total_distance", robot_data.get("distance", 0.0)))),
					"earned": maxf(0.0, float(robot_data.get("earned", 0.0)))
				})
	print("Progress loaded!")


func buy_robot() -> void:
	if money < robot_cost:
		print("Not enough money!")
		return
	money -= robot_cost
	robot_level += 1
	robots.append({"distance": 0.0, "total_distance": 0.0, "earned": 0.0})
	robot_cost *= 1.5
	save_progress()
	print("Robot purchased! Active robots: ", robots.size())


func upgrade_robot_speed() -> void:
	if money < speed_upgrade_cost:
		print("Not enough money!")
		return
	money -= speed_upgrade_cost
	speed_upgrade_level += 1
	robot_speed += 10.0
	speed_upgrade_cost *= 1.5
	save_progress()


func upgrade_robot_money() -> void:
	if money < money_upgrade_cost:
		print("Not enough money!")
		return
	money -= money_upgrade_cost
	money_upgrade_level += 1
	robot_money_multiplier += 0.1
	money_upgrade_cost *= 1.5
	save_progress()


func buy_player_upgrade() -> void:
	if money < player_upgrade_cost:
		print("Not enough money!")
		return
	money -= player_upgrade_cost
	player_upgrade_level += 1
	player_multiplier += 0.1
	player_upgrade_cost *= 1.5
	save_progress()
	print("Player earnings multiplier: ", player_multiplier)


func _process(delta: float) -> void:
	autosave_timer += delta
	if autosave_timer >= autosave_interval:
		autosave_timer = 0.0
		save_progress()

	if player_distance <= 0.0 or robots.is_empty():
		return

	var changed := false
	for index in range(robots.size() - 1, -1, -1):
		var robot: Dictionary = robots[index]
		var distance := float(robot.get("distance", 0.0)) + robot_speed * delta
		var total_distance := float(robot.get("total_distance", 0.0)) + robot_speed * delta
		robot["distance"] = distance
		robot["total_distance"] = total_distance

		if distance >= player_distance:
			var payout := player_distance * 0.1 * robot_money_multiplier
			money += payout
			robot["earned"] = float(robot.get("earned", 0.0)) + payout
			print("Robot completed its run! Earned: $", snapped(payout, 0.01))
			robots.remove_at(index)
			changed = true
		else:
			robots[index] = robot
	if changed:
		save_progress()

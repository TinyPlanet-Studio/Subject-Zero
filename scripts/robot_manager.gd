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


func _ready() -> void:
	load_progress()


func save_progress() -> void:
	var data = {
		"money": money,
		"robots": robots,
		"robot_speed": robot_speed,
		"robot_money_multiplier": robot_money_multiplier,
		"robot_cost": robot_cost,
		"speed_upgrade_cost": speed_upgrade_cost,
		"money_upgrade_cost": money_upgrade_cost
	}

	SaveManager.save_game(data)


func load_progress() -> void:
	var data = SaveManager.load_game()

	if data.is_empty():
		return

	money = float(data.get("money", 0.0))
	robot_speed = float(data.get("robot_speed", 50.0))
	robot_money_multiplier = float(data.get("robot_money_multiplier", 1.0))

	robot_cost = float(data.get("robot_cost", 100.0))
	speed_upgrade_cost = float(data.get("speed_upgrade_cost", 50.0))
	money_upgrade_cost = float(data.get("money_upgrade_cost", 75.0))

	robots.clear()

	for robot in data.get("robots", []):
		robots.append(robot)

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
	if money < 100.0:
		print("Not enough money!")
		return

	money -= 100.0
	save_progress()


func _process(delta: float) -> void:
	for i in range(robots.size() - 1, -1, -1):
		var robot = robots[i]

		robot["distance"] += robot_speed * delta

		if player_distance > 0 and robot["distance"] >= player_distance:
			var earnings = player_distance * player_multiplier
			var payout = earnings * 0.1 * robot_money_multiplier

			money += payout

			print("Robot exploded!")
			print("Earned: $", payout)

			robots.remove_at(i)
			save_progress()
		else:
			robots[i] = robot

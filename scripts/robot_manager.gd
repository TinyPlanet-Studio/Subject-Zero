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


func buy_robot():
	if money < robot_cost:
		print("Not enough money!")
		return

	money -= robot_cost

	robots.append({
		"distance": 0.0
	})

	robot_cost *= 1.5

	print("Robot purchased!")
	print("Money: $", money)


func upgrade_robot_speed():
	if money < speed_upgrade_cost:
		print("Not enough money!")
		return

	money -= speed_upgrade_cost
	robot_speed += 10.0
	speed_upgrade_cost *= 1.5

	print("Robot speed: ", robot_speed)


func upgrade_robot_money():
	if money < money_upgrade_cost:
		print("Not enough money!")
		return

	money -= money_upgrade_cost
	robot_money_multiplier += 0.1
	money_upgrade_cost *= 1.5

	print("Robot money multiplier: ", robot_money_multiplier)


func buy_player_upgrade():
	if money < 100.0:
		print("Not enough money!")
		return

	money -= 100.0

	print("Player upgrade purchased!")

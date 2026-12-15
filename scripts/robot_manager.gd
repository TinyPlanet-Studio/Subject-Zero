extends Node


var robots: Array[Dictionary] = []

var player_distance: float = 0.0
var player_multiplier: float = 1.0

var robot_speed: float = 50.0
var robot_money_multiplier: float = 1.0

func buy_robot():
	# Add a new robot
	robots.append({
		"distance": 0.0
	})

	print("Robot purchased! Total robots: ", robots.size())


func _process(delta: float) -> void:
	for i in range(robots.size() - 1, -1, -1):
		var robot = robots[i]

		# Keep the robot moving
		robot["distance"] += robot_speed * delta

		if robot["distance"] >= player_distance:
			# Calculate the robot's payout
			var earnings = robot["distance"] * player_multiplier
			var payout = earnings * 0.1 * robot_money_multiplier

			print("Robot exploded!")
			print("Robot payout: $", payout)

			robots.remove_at(i)
		else:
			robots[i] = robot


func upgrade_robot_speed():
	robot_speed += 10.0


func upgrade_robot_money():
	robot_money_multiplier += 0.1

extends Control

@onready var manager = get_node("/root/RobotManager")

@onready var money_label = $Panel/VBoxContainer/MoneyLabel

@onready var buy_robot_button = $Panel/VBoxContainer/BuyRobotButton
@onready var speed_button = $Panel/VBoxContainer/SpeedUpgradeButton
@onready var money_button = $Panel/VBoxContainer/MoneyUpgradeButton
@onready var player_button = $Panel/VBoxContainer/PlayerUpgradeButton
@onready var close_button = $Panel/VBoxContainer/CloseButton


func _ready():
	buy_robot_button.pressed.connect(_on_buy_robot)
	speed_button.pressed.connect(_on_speed_upgrade)
	money_button.pressed.connect(_on_money_upgrade)
	player_button.pressed.connect(_on_player_upgrade)
	close_button.pressed.connect(_on_close)

	update_shop()


func _process(_delta):
	update_shop()


func update_shop():
	money_label.text = "Money: $" + str(snapped(manager.money, 0.01))

	buy_robot_button.text = "Buy Robot - $" + str(manager.robot_cost)
	speed_button.text = "Robot Speed - $" + str(manager.speed_upgrade_cost)
	money_button.text = "Robot Earnings - $" + str(manager.money_upgrade_cost)
	player_button.text = "Player Earnings - $100"

	buy_robot_button.disabled = manager.money < manager.robot_cost
	speed_button.disabled = manager.money < manager.speed_upgrade_cost
	money_button.disabled = manager.money < manager.money_upgrade_cost
	player_button.disabled = manager.money < 100.0


func _on_buy_robot():
	manager.buy_robot()


func _on_speed_upgrade():
	manager.upgrade_robot_speed()


func _on_money_upgrade():
	manager.upgrade_robot_money()


func _on_player_upgrade():
	var player = get_tree().get_first_node_in_group("player")

	if player:
		player.upgrade_earnings()


func _on_close():
	hide()

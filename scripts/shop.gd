extends Control

@onready var manager = get_node("/root/RobotManager")

@onready var money_label = $Panel/VBoxContainer/MoneyLabel
@onready var buy_robot_button = $Panel/VBoxContainer/BuyRobotButton
@onready var speed_button = $Panel/VBoxContainer/SpeedUpgradeButton
@onready var money_button = $Panel/VBoxContainer/MoneyUpgradeButton
@onready var player_button = $Panel/VBoxContainer/PlayerUpgradeButton
@onready var close_button = $Panel/VBoxContainer/CloseButton


func _ready() -> void:
	buy_robot_button.pressed.connect(_on_buy_robot)
	speed_button.pressed.connect(_on_speed_upgrade)
	money_button.pressed.connect(_on_money_upgrade)
	player_button.pressed.connect(_on_player_upgrade)
	close_button.pressed.connect(_on_close)
	update_shop()
	hide()


func _process(_delta: float) -> void:
	update_shop()


func update_shop() -> void:
	money_label.text = "Money: $" + str(snapped(manager.money, 0.01))
	buy_robot_button.text = "Buy Robot - $" + str(snapped(manager.robot_cost, 0.01))
	speed_button.text = "Robot Speed - $" + str(snapped(manager.speed_upgrade_cost, 0.01))
	money_button.text = "Robot Earnings - $" + str(snapped(manager.money_upgrade_cost, 0.01))
	player_button.text = "Player Earnings - $" + str(snapped(manager.player_upgrade_cost, 0.01))

	buy_robot_button.disabled = manager.money < manager.robot_cost
	speed_button.disabled = manager.money < manager.speed_upgrade_cost
	money_button.disabled = manager.money < manager.money_upgrade_cost
	player_button.disabled = manager.money < manager.player_upgrade_cost


func _on_buy_robot() -> void:
	manager.buy_robot()


func _on_speed_upgrade() -> void:
	manager.upgrade_robot_speed()


func _on_money_upgrade() -> void:
	manager.upgrade_robot_money()


func _on_player_upgrade() -> void:
	manager.buy_player_upgrade()


func _on_close() -> void:
	hide()

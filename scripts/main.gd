extends Node

#Tab Options Nodes
@onready var tabEvents: MenuButton = $UI/Options/Events
@onready var tabResources: MenuButton = $UI/Options/Resources
@onready var tabView: MenuButton = $UI/Options/View
@onready var tabHelp: MenuButton = $UI/Options/Help

#Sprite Tool Bar Nodes
@onready var SpritePositionSlider: HSlider = $%SpritePositionSlider
@onready var SpritePositionSpinBox: SpinBox = $%SpritePositionSpinBox


func _ready():
	tabEvents.get_popup().id_pressed.connect(ButtonPress_tabEvents)
	tabResources.get_popup().id_pressed.connect(ButtonPress_tabResources)
	tabView.get_popup().id_pressed.connect(ButtonPress_tabView)
	tabHelp.get_popup().id_pressed.connect(ButtonPress_tabHelp)

#Tab Settings and functions
func ButtonPress_tabEvents(id: int):
	match id:
		0: print("New")
		1: print("Open")
		2: print("Quit")

func ButtonPress_tabResources(id: int):
	match id:
		0: print("New")
		1: print("Open")
		2: print("Quit")

func ButtonPress_tabView(id: int):
	match id:
		0: print("New")
		1: print("Open")
		2: print("Quit")

func ButtonPress_tabHelp(id: int):
	match id:
		0: print("New")
		1: print("Open")
		2: print("Quit")

func _on_h_slider_value_changed(value: float) -> void:
	SpritePositionSpinBox.set_value_no_signal(value)


func _on_spin_box_value_changed(value: float) -> void:
	SpritePositionSlider.set_value_no_signal(value)


func _on_delete_event_button_pressed() -> void:
	pass # Replace with function body.


func _on_add_event_button_pressed() -> void:
	pass # Replace with function body.

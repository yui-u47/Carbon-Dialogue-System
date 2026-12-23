extends Node

#Tab Options Nodes
@onready var tabEvents: MenuButton = $UI/Options/Events
@onready var tabResources: MenuButton = $UI/Options/Resources
@onready var tabView: MenuButton = $UI/Options/View
@onready var tabHelp: MenuButton = $UI/Options/Help

#Sprite Tool Bar Nodes
@onready var SpritePositionSlider: HSlider = $%SpritePositionSlider
@onready var SpritePositionSpinBox: SpinBox = $%SpritePositionSpinBox
@onready var DialogEdit: TextEdit = %DialogueEdit

#Event Node
@onready var eventGrid: GridContainer = %EventGrid

#Preview Nodes
@onready var previewDialogName: Label = %BoxName
@onready var previewDialogText: RichTextLabel = %DialogText
@onready var previewBackground: TextureRect = %Background

const EVENT_TEXTURE := preload("uid://dbx1ljp5fblan")

var FRAME:Dictionary
var EVENTS:Array[Dictionary] = []
var EVENT_ID:int = 0
var CURRENT_EVENT:Dictionary

func _ready():
	tabEvents.get_popup().id_pressed.connect(ButtonPress_tabEvents)
	tabResources.get_popup().id_pressed.connect(ButtonPress_tabResources)
	tabView.get_popup().id_pressed.connect(ButtonPress_tabView)
	tabHelp.get_popup().id_pressed.connect(ButtonPress_tabHelp)
	
	get_viewport().gui_focus_changed.connect(_on_gui_focus_changed)
	
	_on_add_event_button_pressed()

#Tab Settings and functions
func ButtonPress_tabEvents(id: int) -> void:
	match id:
		0: print("New")
		1: print("Open")
		2: print("Quit")

func ButtonPress_tabResources(id: int) -> void:
	match id:
		0: print("New")
		1: print("Open")
		2: print("Quit")

func ButtonPress_tabView(id: int) -> void:
	match id:
		0: print("New")
		1: print("Open")
		2: print("Quit")

func ButtonPress_tabHelp(id: int) -> void:
	match id:
		0: print("New")
		1: print("Open")
		2: print("Quit")

func GetFocusGridIndex() -> int:
	var focusedNode: Control = get_viewport().gui_get_focus_owner()
	
	if focusedNode != null and focusedNode.get_parent() == eventGrid:
		return focusedNode.get_index()
		
	return -1


func _LoadJson(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("JSON file does not exist: %s" % path)
		return {}
	
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Failed to open JSON file: %s (Error code: %d)" % [path, FileAccess.get_open_error()])
		return {}
	
	var json_text := file.get_as_text()
	file.close()
	
	var json := JSON.new()
	var parse_result := json.parse(json_text)
	if parse_result != OK:
		push_error("JSON parse error in %s at line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	
	if json.data is Dictionary:
		return json.data
	else:
		push_error("JSON root in %s is not a Dictionary (got %s)." % [path, type_string(typeof(json.data))])
		return {}

#Signals Functions
func _on_gui_focus_changed(focus: Control) -> void:
	if focus.get_parent() == eventGrid:
		var index:int = GetFocusGridIndex()
		CURRENT_EVENT = EVENTS[index]
		
		if CURRENT_EVENT["DIALOG_NAME"] == "":
			previewDialogName.text = "Name"
		else:
			previewDialogName.text = CURRENT_EVENT["DIALOG_NAME"]
		if CURRENT_EVENT["DIALOG_TEXT"] == "":
			previewDialogText.text = "Example Text"
		else:
			previewDialogText.text = CURRENT_EVENT["DIALOG_TEXT"]

func _on_h_slider_value_changed(value: float) -> void:
	SpritePositionSpinBox.set_value_no_signal(value)


func _on_spin_box_value_changed(value: float) -> void:
	SpritePositionSlider.set_value_no_signal(value)


func _on_delete_event_button_pressed() -> void:
	var index:int = GetFocusGridIndex()
	var totalChildren := eventGrid.get_child_count()
	
	if index >= 0:
		var childNode: TextureRect = get_viewport().gui_get_focus_owner()
		childNode.queue_free()
		EVENTS.remove_at(index)
		
		if index + 1 < totalChildren:
			eventGrid.get_child(index + 1).grab_focus()
		elif index - 1 >= 0:
			eventGrid.get_child(index - 1).grab_focus()


func _on_add_event_button_pressed() -> void:
	var eventTemplate:Dictionary = _LoadJson("res://resources/templates/eventTemplate.json")
	eventTemplate["ID"] = EVENT_ID
	
	EVENTS.append(eventTemplate)
	EVENT_ID += 1
	
	var eventIcon := TextureRect.new()
	eventIcon.texture = EVENT_TEXTURE
	
	eventIcon.focus_mode = Control.FOCUS_ALL
	eventIcon.focus_entered.connect(func(): eventIcon.modulate = Color(1.3, 1.3, 1.3))
	eventIcon.focus_exited.connect(func(): eventIcon.modulate = Color.WHITE)
	
	eventGrid.add_child(eventIcon)
	eventIcon.grab_focus()
	
	previewDialogName.text = "Name"
	previewDialogText.text = "Example Text"


func _on_name_edit_text_changed(new_text: String) -> void:
	CURRENT_EVENT["DIALOG_NAME"] = new_text
	previewDialogName.text = new_text
	
	if new_text == "":
		previewDialogName.text = "Name"


func _on_dialogue_edit_text_changed() -> void:
	var newText:String = DialogEdit.text
	
	if newText != "":
		CURRENT_EVENT["DIALOG_TEXT"] = newText
		previewDialogText.text = newText
	else:
		previewDialogText.text = "Example Text"

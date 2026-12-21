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

var FRAME:DataFrame
var EVENTS:Array[Series] = []
var EVENT_ID:int = 0
var CURRENT_EVENT:Series 

func _ready():
	tabEvents.get_popup().id_pressed.connect(ButtonPress_tabEvents)
	tabResources.get_popup().id_pressed.connect(ButtonPress_tabResources)
	tabView.get_popup().id_pressed.connect(ButtonPress_tabView)
	tabHelp.get_popup().id_pressed.connect(ButtonPress_tabHelp)
	
	get_viewport().gui_focus_changed.connect(_on_gui_focus_changed)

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

func ChangeEvent(newEvent:Series) -> void:
	previewDialogName.text = newEvent.values[1]
	previewDialogText.text = newEvent.values[2]

#Signals Functions
func _on_gui_focus_changed(focus: Control) -> void:
	if focus.get_parent() == eventGrid:
		var index:int = GetFocusGridIndex()
		CURRENT_EVENT = EVENTS[index]
		ChangeEvent(CURRENT_EVENT)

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
	var eventTemplate := Series.new([EVENT_ID, "", "", ['000'], ["000"]], ['ID','DIALOGUE_NAME','DIALOG_TEXT','BACKGROUND','SPRITE'])
	EVENTS.append(eventTemplate)
	EVENT_ID += 1
	
	var eventIcon := TextureRect.new()
	eventIcon.texture = EVENT_TEXTURE
	
	eventIcon.focus_mode = Control.FOCUS_ALL
	eventIcon.focus_entered.connect(func(): eventIcon.modulate = Color(1.3, 1.3, 1.3))
	eventIcon.focus_exited.connect(func(): eventIcon.modulate = Color.WHITE)
	
	eventGrid.add_child(eventIcon)
	eventIcon.grab_focus()


func _on_name_edit_text_changed(new_text: String) -> void:
	CURRENT_EVENT.set_at("DIALOGUE_NAME", new_text)
	previewDialogName.text = new_text


func _on_dialogue_edit_text_changed() -> void:
	var newText:String = DialogEdit.text
	
	CURRENT_EVENT.set_at("DIALOGUE_TEXT", newText)
	previewDialogText.text = newText

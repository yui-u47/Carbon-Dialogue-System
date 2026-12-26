extends Node

#Tab Options Nodes
@onready var tabEvents: MenuButton = $UI/Options/Events
@onready var tabResources: MenuButton = $UI/Options/Resources
@onready var tabView: MenuButton = $UI/Options/View
@onready var tabHelp: MenuButton = $UI/Options/Help
@onready var fileDialog: FileDialog = %FileDialog

#Dialog Options
@onready var DialogEdit: TextEdit = %DialogueEdit
@onready var DialogName: LineEdit = %NameEdit

#Sprite Tool Bar Nodes
@onready var SpritePositionSlider: HSlider = $%SpritePositionSlider
@onready var SpritePositionSpinBox: SpinBox = $%SpritePositionSpinBox
@onready var SpriteSelection: OptionButton = %SpriteSelectionButton
@onready var SpriteFilterColor: ColorPickerButton = %SpriteFilterColorPicker
@onready var SpriteFilterEnabled: CheckBox = %CheckBox
@onready var SpriteAnimationSelector: OptionButton = %AnimationSelector

#Event Node
@onready var eventGrid: GridContainer = %EventGrid

#Preview Nodes
@onready var previewDialogName: Label = %BoxName
@onready var previewDialogText: RichTextLabel = %DialogText
@onready var previewBackground: TextureRect = %Background
@onready var holderNode: Node2D = %Node2D
@onready var spriteGrid: GridContainer = %SpriteManagerGrid

const EVENT_TEXTURE := preload("uid://dbx1ljp5fblan")
const HOLDER_TEXTURE = preload("uid://dlvjoc8s2qpo")

var FRAME:Dictionary
var EVENTS:Array[Dictionary] = []
var HOLDERS:Array[Holder] = []

var EVENT_ID:int = 0
var HOLDER_ID:int = 0

var CURRENT_EVENT:Dictionary
var CURRENT_HOLDER:Holder

var CURRENT_RESOURSE_FILE := "res://resources/templates/SpriteTemplate.json"

func _ready():
	tabEvents.get_popup().id_pressed.connect(ButtonPress_tabEvents)
	tabResources.get_popup().id_pressed.connect(ButtonPress_tabResources)
	tabView.get_popup().id_pressed.connect(ButtonPress_tabView)
	tabHelp.get_popup().id_pressed.connect(ButtonPress_tabHelp)
	
	get_viewport().gui_focus_changed.connect(_on_gui_focus_changed)
	
	_on_add_event_button_pressed()

func get_home_dir() -> String:
	if OS.get_name() == "Windows":
		var user_profile := OS.get_environment("USERPROFILE")
		if not user_profile.is_empty():
			return user_profile
		return OS.get_environment("HOMEDRIVE") + OS.get_environment("HOMEPATH")
	return OS.get_environment("HOME")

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
		2: #Import
			fileDialog.access = FileDialog.ACCESS_FILESYSTEM
			fileDialog.title = "Select a folder"
			fileDialog.use_native_dialog = true
			
			fileDialog.popup_centered_ratio(0.6)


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
	
	if focusedNode != null && focusedNode.get_parent() == eventGrid || focusedNode != null and focusedNode.get_parent() == spriteGrid:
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

func _ReloadSpriteOptions(options:Dictionary=_LoadJson(CURRENT_RESOURSE_FILE)) -> void:
	var i = 0
	for opt in options:
		SpriteSelection.add_item(opt,i)
	i+=0

#Signals Functions
func _on_gui_focus_changed(focus: Control) -> void:
	if focus.get_parent() == eventGrid:
		var index:int = GetFocusGridIndex()
		CURRENT_EVENT = EVENTS[index]
		
		if CURRENT_EVENT["DIALOG_NAME"] == "":
			previewDialogName.text = "Name"
			DialogName.text = ""
		else:
			previewDialogName.text = CURRENT_EVENT["DIALOG_NAME"]
			DialogName.text = CURRENT_EVENT["DIALOG_NAME"]
		if CURRENT_EVENT["DIALOG_TEXT"] == "":
			previewDialogText.text = "Example Text"
			DialogEdit.text = ""
		else:
			previewDialogText.text = CURRENT_EVENT["DIALOG_TEXT"]
			DialogEdit.text = CURRENT_EVENT["DIALOG_TEXT"]
		if CURRENT_HOLDER != null:
			CURRENT_HOLDER.modulate = Color(1.0, 1.0, 1.0, 1.0)
	elif focus.get_parent() == spriteGrid:
		CURRENT_HOLDER.modulate = Color(1.0, 1.0, 1.0, 1.0)
		
		var index:int = GetFocusGridIndex()
		CURRENT_HOLDER = HOLDERS[index]
		CURRENT_HOLDER.modulate = Color(1.3, 1.3, 1.3)

func _on_h_slider_value_changed(value: float) -> void:
	SpritePositionSpinBox.set_value_no_signal(value)


func _on_spin_box_value_changed(value: float) -> void:
	SpritePositionSlider.set_value_no_signal(value)


func _on_delete_event_button_pressed() -> void:
	var focusedNode: Control = get_viewport().gui_get_focus_owner()
	if focusedNode.get_parent() == eventGrid:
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


func _on_add_button_pressed() -> void:
	var newHolder := Holder.new(CURRENT_RESOURSE_FILE)
	newHolder.ID = HOLDER_ID
	holderNode.add_child(newHolder)
	
	var newSprite:Array = CURRENT_EVENT['HOLDERS']
	newSprite.append(_LoadJson("res://resources/templates/holderTemplate.json"))
	CURRENT_EVENT['HOLDERS'] = newSprite
	
	var holderIcon := TextureRect.new()
	holderIcon.texture = HOLDER_TEXTURE
	spriteGrid.add_child(holderIcon)
	holderIcon.focus_mode = Control.FOCUS_ALL
	holderIcon.focus_entered.connect(func(): holderIcon.modulate = Color(1.3, 1.3, 1.3))
	holderIcon.focus_exited.connect(func(): holderIcon.modulate = Color.WHITE)
	
	HOLDERS.append(newHolder)
	CURRENT_HOLDER = newHolder
	
	HOLDER_ID += 1

func _on_remove_button_pressed() -> void:
	var focusedNode: Control = get_viewport().gui_get_focus_owner()
	
	if focusedNode.get_parent() == spriteGrid:
		var index:int = GetFocusGridIndex()
		var totalChildren := spriteGrid.get_child_count()
		
		if index >= 0:
			var childNode: TextureRect = get_viewport().gui_get_focus_owner()
			childNode.queue_free()
			
			var holderChildNode:Holder = holderNode.get_child(index)
			holderChildNode.queue_free()
			HOLDERS.remove_at(index)
			
			if index + 1 < totalChildren:
				spriteGrid.get_child(index + 1).grab_focus()
			elif index - 1 >= 0:
				spriteGrid.get_child(index - 1).grab_focus()


func _on_sprites_visibility_changed() -> void:
	_ReloadSpriteOptions()


func _on_sprite_selection_button_item_selected(index: int) -> void:
	var focusedNode: Control = get_viewport().gui_get_focus_owner()
	if focusedNode.get_parent() == spriteGrid:
		CURRENT_EVENT['HOLDERS'][focusedNode.get_index()]['ID'] = SpriteSelection.get_item_text(index)
		print(CURRENT_EVENT)

func _on_check_box_toggled(toggled_on: bool) -> void:
	pass # Replace with function body.


func _on_sprite_filter_color_picker_color_changed(color: Color) -> void:
	pass # Replace with function body.


func _on_animation_selector_item_selected(index: int) -> void:
	pass # Replace with function body.


func _on_file_dialog_file_selected(dirPath: String) -> void:
	var sprites:Array[String] = []
	var spriteSheet:Dictionary
	var i := 0
	
	#It's 3AM, I don;t know Wtf is this line
	var SavePath = dirPath + '/' + dirPath.split('/')[-1] + '.json'
	print(SavePath)
	
	var dir := DirAccess.open(dirPath)
	for file in dir.get_files():
		if file.get_extension().to_lower() != "png":
			continue
			
		var fullPath := dirPath.path_join(file)
		sprites.append(fullPath)
	
	for img in sprites:
		if i < 10:
			var newId:String = "00" + str(i)
			spriteSheet[newId] = img
		elif i < 100:
			var newId:String = "0" + str(i)
			spriteSheet[newId] = img
		else:
			var newId:String = str(i)
			spriteSheet[newId] = img

		i += 1
		
	var fileToSave := FileAccess.open(SavePath, FileAccess.WRITE)
	if fileToSave:
		fileToSave.store_string(JSON.stringify(spriteSheet, "\t"))
		fileToSave.close()
		print("Saved")
	else:
		print(error_string(FileAccess.get_open_error()))
		print(SavePath)
	
	CURRENT_RESOURSE_FILE = SavePath
	
	_ReloadSpriteOptions()

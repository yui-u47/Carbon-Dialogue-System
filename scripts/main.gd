extends Node

@onready var SpritePositionSlider: HSlider = $UI/VSplit/ToolsPanel/ToolBar/Sprites/MicellaniousEdit/MicellaniousVBox/SpritePositionHBox/SliderControl/SpritePositionSlider
@onready var SpritePositionSpinBox: SpinBox = $UI/VSplit/ToolsPanel/ToolBar/Sprites/MicellaniousEdit/MicellaniousVBox/SpritePositionHBox/SpritePositionSpinBox


func _on_h_slider_value_changed(value: float) -> void:
	SpritePositionSpinBox.set_value_no_signal(value)


func _on_spin_box_value_changed(value: float) -> void:
	SpritePositionSlider.set_value_no_signal(value)

extends Node

# Initialize XRInstanceManager if needed.
func _ready() -> void:
	if !Engine.is_editor_hint() and XRInstanceManager.instance.auto_initialize and ProjectSettings.get_setting_with_override('xr/openxr/enabled'):
		XRInstanceManager.instance.initialize(self)

## Turning the plugin on adds the Tune autoload; turning it off removes it.
@tool
extends EditorPlugin

const AUTOLOAD: String = "Tune"
const SCRIPT: String = "res://addons/tuning_panel/core/tune.gd"


func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD, SCRIPT)


func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD)

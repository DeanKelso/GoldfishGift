## Shows a rotating compliment (design/compliments.json). Drop it into any scene.
## It picks a new line when it enters the screen and whenever refresh() is called
## (games book calls the "compliments" group on open). Text set in the editor shows
## until then, and in tests.
class_name ComplimentLabel
extends Label


func _ready() -> void:
	add_to_group(&"compliments")
	refresh()


func refresh() -> void:
	if Compliments.shared:
		var line := Compliments.shared.next()
		if line != "":
			text = line

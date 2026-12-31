class_name WindowBase extends Control
## Fenster über Menü oder Pause. B/Escape schließt.
var back: Control   ## Knopf, der das Fenster geöffnet hat
var box: VBoxContainer
var pan: PanelContainer
var first: Control
func _ready():
	add_to_group("modal")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); process_mode = Node.PROCESS_MODE_ALWAYS; theme = Ui.theme(); pan = Ui.panel(); var r := Ui.center(pan, 0.6); add_child(r); box = Ui.vbox(16); pan.add_child(box); build(); await get_tree().process_frame; Ui.pop(pan); if first: first.grab_focus()
func build(): pass
func title(t: String): var l := Ui.label(t, 60, Color("5a3ab0")); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; box.add_child(l)
func close(): Snd.sfx("ui_back"); queue_free()   # Auswahl im Fenster dahinter stellt Inp wieder her
func _input(e): if e.is_action_pressed("ui_cancel") and get_child_count() > 0: get_viewport().set_input_as_handled(); close()

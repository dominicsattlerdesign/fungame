class_name Confirm extends WindowBase
var text := ""
var yes := Callable()
func build(): var l := Ui.label(text, 40); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; box.add_child(l); var h := Ui.hbox(24); h.alignment = BoxContainer.ALIGNMENT_CENTER; box.add_child(h); first = Ui.button("Nein, zurück", close, 320); h.add_child(first); h.add_child(Ui.button("Ja, neu starten", func(): queue_free(); yes.call(), 380))

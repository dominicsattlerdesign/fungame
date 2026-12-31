extends Node
func _ready():
	for d in ["../tests","tools","core","world","entities","ui"]:
		for f in DirAccess.get_files_at("res://scripts/"+d): if f.ends_with(".gd"):
			var s=load("res://scripts/"+d+"/"+f)
			if s==null or not s.can_instantiate(): print("KAPUTT ",f)
	print("fertig"); get_tree().quit()

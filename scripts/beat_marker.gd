extends ColorRect

var default_color: Color = Color(0, 0, 0)  # negro
var perfect_color: Color = Color(0.2, 1.0, 0.4)  # verde
var good_color: Color = Color(1.0, 0.8, 0.2)     # amarillo
var miss_color: Color = Color(1.0, 0.3, 0.3)     # rojo

# Player llama esta función cuando ataca
func set_timing_result(result: String):
	match result:
		"perfect":
			self.color = perfect_color
		"good":
			self.color = good_color
		"miss":
			self.color = miss_color
	
	# luego vuelve a negro
	var tree = get_tree()
	if tree:
		await tree.create_timer(0.15).timeout
	if is_inside_tree():
		self.color = default_color

extends Node2D

signal graph_evaluated(result: Dictionary)
signal graph_finished(end_position: Vector2)

var user_expression: String = ""
var start_point: Vector2 = Vector2.ZERO
var graph_length: float = 400.0
var using_right_side: bool = true
var wall_tilemap: TileMapLayer = null
var player_node: Node2D = null

var full_graph_points: Array[Vector2] = []
var teleport_points: Array[Vector2] = []
var end_point: Vector2 = Vector2.ZERO
var is_valid: bool = true
var has_collision: bool = false
var has_asymptote: bool = false

var draw_range: float = 1500.0

@onready var graph_container: Node2D = $GraphContainer

func _ready():
	if not graph_container:
		graph_container = Node2D.new()
		graph_container.name = "GraphContainer"
		add_child(graph_container)
	
	await get_tree().process_frame

class FunctionEvaluator:
	var expression: Expression
	var has_log: bool = false
	var has_division: bool = false
	
	func _init(p_expr: String):
		var expr_lower = p_expr.to_lower()
		has_log = expr_lower.find("log") != -1
		has_division = expr_lower.find("/") != -1
		
		expression = Expression.new()
		if expression.parse(p_expr, ["x"]) != OK:
			expression = null
	
	func evaluate(x: float) -> float:
		if not expression: return NAN
		
		if has_log and x <= 0.0:
			return NAN
		
		if has_division and abs(x) < 0.0001:
			return NAN
		
		var res = expression.execute([x], null, false)
		if expression.has_execute_failed() or res == null:
			return NAN
		
		var y = float(res)
		if is_nan(y) or is_inf(y):
			return NAN
		
		if abs(y) > 5000:
			return NAN
		
		return y

func update_graph(expression: String, player_pos: Vector2):
	user_expression = expression
	start_point = player_pos
	has_collision = false
	has_asymptote = false
	_clear_graph()
	
	if expression.strip_edges() == "":
		is_valid = false
		full_graph_points.clear()
		teleport_points.clear()
		_draw_graph()
		emit_signal("graph_evaluated", _get_result())
		return
	
	var fixed = expression.replace("^", "**")
	var eval = FunctionEvaluator.new(fixed)
	if not eval.expression:
		is_valid = false
		full_graph_points.clear()
		teleport_points.clear()
		_draw_graph()
		emit_signal("graph_evaluated", _get_result())
		return
	
	var test_small = eval.evaluate(0.001)
	var test_negative = eval.evaluate(-0.001)
	
	var f0_value = eval.evaluate(0.0)
	
	if is_nan(eval.evaluate(0.0)) and (not is_nan(test_small) or not is_nan(test_negative)):
		has_asymptote = true
		is_valid = true
	else:
		if is_nan(f0_value) or abs(f0_value) > 0.001:
			is_valid = false
			_generate_full_graph(eval)
			_generate_teleport_points(eval)
			_draw_graph()
			emit_signal("graph_evaluated", _get_result())
			return
		is_valid = true
	
	_generate_full_graph(eval)
	_generate_teleport_points(eval)
	if wall_tilemap:
		has_collision = _check_teleport_collision()
	else:
		has_collision = false
	
	_update_endpoint()
	_draw_graph()
	emit_signal("graph_evaluated", _get_result())
func set_direction(go_right: bool):
	using_right_side = go_right
	if user_expression != "":
		var eval = FunctionEvaluator.new(user_expression.replace("^", "**"))
		if eval.expression:
			var test_small = eval.evaluate(0.001)
			var test_negative = eval.evaluate(-0.001)
			
			if is_nan(eval.evaluate(0.0)) and (not is_nan(test_small) or not is_nan(test_negative)):
				has_asymptote = true
			else:
				has_asymptote = false
			
			_generate_full_graph(eval)
			_generate_teleport_points(eval)
			
			if wall_tilemap:
				has_collision = _check_teleport_collision()
			else:
				has_collision = false
			
			_update_endpoint()
			_draw_graph()
			
			emit_signal("graph_evaluated", _get_result())

func set_graph_length(new_length: float):
	graph_length = new_length
	if user_expression != "":
		var eval = FunctionEvaluator.new(user_expression.replace("^", "**"))
		if eval.expression:
			var test_small = eval.evaluate(0.001)
			var test_negative = eval.evaluate(-0.001)
			
			if is_nan(eval.evaluate(0.0)) and (not is_nan(test_small) or not is_nan(test_negative)):
				has_asymptote = true
			else:
				has_asymptote = false
			
			_generate_full_graph(eval)
			_generate_teleport_points(eval)
			
			if wall_tilemap:
				has_collision = _check_teleport_collision()
			else:
				has_collision = false
			
			_update_endpoint()
			_draw_graph()
			
			emit_signal("graph_evaluated", _get_result())

func can_execute() -> bool:
	return is_valid and not has_collision

func execute_graph():
	if not can_execute():
		print("Cannot execute: valid=", is_valid, " collision=", has_collision)
		return
	print("Executing teleport, points count: ", teleport_points.size())
	_animate_teleport()

func _generate_full_graph(eval):
	full_graph_points.clear()
	var step = max(0.5, (draw_range * 2) / 1500.0)
	var x = -draw_range
	
	while x <= draw_range:
		var y = eval.evaluate(x)
		if not is_nan(y):
			full_graph_points.append(Vector2(start_point.x + x, start_point.y - y))
		x += step

func _generate_teleport_points(eval):
	teleport_points.clear()
	
	var start_x = 0.0
	var expr_lower = user_expression.to_lower()
	
	if has_asymptote or expr_lower.find("log") != -1 or expr_lower.find("/") != -1:
		start_x = 0.01 if using_right_side else -0.01
		print("Asymptote detected - starting from x=", start_x)
	
	var tele_end = graph_length if using_right_side else -graph_length
	var step_dir = 1 if using_right_side else -1
	var step = 0.5
	var tx = start_x
	
	var max_x = graph_length
	if not has_asymptote:
		var found_end = false
		var search_x = start_x
		while (step_dir > 0 and search_x <= 1000) or (step_dir < 0 and search_x >= -1000):
			var y = eval.evaluate(search_x)
			if not is_nan(y) and abs(y) >= graph_length:
				max_x = abs(search_x)
				found_end = true
				break
			search_x += step * step_dir
		
		if found_end:
			tele_end = max_x if using_right_side else -max_x
			print("Adjusted teleport end from ", graph_length, " to x=", tele_end, " (y=", eval.evaluate(tele_end), ")")
	
	tx = start_x
	while (step_dir > 0 and tx <= tele_end + 0.0001) or (step_dir < 0 and tx >= tele_end - 0.0001):
		var y = eval.evaluate(tx)
		if not is_nan(y):
			teleport_points.append(Vector2(start_point.x + tx, start_point.y - y))
		tx += step * step_dir
	
	if has_asymptote and teleport_points.is_empty():
		print("Creating straight line for asymptote function")
		var end_y = eval.evaluate(tele_end)
		if is_nan(end_y):
			end_y = 0
		
		teleport_points.append(start_point)
		teleport_points.append(Vector2(start_point.x + tele_end, start_point.y - end_y))
	
	elif has_asymptote and teleport_points.size() > 0:
		var first_valid_point = teleport_points[0]
		var distance_to_start = first_valid_point.distance_to(start_point)
		
		if distance_to_start > 50:
			print("Connecting asymptote gap with straight line")
			teleport_points.insert(0, start_point)
func _check_teleport_collision() -> bool:
	if not wall_tilemap: return false
	for p in teleport_points:
		if _is_point_in_wall(p): return true
	return false

func _is_point_in_wall(p: Vector2) -> bool:
	for dx in [-2,0,2]:
		for dy in [-2,0,2]:
			var cell = wall_tilemap.local_to_map(p + Vector2(dx,dy))
			if wall_tilemap.get_cell_source_id(cell) != -1:
				return true
	return false

func _update_endpoint():
	if is_valid and teleport_points.size() > 0:
		end_point = teleport_points[-1]
	else:
		end_point = start_point

func _clear_graph():
	if graph_container:
		for c in graph_container.get_children():
			c.queue_free()

func _draw_graph():
	if not graph_container: return
	_clear_graph()
	
	if full_graph_points.size() >= 2:
		var gray = Line2D.new()
		gray.width = 2
		gray.default_color = Color(0.5,0.5,0.5,0.4)
		gray.antialiased = true
		for p in full_graph_points: gray.add_point(p)
		graph_container.add_child(gray)
	
	if teleport_points.size() >= 2:
		var tele = Line2D.new()
		tele.width = 4
		tele.antialiased = true
		if not is_valid: tele.default_color = Color(1,0.2,0.2,0.9)
		elif has_collision: tele.default_color = Color(1,0.5,0,0.9)
		else: tele.default_color = Color(0.2,0.5,1,0.9)
		for p in teleport_points: tele.add_point(p)
		graph_container.add_child(tele)
	elif not is_valid and user_expression != "":
		var cross = Line2D.new()
		cross.width = 3
		cross.default_color = Color.RED
		cross.add_point(start_point + Vector2(-10,-10))
		cross.add_point(start_point + Vector2(10,10))
		cross.add_point(start_point + Vector2(-10,10))
		cross.add_point(start_point + Vector2(10,-10))
		graph_container.add_child(cross)
	elif has_asymptote and teleport_points.size() == 1:
		var dash = Line2D.new()
		dash.width = 2
		dash.default_color = Color(1,0.8,0.2,0.6)
		dash.add_point(start_point)
		dash.add_point(teleport_points[0])
		graph_container.add_child(dash)
	
	var mark = Line2D.new()
	mark.width = 2
	mark.default_color = Color.YELLOW
	mark.add_point(start_point + Vector2(-8,0))
	mark.add_point(start_point + Vector2(8,0))
	mark.add_point(start_point + Vector2(0,-8))
	mark.add_point(start_point + Vector2(0,8))
	graph_container.add_child(mark)
	
	

func _animate_teleport():
	if teleport_points.size() < 2:
		emit_signal("graph_finished", end_point)
		return
	
	if not player_node:
		print("ERROR: Player node not set in calculator!")
		emit_signal("graph_finished", end_point)
		return
	
	var path_line = Line2D.new()
	path_line.width = 6
	path_line.default_color = Color(0, 1, 0.5, 1)
	path_line.antialiased = true
	for point in teleport_points:
		path_line.add_point(point)
	add_child(path_line)
	
	var tween = create_tween()
	tween.tween_property(path_line, "modulate:a", 0.0, 0.2)
	tween.tween_callback(path_line.queue_free)
	
	player_node.global_position = end_point
	
	var burst = Line2D.new()
	burst.width = 3
	burst.default_color = Color(1, 0.5, 0, 1)
	burst.add_point(end_point + Vector2(-10, 0))
	burst.add_point(end_point + Vector2(10, 0))
	burst.add_point(end_point + Vector2(0, -10))
	burst.add_point(end_point + Vector2(0, 10))
	add_child(burst)
	
	var burst_tween = create_tween()
	burst_tween.tween_property(burst, "modulate:a", 0.0, 0.3)
	burst_tween.tween_callback(burst.queue_free)
	
	print("Player teleported from ", start_point, " to ", end_point)
	
	emit_signal("graph_finished", end_point)
	
func _get_result() -> Dictionary:
	var error_msg = ""
	var f0_value = null
	
	if user_expression.strip_edges() != "":
		var fixed = user_expression.replace("^", "**")
		var eval = FunctionEvaluator.new(fixed)
		if eval.expression:
			f0_value = eval.evaluate(0.0)
	
	if not is_valid:
		if has_asymptote:
			error_msg = "Function has asymptote at 0 but will still work"
		else:
			if f0_value != null and not is_nan(f0_value):
				var rounded = round(f0_value * 100) / 100.0
				error_msg = "Function must pass through (0,0)\nWhen x = 0, y = " + str(rounded)
			else:
				error_msg = "Function must pass through (0,0)"
	
	return {
		"valid": is_valid,
		"has_collision": has_collision,
		"collision_point": Vector2.ZERO,
		"error": error_msg,
		"has_asymptote": has_asymptote,
		"f0_value": f0_value
	}

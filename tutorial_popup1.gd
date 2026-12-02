extends CanvasLayer

@onready var panel = $Panel
@onready var next_button = $Panel/NextButton
@onready var close_button = $Panel/CloseButton
@onready var text_label = $Panel/RichTextLabel
@onready var title_label = $Panel/TitleLabel

var current_page = 0
var current_pages = []

func _ready():
	var large_font_size = 22
	var title_font_size = 30
	var bold_font_size = 25
	
	title_label.bbcode_enabled = true
	title_label.add_theme_font_size_override("normal_font_size", title_font_size)
	title_label.add_theme_font_size_override("bold_font_size", title_font_size)
	title_label.add_theme_color_override("default_color", Color.BLACK)
	
	text_label.bbcode_enabled = true
	text_label.add_theme_font_size_override("normal_font_size", large_font_size)
	text_label.add_theme_font_size_override("bold_font_size", bold_font_size)
	text_label.add_theme_color_override("default_color", Color.BLACK)
	
	next_button.pressed.connect(_next_page)
	close_button.pressed.connect(_close)
	
	_style_next_button()
	_style_close_button()
	
	panel.hide()

func _style_next_button():
	var next_label = Label.new()
	next_label.text = "NEXT"
	next_label.add_theme_color_override("font_color", Color.BLACK)
	next_label.add_theme_font_size_override("font_size", 22)
	next_label.add_theme_color_override("font_shadow_color", Color.WHITE)
	next_label.add_theme_constant_override("shadow_offset_x", 1)
	next_label.add_theme_constant_override("shadow_offset_y", 1)
	next_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	next_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	next_label.anchors_preset = Control.PRESET_FULL_RECT
	next_button.add_child(next_label)

func _style_close_button():
	pass

func show_tutorial(level_id: int):
	match level_id:
		0:
			current_pages = _get_sandbox_pages()
		1:
			current_pages = _get_level1_pages()
		2:
			current_pages = _get_level2_pages()
		3:
			current_pages = _get_level3_pages()
		4:
			current_pages = _get_level4_pages()
		5:
			current_pages = _get_level5_pages()
		6:
			current_pages = _get_level6_pages()
		100:
			current_pages = _get_tutorial_pages()
		_:
			current_pages = _get_default_pages()
	
	current_page = 0
	_update_page()
	panel.show()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP

func _next_page():
	current_page += 1
	if current_page < current_pages.size():
		_update_page()
	else:
		_close()

func _update_page():
	var page = current_pages[current_page]
	title_label.text = page["title"]
	text_label.text = page["text"]

func _close():
	panel.hide()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _get_sandbox_pages():
	return [
		{
			"title": "[center]SANDBOX MODE[/center]",
			"text": "[center]Welcome to the Sandbox![/center]\n\n
			Here you can experiment with ANY function freely.\n
			Use this space to test ideas and learn graphing.\n\n
			Also look at the Gallery of unique functions!\n\n
			[color=black]Try different functions and see what happens![/color]"
		}
	]

func _get_level1_pages():
	return [
		{
			"title": "[center]LEVEL 1: BASIC MOVEMENT[/center]",
			"text": "[center]Use what you learned in the tutorial![/center]\n\n
			[b]Valid functions for this level:[/b]\n
			• [b]x[/b] - Teleport RIGHT and UP (45° diagonal)\n
			• [b]-x[/b] - Teleport RIGHT and DOWN (45° diagonal)\n
			• [b]0[/b] - Teleport STRAIGHT RIGHT (horizontal)\n\n
			[color=black]Reach the enemy at the end of the path![/color]"
		}
	]

func _get_level2_pages():
	return [
		{
			"title": "[center]LEVEL 2: CHANGING THE ANGLE[/center]",
			"text": "[center]Multiply or divide x to change the slope![/center]\n\n
			[b]Examples:[/b]\n
			• [b]2x[/b] - Steeper diagonal (2x steeper than x)\n
			• [b]0.5x[/b] - Shallower diagonal (half as steep)\n
			• [b]-2x[/b] - Steeper diagonal going DOWN\n\n
			[b]Formula:[/b] y = m × x where m is the slope\n
			Higher m = steeper line, lower m = flatter line\n\n
			[color=black]Adjust the slope to reach the enemy![/color]"
		}
	]

func _get_level3_pages():
	return [
		{
			"title": "[center]LEVEL 3: QUADRATICS (U-SHAPES)[/center]",
			"text": "[center]x² creates a U-shaped parabola![/center]\n\n
			[b]Basic examples:[/b]\n
			• [b]x^2[/b] - U-shape, goes right and up\n
			• [b]-x^2[/b] - Upside-down U (∩ shape)\n
			• [b]x^3[/b] - S-shaped curve (in relation to the x coordinate)\n\n
			[b]Changing width:[/b]\n
			• [b](x/2)^2[/b] - Wider U (divide x by 2)\n
			• [b](x*2)^2[/b] - Narrower U (multiply x by 2)\n\n
			[b]J-shape example:[/b] [b](x-2)^2 - 4[/b]\n
			or another example : [b](x-3)^2 -9[/b] Try to find the pattern\n
			This moves the U right and down!\n\n
			[color=black]Shape the parabola to reach the enemy![/color]"
		}
	]

func _get_level4_pages():
	return [
		{
			"title": "[center]LEVEL 4: LOGARITHMS (LOG)[/center]",
			"text": "[center]log(x) creates a rapid growth curve![/center]\n\n
			[b]What is log?[/b]\n
			Logarithm is the inverse of exponentiation.\n
			It grows quickly at first, then slows down.\n\n
			[b]Examples:[/b]\n
			• [b]log(x)[/b] - Starts at 0 and curves upward\n
			• [b]log(x) + 100[/b] - Same curve, shifted UP\n
			• [b]-log(x)[/b] - Flips downward (reverse 7 shape)\n\n
			[b]Important:[/b] log(x) is only defined for x > 0\n
			The graph must start at your position (0,0)!\n\n
			[color=black]Curve to reach the enemy![/color]"
		}
	]

func _get_level5_pages():
	return [
		{
			"title": "[center]LEVEL 5: SINE WAVES[/center]",
			"text": "[center]sin(x) creates flowing waves![/center]\n\n
			[b]What is sine?[/b]\n
			Sine creates smooth, repeating waves.\n
			It oscillates between -1 and 1.\n\n
			[b]Amplitude (height):[/b]\n
			• [b]3*sin(x)[/b] - Taller waves (amplitude 3)\n
			• [b]0.5*sin(x)[/b] - Shorter waves (amplitude 0.5)\n\n
			[b]Wavelength (frequency):[/b]\n
			• [b]sin(x/2)[/b] - Longer waves (stretch horizontally)\n
			• [b]sin(2*x)[/b] - Shorter waves (squeeze horizontally)\n\n
			[b]Examples:[/b]\n
			• [b]sin(x)[/b] - Standard wave\n
			• [b]2*sin(x/3)[/b] - Taller, stretched waves\n\n
			[color=black]Ride the waves to reach the enemy![/color]"
		}
	]

func _get_level6_pages():
	return [
		{
			"title": "[center]LEVEL 6: CREATIVITY[/center]",
			"text": "[center]Use EVERYTHING you've learned![/center]\n\n
			Be creative! There's no single solution.\n
			Experiment and find your own path!\n\n
			[color=black][center]Good luck![/center][/color]"
		}
	]

func _get_tutorial_pages():
	return [
		{
			"title": "[center]WELCOME TO ULTRAWAVE[/center]",
			"text": "[center]In this game, you'll use MATH FUNCTIONS to teleport across levels![/center]\n\n
			Every function creates a [b]graph[/b] - a collection of points (x, y) connected by a line.\n
			This line becomes your [b]TELEPORT PATH[/b].\n\n
			[color=black]Let's learn the basics...[/color]"
		},
		
		{
			"title": "[center]CONTROLS[/center]",
			"text": "[b]FUNCTION INPUT[/b] (Top text box)\n
			• Type your math function here\n
			• All functions are based on [b]y = f(x)[/b]\n
			• Try: [b]x[/b], [b]-x[/b], [b]x^2[/b], [b]sin(x)[/b]\n\n
			[b]LENGTH SLIDER[/b] (Below input)\n
			• Controls how FAR you teleport (50-900px)\n\n
			[b]← LEFT / RIGHT → BUTTONS[/b]\n
			• Choose your teleport direction\n\n
			[b]FIRE BUTTON[/b]\n
			• Teleport along your graph path\n\n
			[b]RIGHT-CLICK[/b] - Zoom in/out"
		},
		
		{
			"title": "[center]HOW GRAPHS WORK[/center]",
			"text": "[b]A graph is a picture of a function.[/b]\n\n
			For every [b]x[/b] value, the function gives a [b]y[/b] value:\n
			• [b]y = x[/b] → when x=1, y=1 → point (1,1)\n
			• [b]y = x[/b] → when x=2, y=2 → point (2,2)\n\n
			[b]These points connect to form a LINE.[/b]\n
			That line shows you exactly where you'll teleport!\n\n
			[color=gray]Gray line[/color] = Full function preview\n
			[color=blue]Blue line[/color] = Your teleport path"
		},
		
		{
			"title": "[center]UNDERSTANDING x AND -x[/center]",
			"text": "[b]y = x (Diagonal Line)[/b]\n
			• When x=0, y=0 → Start at you\n
			• When x=100, y=100 → Move [b]RIGHT and UP[/b]\n
			• This creates a [b]45-degree diagonal line[/b]\n\n
			[b]y = -x (Opposite Diagonal)[/b]\n
			• When x=0, y=0 → Start at you\n
			• When x=100, y=-100 → Move [b]RIGHT and DOWN[/b]\n\n
			[b]y = 0 (Flat Line)[/b]\n
			• When x=100, y=0 → Move [b]STRAIGHT RIGHT[/b]\n\n"
		},
		
		{
			"title": "[center]THE TELEPORT PATH[/center]",
			"text": "[b]You only teleport along ONE specific part:[/b]\n\n
			• The [b]colored line[/b] from your position (x=0)\n
			• Going [b]RIGHT[/b] (positive x values) OR\n
			• Going [b]LEFT[/b] (negative x values)\n\n
			[b]Example:[/b] y = 0\n
			• Going RIGHT: Points (0,0), (50,0), (100,0)...\n
			• Connected = [b]STRAIGHT HORIZONTAL LINE[/b]\n
			• You teleport [b]HORIZONTALLY RIGHT[/b]\n\n
			The [b]LENGTH SLIDER[/b] controls how far along x you go!"
		},
		
		{
			"title": "[center]TWO CRITICAL RULES[/center]",
			"text": "[b]RULE 1: MUST PASS THROUGH YOU[/b]\n
			• Your teleport MUST start at your position\n
			• This means [b]f(0) = 0[/b] (when x=0, y=0)\n
			• [color=red]Example:[/color] [b]x+1[/b] fails because when x=0, y=1\n
			[b]RULE 2: NO WALL COLLISIONS[/b]\n
			• Your path cannot go through walls\n
			• [color=orange]Orange path[/color] = Hits a wall!\n
			• [color=blue]Blue path[/color] = Safe to teleport!\n\n
			[color=black]💡 Different functions create different shapes![/color]"
		},
		
		{
			"title": "[center]TUTORIAL CHALLENGE[/center]",
			"text": "[b]YOUR MISSION:[/b]\n\n
			1. Type [b]0[/b] in the function input\n
			2. Set direction to [b]RIGHT[/b] (blue button)\n
			3. Make sure path is [color=blue]BLUE[/color]\n
			4. Press [color=red]FIRE BUTTON[/color]\n
			5. Watch yourself teleport [b]HORIZONTALLY RIGHT[/b]!\n\n
			[b]Try these on your own:[/b]\n
			• Type [b]x[/b] → Watch the diagonal!\n
			• Type [b]-x[/b] → Watch the opposite diagonal!\n\n
			[color=black][center]The graph shows your path BEFORE you teleport![/center][/color]"
		}
	]

func _get_default_pages():
	return [
		{
			"title": "[center]LEVEL INFO[/center]",
			"text": "[center]No tutorial available for this level.[/center]\n\n
			Use your graphing skills to reach the enemy!\n\n
			[color=black]Good luck![/color]"
		}
	]

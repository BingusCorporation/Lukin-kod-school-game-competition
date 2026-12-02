extends CanvasLayer

@onready var panel = $Panel
@onready var display_text = $Panel/RichTextLabel
@onready var prev_button = $Panel/PrevButton
@onready var next_button = $Panel/NextButton
@onready var close_button = $Panel/CloseButton

var current_index = 0
var is_open = false

# Reference to the gallery button in Sandbox
var gallery_button_ref = null

var functions = [
	{
		"name": "Bouncing Ball",
		"function": "abs(sin(x))",
		"scaled": "abs(sin(x/20))*20",
		"explanation": "[b]Normal:[/b] abs(sin(x)) - Small, tight bounces\n\n"
		+ "[b]Scaled:[/b] abs(sin(x/20))*20 - Large, visible bounces\n\n"
		+ "• Always positive, bouncing between 0 and 1 (or 0 to 20 scaled)\n"
		+ "• Each 'bounce' is a rounded hill\n"
		+ "• Like a ball bouncing on the ground\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Creates a series of smooth hills"
	},
	{
		"name": "Square Wave",
		"function": "round(sin(x))",
		"scaled": "round(sin(x/15))*15",
		"explanation": "[b]Normal:[/b] round(sin(x)) - Sharp jumps at -1,0,1\n\n"
		+ "[b]Scaled:[/b] round(sin(x/15))*15 - Visible jumps at -15,0,15\n\n"
		+ "• Jumps sharply between values\n"
		+ "• No smooth transitions, just sudden changes\n"
		+ "• Like flipping a switch on and off\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Creates stair-step teleportation"
	},
	{
		"name": "Absolute Value",
		"function": "abs(x)",
		"scaled": "abs(x)",
		"explanation": "[b]Normal & Scaled:[/b] abs(x) - V-shaped path\n\n"
		+ "• For x≥0, it's a straight diagonal line\n"
		+ "• Creates a sharp V-shape at x=0\n"
		+ "• Each unit right = one unit up\n\n"
		+ "[color=#B8860B]➤ Try:[/color] A straight diagonal line"
	},
	{
		"name": "Growing Wave (Cone)",
		"function": "x * sin(x)",
		"scaled": "x/10 * sin(x/10)*5",
		"explanation": "[b]Normal:[/b] x * sin(x) - Grows slowly\n\n"
		+ "[b]Scaled:[/b] (x/10) * sin(x/10) * 50 - Visible cone shape\n\n"
		+ "• Amplitude increases with x\n"
		+ "• Forms a cone-like expanding shape\n"
		+ "• Waves get taller as you go right\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Dramatic expanding spiral"
	},
	{
		"name": "Damped Wave",
		"function": "sin(x) / x",
		"scaled": "sin(x/) / (x/10) * 200",
		"explanation": "[b]Normal:[/b] sin(x)/x - Fades very quickly\n\n"
		+ "[b]Scaled:[/b] sin(x/10)/(x/10)*20 - Visible fading wave\n\n"
		+ "• Starts at height 1 (or 20 scaled)\n"
		+ "• Each peak is smaller than the last\n"
		+ "• Fades out as x increases\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Fading ripple effect"
	},
	{
		"name": "Staircase",
		"function": "floor(x/50)",
		"scaled": "floor(x/100)*50",
		"explanation": "[b]Normal:[/b] floor(x/50) - Steps every 50 units\n\n"
		+ "[b]Scaled:[/b] floor(x/100)*50 - Larger visible steps\n\n"
		+ "• Stays flat for a set distance\n"
		+ "• Jumps up 1 unit each time (or 50 scaled)\n"
		+ "• Creates perfect platforms\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Teleport from platform to platform"
	},
	{
		"name": "Square Root",
		"function": "sqrt(x)",
		"scaled": "sqrt(x*5)*4",
		"explanation": "[b]Normal:[/b] sqrt(x) - Slow increase\n\n"
		+ "[b]Scaled:[/b] sqrt(x*5)*4 - More visible curve\n\n"
		+ "• Increases rapidly at first\n"
		+ "• Gradually flattens out\n"
		+ "• Perfect for smooth acceleration\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Short, controlled teleports"
	},
	{
		"name": "Sine Squared",
		"function": "sin(x)^2",
		"scaled": "sin(x/15)^2 * 30",
		"explanation": "[b]Normal:[/b] sin²(x) - Tiny pulses between 0-1\n\n"
		+ "[b]Scaled:[/b] sin²(x/15)*30 - Large visible pulses\n\n"
		+ "• Always between 0 and 1 (or 0-30 scaled)\n"
		+ "• No negative values\n"
		+ "• Each pulse is a smooth hump\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Heartbeat-like pulses"
	},
	{
		"name": "Cubic Curve",
		"function": "x^3",
		"scaled": "(x/20)^3",
		"explanation": "[b]Normal:[/b] x³ - Very steep, hard to see\n\n"
		+ "[b]Scaled:[/b] (x/20)³ * 200 - Gentle visible curve\n\n"
		+ "• S-shaped curve through (0,0)\n"
		+ "• Gets steeper as x increases\n"
		+ "• Negative for x<0, positive for x>0\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Dramatic acceleration upward"
	},
	{
		"name": "Wobble Line",
		"function": "x + sin(x)",
		"scaled": "x/2 + sin(x/10)*15",
		"explanation": "[b]Normal:[/b] x + sin(x) - Subtle wobble\n\n"
		+ "[b]Scaled:[/b] x/5 + sin(x/10)*15 - Clear zigzag pattern\n\n"
		+ "• Mostly moves diagonally upward\n"
		+ "• Adds a sine wave wobble on top\n"
		+ "• Like walking in a zigzag pattern\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Diagonal with side-to-side movement"
	},
	{
		"name": "Parabola with Ripple",
		"function": "x^2 + sin(x*5)",
		"scaled": "(x/10)^2 * 30 + sin(x/2)*10",
		"explanation": "[b]Normal:[/b] x² + sin(5x) - Tiny ripples\n\n"
		+ "[b]Scaled:[/b] (x/10)²*30 + sin(x/2)*10 - Visible bumps\n\n"
		+ "• Main path follows a parabola\n"
		+ "• Sine waves add texture on top\n"
		+ "• Creates a bumpy U-shape\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Smooth curve with tiny waves"
	},
	{
		"name": "Heartbeat Monitor",
		"function": "abs(sin(x)) * sin(x*20)",
		"scaled": "abs(sin(x/20))*30 * sin(x*2)*5",
		"explanation": "[b]Normal:[/b] |sin(x)| × sin(20x) - Very fast, tiny\n\n"
		+ "[b]Scaled:[/b] |sin(x/20)|*30 × sin(2x)*5 - Visible beats\n\n"
		+ "• Slow envelope shapes the beat\n"
		+ "• Fast oscillation creates the beep\n"
		+ "• Like an EKG heart monitor\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Medical monitor style pulses"
	},
	{
		"name": "Accelerating Wave",
		"function": "x^2 * sin(x)",
		"scaled": "(x/15)^2 * sin(x/8)",
		"explanation": "[b]Normal:[/b] x² × sin(x) - Explosive, hard to see\n\n"
		+ "[b]Scaled:[/b] (x/15)²×100 × sin(x/8)×5 - Controlled growth\n\n"
		+ "• Amplitude grows quadratically\n"
		+ "• Much faster growth than x × sin(x)\n"
		+ "• Waves get dramatically taller\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Violent expanding oscillations"
	},
	{
		"name": "Roller Coaster",
		"function": "sin(x) + sin(x*3)/3",
		"scaled": "sin(x/15)*40 + sin(x*0.6)*13",
		"explanation": "[b]Normal:[/b] sin(x) + sin(3x)/3 - Small complex wave\n\n"
		+ "[b]Scaled:[/b] sin(x/15)*40 + sin(x*0.6)*13 - Big visible pattern\n\n"
		+ "• Combines two sine waves\n"
		+ "• Adds harmonic overtones\n"
		+ "• Creates a bumpy, interesting shape\n\n"
		+ "[color=#B8860B]➤ Try:[/color] Complex, repeating pattern"
	}
]

func _ready():
	# Set default text color to black
	display_text.add_theme_color_override("default_color", Color.BLACK)
	
	# Connect buttons
	prev_button.pressed.connect(_prev_function)
	next_button.pressed.connect(_next_function)
	close_button.pressed.connect(_close_gallery)
	
	# Enable BBCode for rich text
	display_text.bbcode_enabled = true
	
	# Hide panel initially
	panel.hide()

func set_gallery_button(button):
	gallery_button_ref = button
	if gallery_button_ref:
		gallery_button_ref.pressed.connect(_toggle_gallery)

func _toggle_gallery():
	if is_open:
		_close_gallery()
	else:
		_open_gallery()

func _open_gallery():
	current_index = 0
	_update_display()
	panel.show()
	is_open = true

func _close_gallery():
	panel.hide()
	is_open = false

func _prev_function():
	current_index = (current_index - 1 + functions.size()) % functions.size()
	_update_display()

func _next_function():
	current_index = (current_index + 1) % functions.size()
	_update_display()

func _update_display():
	var func_data = functions[current_index]
	display_text.text = "[center][b][color=#B8860B]" + func_data["name"] + "[/color][/b]\n\n"
	display_text.text += "[b]Original:[/b] [color=#000080]f(x) = " + func_data["function"] + "[/color]\n"
	display_text.text += "[b]Scaled:[/b] [color=#000080]f(x) = " + func_data["scaled"] + "[/color]\n\n"
	display_text.text += func_data["explanation"] + "[/center]"

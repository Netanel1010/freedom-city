extends RefCounted

const DEFAULTS = {
	"forward":KEY_W, "back":KEY_S, "left":KEY_A, "right":KEY_D, "sprint":KEY_SHIFT,
	"jump":KEY_SPACE, "act":KEY_E, "ride":KEY_F, "camera":KEY_C, "map":KEY_M,
	"bag":KEY_TAB, "crouch":KEY_CTRL, "walk":KEY_ALT, "lights":KEY_L, "lives":KEY_P,
	"fps":KEY_F3, "festival":KEY_J,"craft":KEY_B,"stats":KEY_F4
}
var keys = DEFAULTS.duplicate()
var cfg = {"text":100,"assist":false,"auto_mode":1,"target":60,"he":true, "look":1.0, "quality":2,"scale":1.0,"limit":0,"sync":true,"show_fps":true,
	"master":.9,"weather":.7,"vehicles":.7,"shadow":2,"music":0.45,"effects":0.75,"ambient":0.5,"fullscreen":false,"motion":true,"detail":false}
var path = "user://options.cfg"

func load_options():
	var file = ConfigFile.new()
	if file.load(path) == OK:
		if not file.has_section_key("options","auto_mode"): cfg.auto_mode=0
		for id in cfg:
			var v = file.get_value("options",id,cfg[id])
			if typeof(v) == typeof(cfg[id]):
				cfg[id] = v
		for id in keys:
			var code = file.get_value("keys",id,keys[id])
			if typeof(code) == TYPE_INT and code > 0:
				keys[id] = code
		# Older profiles can already use J for another physical action.
		if not file.has_section_key("keys","festival"):
			var assigned=keys.duplicate()
			assigned.erase("festival")
			var previous=assigned.values()
			for candidate in [KEY_J,KEY_K,KEY_H,KEY_B,KEY_N,KEY_V,KEY_Y,KEY_T,KEY_X,KEY_U,KEY_I,KEY_O,KEY_R,KEY_Z,KEY_Q,KEY_G,KEY_F4]:
				if not previous.has(candidate):
					keys.festival=candidate
					break
		for id in ["craft","stats"]:
			if file.has_section_key("keys",id):continue
			var used=keys.duplicate()
			used.erase(id)
			for code in [keys[id],KEY_K,KEY_Y,KEY_U,KEY_H,KEY_G,KEY_R,KEY_T,KEY_F6,KEY_F7,KEY_F8]:
				if not used.values().has(code):
					keys[id]=code
					break
	if not cfg.text in [100,115,130]: cfg.text=100
	cfg.quality = clampi(cfg.quality,-2,3)
	cfg.auto_mode=clampi(cfg.auto_mode,0,2)
	if not cfg.target in [0,30,60,120,144,165]:cfg.target=60
	cfg.shadow = clampi(cfg.shadow,0,3)
	apply_keys()

func save_options():
	var file = ConfigFile.new()
	for id in cfg:
		file.set_value("options",id,cfg[id])
	for id in keys:
		file.set_value("keys",id,keys[id])
	file.save(path)

func bind(id,code):
	for other in keys:
		if keys[other] == code:
			keys[other] = keys[id]
			break
	keys[id] = code
	apply_keys()
	save_options()

func apply_keys():
	for id in keys:
		if not InputMap.has_action(id):
			InputMap.add_action(id)
		InputMap.action_erase_events(id)
		var ev = InputEventKey.new()
		ev.physical_keycode = keys[id]
		InputMap.action_add_event(id,ev)

	for i in 4:
		var stick=InputEventJoypadMotion.new()
		stick.axis=JOY_AXIS_LEFT_X if i<2 else JOY_AXIS_LEFT_Y
		stick.axis_value=-1. if i%2==0 else 1.
		InputMap.action_add_event(["left","right","forward","back"][i],stick)
	for id in ["jump","sprint"]:
		var button=InputEventJoypadButton.new()
		button.button_index=JOY_BUTTON_A if id=="jump" else JOY_BUTTON_LEFT_SHOULDER
		InputMap.action_add_event(id,button)

func key(id):
	return OS.get_keycode_string(keys[id]).to_upper()

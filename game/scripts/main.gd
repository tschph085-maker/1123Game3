extends Node3D
const Rules = preload("res://scripts/rules.gd")
const SAVE_PATH = "user://daxi-v1.json"
const UNIT_NAMES = ["零用錢規劃桌", "老街採買趣", "小老闆收銀台", "突發狀況"]
const COLORS = {"ink": Color("493c32"), "paper": Color("fff5df"), "sage": Color("647e62"), "brick": Color("b55e40"), "gold": Color("e8b650"), "muted": Color("786c59")}
var data: Dictionary
var wallet = {"need":200, "want":150, "save":100, "emergency":50}
var initial_wallet = wallet.duplicate()
var scores = [0,0,0,0]
var completed = 0
var buyer_index = 0
var buyer_classified = false
var buyer_class_attempted = false
var buyer_decision_attempted = false
var buyer_purchased = false
var buyer_resolved = false
var customer_index = 0
var checkout_attempted = false
var checkout_correct = [false,false,false]
var selected_advice = ""
var emergency_index = 0
var emergency_attempted = false
var emergency_resolved = false
var emergency_paid = false
var ledger: Array = []
var events: Array = []
var started = false
var muted = true
var reduce_motion = false
var modal_open = false
var finished = false
var left_down = false
var right_down = false
var clock_t = 0.0
var player: Node3D
var player_visual: Node3D
var camera: Camera3D
var ui: Control
var hud: VBoxContainer
var objective: Label
var wallet_labels: Array = []
var route_buttons: Array = []
var score_label: Label
var badge_label: Label
var interact_button: Button
var shade: ColorRect
var modal: PanelContainer
var dialog: VBoxContainer
var body: VBoxContainer
var footer: HBoxContainer
var feedback: Label
var title_label: Label
var budget_inputs: Array = []
var total_input: SpinBox
var change_input: SpinBox
var advice_buttons: Array = []
var music: AudioStreamPlayer
var chime: AudioStreamPlayer
var sign_labels: Array = []
var save_enabled = true
var last_saved = false
var resume_available = false

func _ready():
	data = JSON.parse_string(FileAccess.get_file_as_string("res://assets/questions.json"))
	# Visit shops in street order: tofu/water, toys, woodwork, return ticket.
	var original = data.products.duplicate()
	data.products = [original[0], original[3], original[1], original[2], original[4]]
	make_world()
	make_ui()
	make_audio()
	resume_available = FileAccess.file_exists(SAVE_PATH)
	show_welcome()

func style(bg: Color, border: Color = Color.TRANSPARENT, radius: int = 18) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2 if border.a > 0 else 0)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 14
	s.content_margin_bottom = 14
	s.shadow_color = Color(0.22,0.16,0.1,0.14)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0,5)
	return s

func label(text: String, size: int = 26, color: Color = COLORS.ink) -> Label:
	var n = Label.new()
	n.text = text
	n.add_theme_font_size_override("font_size", size)
	n.add_theme_color_override("font_color", color)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return n

func button(text: String, action: Callable, primary: bool = false) -> Button:
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0,62)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 25)
	b.add_theme_color_override("font_color", Color("fff9ec") if primary else COLORS.ink)
	b.add_theme_color_override("font_hover_color", COLORS.ink)
	b.add_theme_color_override("font_disabled_color", Color("655b4e"))
	b.add_theme_color_override("font_focus_color", Color("fff9ec") if primary else COLORS.ink)
	b.add_theme_stylebox_override("normal", style(COLORS.sage if primary else Color("f4e6ca"), Color("ddccb1"),12))
	b.add_theme_stylebox_override("hover", style(Color("ecd8ad"), COLORS.brick,12))
	b.add_theme_stylebox_override("pressed", style(Color("d2b785"), COLORS.brick,12))
	b.add_theme_stylebox_override("focus", style(Color(0,0,0,0), COLORS.brick,12))
	b.add_theme_stylebox_override("disabled", style(Color("eee6d6"), Color.TRANSPARENT,12))
	b.pressed.connect(action)
	return b

func panel(parent: Node, bg: Color = COLORS.paper) -> PanelContainer:
	var p = PanelContainer.new()
	p.add_theme_stylebox_override("panel", style(bg))
	parent.add_child(p)
	return p

func box(parent: Node, horizontal: bool = false, gap: int = 12) -> BoxContainer:
	var b: BoxContainer = HBoxContainer.new() if horizontal else VBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(b)
	return b

func make_world():
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("dce5d2")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("fff0d3")
	e.ambient_light_energy = 0.22
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.environment = e
	add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55,-30,-20)
	sun.light_color = Color("fff8ed")
	sun.light_energy = 0.48
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45
	add_child(sun)
	var town = load("res://assets/town.glb").instantiate()
	add_child(town)
	mesh_box(Vector3(12,-0.18,1), Vector3(65,.35,20), Color("ddc9a5"))
	mesh_box(Vector3(12,.02,0),Vector3(65,.08,5),Color("f1dfbc"))
	for i in range(-16,43):
		mesh_box(Vector3(i,.011,4.5),Vector3(.025,.03,3.8),Color("cdb895"))
	# Layered silhouettes behind the paper buildings.
	for i in range(11):
		var hill = MeshInstance3D.new()
		var sphere = SphereMesh.new()
		sphere.radius = 6.0
		sphere.height = 12.0
		hill.mesh = sphere
		hill.scale = Vector3(1.6,.6,.15)
		hill.position = Vector3(i*7-18,0,-8)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color("b7c6a4") if i%2 else Color("c7d1b3")
		mat.roughness = 1.0
		hill.material_override = mat
		add_child(hill)
	player = Node3D.new()
	player.position = Vector3(-10,.08,3.5)
	add_child(player)
	player_visual = load("res://assets/child.glb").instantiate()
	player.add_child(player_visual)
	# Shopkeeper and guide are original child-motif paper figures.
	for x in [6.0,30.0]:
		var npc = load("res://assets/child.glb").instantiate()
		npc.position = Vector3(x,.1,2.2)
		npc.scale = Vector3.ONE * 1.06
		add_child(npc)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 12.5
	camera.position = Vector3(-5,9.5,18)
	add_child(camera)
	camera.look_at(Vector3(-5,2.0,0))
	camera.current = true
	var positions = [-6,6,18,30,36]
	var names = ["零用錢規劃桌", "大溪豆干老店", "童玩柑仔店", "木藝文創小舖", "平安集合處"]
	for i in range(positions.size()):
		var s = Label3D.new()
		s.text = names[i]
		s.font = load("res://assets/NotoSansTC.ttf")
		s.font_size = 72
		s.pixel_size = .006
		s.position = Vector3(positions[i],4.0,.3)
		s.modulate = Color("fff6df")
		s.outline_modulate = Color("674331")
		s.outline_size = 12
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(s)
		sign_labels.append(s)

func mesh_box(pos: Vector3, dimensions: Vector3, color: Color):
	var m = MeshInstance3D.new()
	var shape = BoxMesh.new()
	shape.size = dimensions
	m.mesh = shape
	m.position = pos
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1
	m.material_override = mat
	add_child(m)

func make_ui():
	var layer = CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var theme = Theme.new()
	theme.default_font = load("res://assets/NotoSansTC.ttf")
	theme.default_font_size = 25
	ui.theme = theme
	layer.add_child(ui)
	hud = VBoxContainer.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hud.offset_left = 24
	hud.offset_top = 18
	hud.offset_right = -24
	hud.add_theme_constant_override("separation",12)
	ui.add_child(hud)
	var top_panel = panel(hud)
	var top = box(top_panel,true)
	var brand = box(top)
	brand.add_child(label("大溪老街理財小當家",32))
	brand.add_child(label("零用錢大冒險  /  紙雕老街學習之旅",19,COLORS.muted))
	score_label = label("總分 0 / 100",25)
	score_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	score_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	score_label.custom_minimum_size.x = 185
	score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(score_label)
	var sound = button("聲音：關", func():
		muted = not muted
		music.stream_paused = muted
		chime.volume_db = -80 if muted else -16
		(sound_button() as Button).text = "聲音：關" if muted else "聲音：開"
	)
	sound.name = "SoundToggle"
	sound.custom_minimum_size.x = 150
	sound.size_flags_horizontal = Control.SIZE_SHRINK_END
	top.add_child(sound)
	var help = button("玩法",show_help)
	help.custom_minimum_size.x = 100
	help.size_flags_horizontal = Control.SIZE_SHRINK_END
	top.add_child(help)
	var wallet_row = box(hud,true,10)
	var names = ["吃喝交通・需要","紀念品玩具・想要","存起來・儲蓄","緊急預備金"]
	var colors = [Color("e6eddc"),Color("f4ded0"),Color("f9e8b8"),Color("dce9e0")]
	for i in range(4):
		var card = panel(wallet_row,colors[i])
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var content = box(card)
		content.add_theme_constant_override("separation",0)
		content.add_child(label(names[i],20))
		var amount = label("—",28)
		content.add_child(amount)
		wallet_labels.append(amount)
	objective = label("歡迎來到大溪老街",25)
	var task = panel(hud,Color("fff3d8"))
	task.add_child(objective)
	# Bottom navigation stays above safe-area controls.
	var bottom = VBoxContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 24
	bottom.offset_right = -24
	bottom.offset_top = -184
	bottom.offset_bottom = -18
	bottom.add_theme_constant_override("separation",12)
	ui.add_child(bottom)
	var controls = box(bottom,true)
	var left = button("向左",func():pass)
	left.custom_minimum_size = Vector2(140,70)
	left.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left.button_down.connect(func():left_down=true)
	left.button_up.connect(func():left_down=false)
	controls.add_child(left)
	var right = button("向右",func():pass)
	right.custom_minimum_size = Vector2(140,70)
	right.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	right.button_down.connect(func():right_down=true)
	right.button_up.connect(func():right_down=false)
	controls.add_child(right)
	badge_label = label("尚未取得徽章",20)
	badge_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	controls.add_child(badge_label)
	interact_button = button("走近攤位",interact,true)
	interact_button.custom_minimum_size.x = 280
	interact_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	controls.add_child(interact_button)
	var route = box(bottom,true,8)
	for i in range(4):
		var b = button("%d  %s" % [i+1,UNIT_NAMES[i]],func():show_unit_info(i))
		b.add_theme_font_size_override("font_size",21)
		b.custom_minimum_size.y = 56
		route.add_child(b)
		route_buttons.append(b)
	shade = ColorRect.new()
	shade.color = Color(0.17,.15,.11,.38)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(shade)
	modal = PanelContainer.new()
	modal.add_theme_stylebox_override("panel",style(COLORS.paper,COLORS.gold,24))
	modal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	modal.offset_left = -550
	modal.offset_right = 550
	modal.offset_top = -365
	modal.offset_bottom = 365
	ui.add_child(modal)
	dialog = VBoxContainer.new()
	dialog.add_theme_constant_override("separation",14)
	modal.add_child(dialog)
	title_label = label("",34,COLORS.brick)
	dialog.add_child(title_label)
	var line = HSeparator.new()
	dialog.add_child(line)
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dialog.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",18)
	scroll.add_child(body)
	feedback = label("",23)
	feedback.custom_minimum_size.y = 74
	dialog.add_child(feedback)
	footer = HBoxContainer.new()
	footer.add_theme_constant_override("separation",12)
	dialog.add_child(footer)
	update_hud()

func sound_button() -> Node:
	return ui.find_child("SoundToggle",true,false)

func make_audio():
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/oldstreet.wav")
	(music.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	(music.stream as AudioStreamWAV).loop_end = 352800
	music.volume_db = -25
	add_child(music)
	chime = AudioStreamPlayer.new()
	chime.stream = load("res://assets/chime.wav")
	chime.volume_db = -80
	add_child(chime)

func clear_box(node: Node):
	for n in node.get_children():
		node.remove_child(n)
		n.queue_free()

func open_dialog(title: String):
	modal_open = true
	left_down = false
	right_down = false
	shade.show()
	modal.show()
	clear_box(body)
	clear_box(footer)
	title_label.text = title
	feedback.text = ""
	feedback.add_theme_color_override("font_color",COLORS.ink)
	var sc = body.get_parent() as ScrollContainer
	sc.scroll_vertical = 0

func close_dialog():
	modal.hide()
	shade.hide()
	modal_open = false
	update_hud()
	if started: save_game()

func note(text: String, correct: bool = false):
	feedback.text = text
	feedback.add_theme_color_override("font_color",COLORS.sage if correct else COLORS.brick)
	if correct and not muted: chime.play()

func add_text(text: String, size: int = 26):
	body.add_child(label(text,size))

func footer_button(text: String, action: Callable, primary: bool = true):
	footer.add_child(button(text,action,primary))

func show_welcome():
	open_dialog("歡迎！今天，你是理財小當家")
	add_text("帶著 500 元虛擬零用錢，走進紙雕大溪老街。",32)
	add_text("先分錢袋，再逛豆干店、童玩店與木藝小舖；\n當一回小老闆，也練習照顧突發的需要。")
	var p = panel(body,Color("e7eddc"))
	p.add_child(label("四站任務・四枚徽章・一張學習證書\n不用比快，也沒有倒數。看懂理由，比猜答案重要。",26))
	add_text("電腦：左右方向鍵移動，空白鍵或 Enter 與攤位互動。\n平板：按住「向左／向右」，走近後點「看看攤位」。",24)
	add_text("所有價格與金錢均為教學設定，沒有真實交易。",21)
	footer_button("開始老街冒險",func():
		started=true
		music.play()
		music.stream_paused=muted
		close_dialog()
	)
	if resume_available: footer_button("繼續上次進度",resume_game,false)
	feedback.text = "不用輸入姓名；進度只保存在這台裝置的瀏覽器或本機。"

func show_help():
	open_dialog("慢慢探索，想清楚再決定")
	add_text("移動：左右方向鍵或畫面下方按鈕。\n互動：走近任務地點，按空白鍵、Enter 或「看看攤位」。")
	add_text("每站 25 分，總分 100 分。預算站以合理分配完成得分；\n後三站記錄第一次作答，答錯可以看解釋後重新練習。")
	add_text("買家每項：分類 2 分、購物決策 3 分。\n賣家六題：總價 1 分、找零 1 分、建議 2 分，全部完成再得 1 分。\n突發狀況五題：每題 5 分。重試不會重複加分。",24)
	add_text("「學習進度 100%」表示四站都完成修正，\n不代表第一次作答全對，也不是正式學力測驗。",24)
	var r = box(body,true)
	r.add_child(button("減少動態：%s" % ("開" if reduce_motion else "關"),func():reduce_motion=not reduce_motion;show_help()))
	r.add_child(button("查看收支紀錄",show_ledger))
	footer_button("回到遊戲",func():
		if not started:show_welcome()
		else:close_dialog()
	)
	footer_button("重新開始",confirm_reset,false)

func confirm_reset():
	open_dialog("要重新開始這趟旅程嗎？")
	add_text("會清除這台裝置上的本次分數、錢袋與徽章，重新領取 500 元虛擬零用錢。")
	footer_button("保留進度，回去",show_help)
	footer_button("確認重新開始",func():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		get_tree().reload_current_scene()
	,false)

func show_ledger():
	open_dialog("我的老街收支紀錄")
	add_text("起始 500 元；存錢是保留金錢，不是已經花掉。",24)
	if ledger.is_empty():add_text("還沒有支出。完成預算後，購物會一筆一筆記在這裡。")
	for entry in ledger:
		add_text("%s  −%d 元（%s）" % [entry.name,int(entry.amount),entry.pocket],24)
	add_text("支出 %d 元＋剩餘 %d 元＝500 元" % [spent_total(),wallet_total()],28)
	footer_button("回到遊戲",close_dialog)

func target_x() -> float:
	if completed == 0:return -6.0
	if completed == 1:return [6.0,6.0,18.0,30.0,36.0][mini(buyer_index,4)]
	if completed == 2:return 30.0
	return 36.0

func update_hud():
	if not is_instance_valid(score_label):return
	score_label.text = "總分 %d / 100" % Rules.sum_scores(scores)
	for i in range(4):
		wallet_labels[i].text = "%d 元" % int(wallet[Rules.BUDGET_KEYS[i]]) if started else "待分配"
		var state = "已完成" if i<completed else ("進行中" if i==completed else "尚未解鎖")
		route_buttons[i].text = "%d %s・%s" % [i+1,UNIT_NAMES[i],state]
		if i<completed: route_buttons[i].text += " %d分" % int(scores[i])
	badge_label.text = "徽章：" + ("尚未取得" if completed==0 else "・".join(Rules.BADGES.slice(0,completed)))
	if finished:
		objective.text = "四站完成！你已學會規劃、判斷、找零與求助。"
		return
	var task = "前往零用錢規劃桌，分好四個錢袋。"
	if completed==1:task = "前往%s：%s（%d/5）" % [data.products[buyer_index].shop,data.products[buyer_index].name,buyer_index+1]
	elif completed==2:task="前往木藝小舖收銀台，接待第 %d 位客人（共6位）。" % (customer_index+1)
	elif completed==3:task="前往平安集合處，練習突發狀況的五個決定。"
	objective.text = "目前任務  /  " + task

func _process(delta):
	clock_t += delta
	if not is_instance_valid(player):return
	if started and not modal_open:
		var direction = float(right_down or Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D)) - float(left_down or Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A))
		player.position.x = clampf(player.position.x+direction*6.5*delta,-12,38)
		player_visual.position.y = absf(sin(clock_t*9))*.08 if direction!=0 and not reduce_motion else 0.0
		player_visual.rotation_degrees.y = -18*direction
	var camera_x = clampf(player.position.x+2,-5,32)
	camera.position.x = lerpf(camera.position.x,camera_x,1.0 if reduce_motion else minf(delta*4,1))
	camera.look_at(Vector3(camera.position.x,2,0))
	if started:
		var near = absf(player.position.x-target_x()) < 2.1
		interact_button.disabled = not near or modal_open
		interact_button.text = ("查看學習證書" if finished else "看看攤位") if near else ("往右走到任務地點" if target_x()>player.position.x else "往左走到任務地點")

func _unhandled_key_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE,KEY_ENTER] and started and not modal_open:interact()
		if event.keycode==KEY_ESCAPE and started:
			if not modal_open:show_help()

func interact():
	if not started or modal_open or absf(player.position.x-target_x())>=2.1:return
	if finished:show_certificate()
	elif completed==0:show_budget()
	elif completed==1:show_buyer()
	elif completed==2:show_checkout()
	else:show_emergency()

func show_unit_info(index: int):
	if not started:return
	if index==completed and not finished:
		if absf(player.position.x-target_x())<2.1:interact()
		else:
			open_dialog("走到攤位，開始下一步")
			add_text(objective.text)
			add_text("沿著老街向%s走；地點招牌會指引你。" % ("右" if target_x()>player.position.x else "左"))
			footer_button("我知道了，去逛老街",close_dialog)
	elif index<completed:
		open_dialog("%s徽章・已完成" % Rules.BADGES[index])
		add_text("%s：%d / 25 分" % [UNIT_NAMES[index],scores[index]],32)
		add_text(["先存後花，把需要、想要與意外都安排好。","看情境分需要與想要，花費不能超過對應錢袋。","商品總價加起來；付的錢減掉總價就是找零。","意外時先顧安全，用緊急金，並找可信任的大人。 "][index])
		footer_button("回到老街",close_dialog)
		if finished:footer_button("查看證書",show_certificate,false)
	else:
		open_dialog("下一枚徽章，等你來解鎖")
		add_text("先完成目前單元的所有互動，再取得徽章與解鎖下一站。\n可以慢慢思考，不用趕時間。")
		footer_button("繼續目前任務",close_dialog)

func number_input(value: int, maximum: int = 500, step: int = 1) -> SpinBox:
	var n = SpinBox.new()
	n.min_value=0
	n.max_value=maximum
	n.step=step
	n.value=value
	n.custom_minimum_size=Vector2(200,64)
	n.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	n.add_theme_font_size_override("font_size",32)
	n.get_line_edit().add_theme_font_size_override("font_size",32)
	n.get_line_edit().add_theme_color_override("font_color",COLORS.ink)
	n.get_line_edit().add_theme_color_override("font_uneditable_color",COLORS.muted)
	n.get_line_edit().add_theme_color_override("caret_color",COLORS.ink)
	n.get_line_edit().add_theme_stylebox_override("normal",style(Color("fffaf0"),Color("b8a78d"),10))
	n.get_line_edit().add_theme_stylebox_override("focus",style(Color("fffaf0"),COLORS.brick,10))
	n.get_line_edit().alignment=HORIZONTAL_ALIGNMENT_CENTER
	n.get_line_edit().virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_NUMBER
	return n

func show_budget():
	open_dialog("第 1 站  /  老街零用錢規劃桌")
	add_text("你有 500 元，請全部分到四個錢袋（100%）。",29)
	add_text("先保留：午餐 70＋水 30＋車票 80＝需要 180 元。\n本次練習另留：儲蓄至少 50 元、緊急金至少 40 元。\n這是遊戲任務條件，並不是每個家庭唯一正確的比例。",24)
	budget_inputs.clear()
	var names=["吃喝交通・需要","紀念品玩具・想要","存起來・儲蓄","緊急預備金"]
	var grid=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",20)
	grid.add_theme_constant_override("v_separation",12)
	body.add_child(grid)
	for i in range(4):
		var p=panel(grid,[Color("e6eddc"),Color("f4ded0"),Color("f9e8b8"),Color("dce9e0")][i])
		p.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var row=box(p,true)
		row.add_child(label(names[i],24))
		var n=number_input(int(wallet[Rules.BUDGET_KEYS[i]]),500,10)
		n.custom_minimum_size.x=170
		row.add_child(n)
		budget_inputs.append(n)
		n.value_changed.connect(func(_v):update_budget_total())
	footer_button("確認分配",submit_budget)
	footer_button("回老街想一想",close_dialog,false)
	update_budget_total()

func budget_from_inputs() -> Dictionary:
	var b={}
	for i in range(4):b[Rules.BUDGET_KEYS[i]]=int(budget_inputs[i].value)
	return b

func update_budget_total():
	var b=budget_from_inputs()
	var total=0
	for n in b.values():total+=int(n)
	feedback.text="已分配 %d / 500 元（%d%%）。還可調整，按欄位可輸入數字；每次以10元分配。" % [total,int(total*100/500)]

func submit_budget():
	for n in budget_inputs:n.apply()
	var b=budget_from_inputs()
	var checks=Rules.budget_checks(b)
	if not Rules.valid_budget(b):
		var reasons=[]
		if not checks[0]:reasons.append("四袋合計需要剛好500元")
		if not checks[1]:reasons.append("吃喝交通至少180元")
		if not checks[2]:reasons.append("存起來至少50元")
		if not checks[3]:reasons.append("緊急預備金至少40元")
		note("再調整一下就好："+"；".join(reasons)+"。")
		return
	wallet=b
	initial_wallet=b.duplicate()
	scores[0]=25
	add_event("budget",b,true,25)
	complete_unit("你把500元全部安排好了！先存後花，量入為出。\n存錢能保留未來的選擇，緊急金幫助我們應付意外。")

func show_buyer():
	var p=data.products[buyer_index]
	open_dialog("第 2 站  /  買家體驗  %d / 5" % (buyer_index+1))
	var row=box(body,true,20)
	var art=panel(row,Color("eadabd"))
	art.custom_minimum_size.x=230
	var artbox=box(art)
	var symbol=label({"tofu":"豆干\n午餐盒","top":"彩繪\n木陀螺","wood":"小鹿\n木雕","water":"安全\n飲用水","ticket":"回程\n車票"}[p.art],36,COLORS.brick)
	symbol.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	artbox.add_child(symbol)
	artbox.add_child(label("教學標價 %d 元" % int(p.price),24))
	var desc=box(row)
	desc.add_child(label(p.shop,22,COLORS.sage))
	desc.add_child(label(p.name,34))
	desc.add_child(label(p.context,27))
	if not buyer_classified:
		add_text("依照現在的情境，它屬於哪一種？",27)
		var choices=box(body,true)
		choices.add_child(button("需要",func():classify("need"),true))
		choices.add_child(button("想要",func():classify("want"),true))
		feedback.text="判斷生活用途，不只看商品名稱。第一次答對得2分；可看回饋再重試。"
	elif not buyer_resolved:
		add_text("判斷完成：%s。%s" % ["需要" if p.category=="need" else "想要",p.reason],25)
		add_text("對應錢袋剩餘 %d 元；商品 %d 元。" % [int(wallet[p.category]),int(p.price)],28)
		var choices=box(body,true)
		choices.add_child(button("依預算購買",func():decide_buy(true),true))
		choices.add_child(button("先不買／延後",func():decide_buy(false)))
		feedback.text="需要的餐飲和車票已預留預算；想要可以買，也可以延後。"
	else:
		add_text(p.reason,25)
		add_text(("購買成功，支出 %d 元。" % int(p.price)) if buyer_purchased else "你決定先不買，把錢留給之後的計畫。",29)
		add_text("需要剩 %d 元・想要剩 %d 元\n儲蓄保留 %d 元・緊急金保留 %d 元" % [wallet.need,wallet.want,wallet.save,wallet.emergency],26)
		footer_button("下一個任務",next_product)
		feedback.text="本單元目前 %d / 25 分。選擇已記錄，不會重複扣款或加分。" % scores[1]
	footer_button("回到老街",close_dialog,false)

func classify(category: String):
	var p=data.products[buyer_index]
	var ok=category==p.category
	var points=0
	if not buyer_class_attempted:
		points=Rules.classify_points(ok)
		scores[1]+=points
	buyer_class_attempted=true
	add_event("classify_%d" % buyer_index,category,ok,points)
	if ok:
		buyer_classified=true
		show_buyer()
		note("判斷完成！"+p.reason,true)
	else:note("再想想："+p.reason+" 請依情境再選一次。")
	save_game()
	update_hud()

func decide_buy(buy: bool):
	var p=data.products[buyer_index]
	var enough=Rules.can_buy(wallet,p.category,int(p.price))
	var ok=(buy and enough) or (not buy and p.category=="want")
	var points=0
	if not buyer_decision_attempted:
		points=Rules.decision_points(ok)
		scores[1]+=points
	buyer_decision_attempted=true
	add_event("purchase_%d" % buyer_index,{"buy":buy,"enough":enough},ok,points)
	if not ok:
		note("錢袋不夠，先延後想要，不挪用儲蓄。" if buy else "這是今天必要的餐飲或回程費，而且已預留足夠金額。先照顧需要，再繼續旅程。")
	else:
		buyer_purchased=buy
		if buy:
			wallet=Rules.spend(wallet,p.category,int(p.price))
			ledger.append({"name":p.name,"amount":int(p.price),"pocket":"需要" if p.category=="need" else "想要"})
		buyer_resolved=true
		show_buyer()
		note("有計畫地花錢，也可以有計畫地等待。",true)
	save_game()
	update_hud()

func next_product():
	buyer_index+=1
	buyer_classified=false
	buyer_class_attempted=false
	buyer_decision_attempted=false
	buyer_purchased=false
	buyer_resolved=false
	if buyer_index>=5:
		buyer_index=4
		complete_unit("你走過豆干、童玩與木藝店，也留下回程費！\n想要不是壞事；先顧需要、確認預算，再決定買或等待。")
	else:
		close_dialog()
		if absf(player.position.x-target_x())<2.1:show_buyer()

func show_checkout():
	var c=data.customers[customer_index]
	open_dialog("第 3 站  /  小老闆收銀台  %d / 6" % (customer_index+1))
	add_text("客人：%s  /  %s  /  付給你 %d 元" % [c.name,c.items,int(c.paid)],28)
	var row=box(body,true,20)
	var tbox=box(row)
	tbox.add_child(label("商品總金額（元）",24))
	var total=0
	for n in c.prices:total+=int(n)
	total_input=number_input(total if checkout_correct[0] else 0,1000)
	total_input.editable=not checkout_correct[0]
	tbox.add_child(total_input)
	var cbox=box(row)
	cbox.add_child(label("應找回金額（元）",24))
	change_input=number_input(int(c.paid)-total if checkout_correct[1] else 0,1000)
	change_input.editable=not checkout_correct[1]
	cbox.add_child(change_input)
	var story=panel(body,Color("e7eddc"))
	story.add_child(label(c.story,26))
	add_text("你會給客人哪一個小建議？",25)
	var choices=box(body,true,12)
	advice_buttons.clear()
	for advice in ["放心買","想一想","先存錢"]:
		var b=button(advice,func():select_advice(advice),advice==selected_advice)
		b.disabled=checkout_correct[2]
		choices.add_child(b)
		advice_buttons.append(b)
	if not checkout_correct.has(false):
		add_text("總價 %d 元；%d − %d ＝ 找零 %d 元。\n%s：%s" % [total,int(c.paid),total,int(c.paid)-total,c.advice,c.reason],25)
		footer_button("下一位客人" if customer_index<5 else "完成收銀體驗",next_customer)
		feedback.text="這題已完成修正。本單元目前 %d / 25 分。" % scores[2]
	else:
		footer_button("確認總價、找零與建議",submit_checkout)
		feedback.text="總價1分、找零1分、建議2分。首次送出分別計分；修正不重複加分。"
	footer_button("回到老街",close_dialog,false)

func select_advice(advice: String):
	selected_advice=advice
	for b in advice_buttons:
		b.add_theme_stylebox_override("normal",style(COLORS.gold if b.text==advice else Color("f4e6ca"),COLORS.brick if b.text==advice else Color("ddccb1"),12))
		b.add_theme_color_override("font_color",COLORS.ink)

func submit_checkout():
	total_input.apply()
	change_input.apply()
	if selected_advice=="":
		note("先選一個給客人的建議，再一起確認。這次尚未計分。")
		return
	var c=data.customers[customer_index]
	var total=0
	for n in c.prices:total+=int(n)
	var ok=[int(total_input.value)==total,int(change_input.value)==int(c.paid)-total,selected_advice==c.advice]
	var points=0
	if not checkout_attempted:
		points=Rules.checkout_points(ok[0],ok[1],ok[2])
		scores[2]+=points
	checkout_attempted=true
	add_event("checkout_%d" % customer_index,{"total":int(total_input.value),"change":int(change_input.value),"advice":selected_advice},not ok.has(false),points)
	for i in range(3):checkout_correct[i]=checkout_correct[i] or ok[i]
	if not checkout_correct.has(false):
		show_checkout()
		note("算清楚，也幫客人想清楚了！",true)
	else:
		total_input.editable = not checkout_correct[0]
		change_input.editable = not checkout_correct[1]
		for b in advice_buttons: b.disabled = checkout_correct[2]
		var msg=[]
		if not ok[0]:msg.append("總價要把每樣商品加起來：%s" % c.items)
		if not ok[1]:msg.append("找零＝客人付款 %d 元 − 商品總價" % int(c.paid))
		if not ok[2]:msg.append(c.reason)
		note("已答對的部分會保留。再試一次："+"；".join(msg))
	save_game()
	update_hud()

func next_customer():
	customer_index+=1
	checkout_attempted=false
	checkout_correct=[false,false,false]
	selected_advice=""
	if customer_index>=6:
		customer_index=5
		scores[2]+=1
		add_event("checkout_complete",true,true,1)
		complete_unit("六位客人都接待好了！\n收銀台的錢是店家的，本單元練習不會改變你自己的零用錢。")
	else:
		save_game()
		show_checkout()

func show_emergency():
	var q=data.emergencies[emergency_index]
	open_dialog("第 4 站  /  老街突發狀況  %d / 5" % (emergency_index+1))
	add_text("水壺摔壞了，先顧安全、再安排錢。",29)
	add_text(q.prompt,29)
	add_text("緊急金：%d 元  /  想要：%d 元  /  儲蓄保留：%d 元" % [wallet.emergency,wallet.want,wallet.save],24)
	if emergency_resolved:
		add_text(q.reason,27)
		if q.has("spend"):add_text("本次已支付40元飲用水，不會重複扣款。",25)
		footer_button("下一個決定" if emergency_index<4 else "完成冒險，領取證書",next_emergency)
		feedback.text="這一步已完成修正。本單元目前 %d / 25 分。" % scores[3]
	else:
		for i in range(q.choices.size()):
			body.add_child(button(q.choices[i],func():answer_emergency(i),false))
		feedback.text="每題首次答對得5分；可以看理由後重試。緊急金只在付款那一題扣除一次。"
	footer_button("回到老街",close_dialog,false)

func answer_emergency(index: int):
	var q=data.emergencies[emergency_index]
	var ok=index==int(q.answer)
	var points=0
	if not emergency_attempted and ok:points=5
	scores[3]+=points
	emergency_attempted=true
	add_event("emergency_%d" % emergency_index,index,ok,points)
	if ok:
		if q.has("spend") and not emergency_paid:
			wallet.emergency-=40
			emergency_paid=true
			ledger.append({"name":"突發狀況飲用水","amount":40,"pocket":"緊急預備金"})
		emergency_resolved=true
		show_emergency()
		note("你做了照顧自己、也照顧預算的決定。",true)
	else:note("再想想："+q.reason)
	save_game()
	update_hud()

func next_emergency():
	emergency_index+=1
	emergency_attempted=false
	emergency_resolved=false
	if emergency_index>=5:
		emergency_index=4
		finished=true
		complete_unit("遇到意外，先保護自己，再找可信任的大人。\n存錢、管理預算，讓我們更有準備，也更安心。")
	else:
		save_game()
		show_emergency()

func complete_unit(message: String):
	completed+=1
	update_hud()
	save_game()
	open_dialog("取得「%s徽章」！" % Rules.BADGES[completed-1])
	add_text(message,30)
	add_text("%s：%d / 25 分\n學習進度：%d%%（%d / 4 單元）" % [UNIT_NAMES[completed-1],scores[completed-1],Rules.progress(completed),completed],29)
	feedback.text="完成理解與修正後才取得徽章。分數保留首次作答紀錄。"
	footer_button("領取理財小當家證書" if finished else "帶著徽章，繼續逛老街",show_certificate if finished else close_dialog)

func show_certificate():
	open_dialog("理財小當家・學習進度證書")
	var cert=panel(body,Color("f6e6bd"))
	var content=box(cert)
	var heading=label("大溪老街理財小當家\n零用錢大冒險",32,COLORS.brick)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(heading)
	for i in range(4):content.add_child(label("%s徽章  /  %s：%d / 25 分" % [Rules.BADGES[i],UNIT_NAMES[i],scores[i]],25))
	content.add_child(label("總分 %d / 100  ・  學習進度 100%%" % Rules.sum_scores(scores),32,COLORS.sage))
	content.add_child(label("已完成四站並修正錯誤：會規劃、會判斷、會找零、懂求助。",24))
	add_text("花費 %d 元＋錢袋剩餘 %d 元＝500 元\n其中儲蓄 %d 元仍完整保留。存錢能為未來的需要做好準備。" % [spent_total(),wallet_total(),wallet.save],24)
	feedback.text="這是學習練習紀錄，不是正式能力認證。可儲存證書或回老街查看收支。"
	footer_button("儲存證書圖片",download_certificate)
	footer_button("收支紀錄",show_ledger,false)
	footer_button("回到老街",close_dialog,false)

func download_certificate():
	var sheet=PanelContainer.new()
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet.offset_left=35
	sheet.offset_right=-35
	sheet.offset_top=30
	sheet.offset_bottom=-30
	sheet.add_theme_stylebox_override("panel",style(COLORS.paper,COLORS.gold,24))
	ui.add_child(sheet)
	var layout=box(sheet,false,18)
	var heading=label("大溪老街理財小當家",42,COLORS.brick)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(heading)
	var sub=label("零用錢大冒險  /  學習進度證書",28)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(sub)
	layout.add_child(HSeparator.new())
	var cards=box(layout,true,16)
	cards.size_flags_vertical=Control.SIZE_EXPAND_FILL
	for i in range(4):
		var card=panel(cards,[Color("e6eddc"),Color("f4ded0"),Color("f9e8b8"),Color("dce9e0")][i])
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var detail=box(card)
		var badge=label(Rules.BADGES[i]+"徽章",28,COLORS.brick)
		badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		detail.add_child(badge)
		detail.add_child(label(UNIT_NAMES[i],25))
		detail.add_child(label("%d / 25 分" % scores[i],34))
		detail.add_child(label("已完成與修正",23,COLORS.sage))
	layout.add_child(label("總分 %d / 100    學習進度 100%%" % Rules.sum_scores(scores),38,COLORS.sage))
	layout.add_child(label("會規劃・會判斷・會找零・懂求助",30))
	layout.add_child(label("支出 %d 元＋剩餘 %d 元＝500 元；其中儲蓄 %d 元完整保留。" % [spent_total(),wallet_total(),wallet.save],25))
	layout.add_child(label("先存後花，量入為出。想要可以等一等，意外時找可信任的大人。",25))
	layout.add_child(label("本證書為遊戲學習練習紀錄；分數記錄首次作答，並非正式能力認證。",21,COLORS.muted))
	await RenderingServer.frame_post_draw
	var image=get_viewport().get_texture().get_image()
	var png=image.save_png_to_buffer()
	ui.remove_child(sheet)
	sheet.queue_free()
	if OS.has_feature("web"):
		var encoded=Marshalls.raw_to_base64(png)
		JavaScriptBridge.eval("(()=>{const a=document.createElement('a');a.href='data:image/png;base64,"+encoded+"';a.download='大溪老街理財小當家證書.png';a.click();})()")
		note("證書圖片已送出下載；若平板顯示圖片，可使用分享或儲存圖片。",true)
	else:
		var path="user://大溪老街理財小當家證書.png"
		image.save_png(path)
		note("證書已儲存："+ProjectSettings.globalize_path(path),true)

func wallet_total() -> int:
	return int(wallet.need)+int(wallet.want)+int(wallet.save)+int(wallet.emergency)

func spent_total() -> int:
	var amount=0
	for entry in ledger:amount+=int(entry.amount)
	return amount

func add_event(id: String, answer, correct: bool, points: int):
	events.append({"id":id,"answer":answer,"correct":correct,"points":points})

func save_game():
	if not started or not save_enabled:return
	var state={"version":1,"wallet":wallet,"initial_wallet":initial_wallet,"scores":scores,"completed":completed,"buyer_index":buyer_index,"buyer_classified":buyer_classified,"buyer_class_attempted":buyer_class_attempted,"buyer_decision_attempted":buyer_decision_attempted,"buyer_purchased":buyer_purchased,"buyer_resolved":buyer_resolved,"customer_index":customer_index,"checkout_attempted":checkout_attempted,"checkout_correct":checkout_correct,"selected_advice":selected_advice,"emergency_index":emergency_index,"emergency_attempted":emergency_attempted,"emergency_resolved":emergency_resolved,"emergency_paid":emergency_paid,"ledger":ledger,"events":events,"finished":finished,"player_x":player.position.x,"muted":muted,"reduce_motion":reduce_motion}
	var f=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if f:f.store_string(JSON.stringify(state))

func resume_game():
	var d=JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not valid_save(d):
		note("舊進度無法讀取。請選「開始老街冒險」建立新的旅程。")
		return
	wallet=d.wallet
	initial_wallet=d.initial_wallet
	scores=d.scores
	completed=int(d.completed)
	buyer_index=int(d.buyer_index)
	buyer_classified=d.buyer_classified
	buyer_class_attempted=d.buyer_class_attempted
	buyer_decision_attempted=d.buyer_decision_attempted
	buyer_purchased=d.buyer_purchased
	buyer_resolved=d.buyer_resolved
	customer_index=int(d.customer_index)
	checkout_attempted=d.checkout_attempted
	checkout_correct=d.checkout_correct
	selected_advice=d.selected_advice
	emergency_index=int(d.emergency_index)
	emergency_attempted=d.emergency_attempted
	emergency_resolved=d.emergency_resolved
	emergency_paid=d.emergency_paid
	ledger=d.ledger
	events=d.events
	finished=d.finished
	player.position.x=clampf(float(d.player_x),-12,38)
	muted=d.get("muted",true)
	reduce_motion=d.get("reduce_motion",false)
	started=true
	music.play()
	music.stream_paused=muted
	chime.volume_db=-80 if muted else -16
	(sound_button() as Button).text="聲音：關" if muted else "聲音：開"
	close_dialog()
	if finished:show_certificate()

func valid_save(d) -> bool:
	if not d is Dictionary:return false
	for key in ["version","wallet","initial_wallet","scores","completed","buyer_index","buyer_classified","buyer_class_attempted","buyer_decision_attempted","buyer_purchased","buyer_resolved","customer_index","checkout_attempted","checkout_correct","selected_advice","emergency_index","emergency_attempted","emergency_resolved","emergency_paid","ledger","events","finished","player_x"]:
		if not d.has(key):return false
	if d.version!=1 or not d.wallet is Dictionary or not d.initial_wallet is Dictionary or not d.scores is Array:return false
	if not Rules.valid_budget(d.initial_wallet) or d.scores.size()!=4 or not d.checkout_correct is Array or d.checkout_correct.size()!=3:return false
	if not d.ledger is Array or not d.events is Array:return false
	if int(d.completed)<0 or int(d.completed)>4 or int(d.buyer_index)<0 or int(d.buyer_index)>4 or int(d.customer_index)<0 or int(d.customer_index)>5 or int(d.emergency_index)<0 or int(d.emergency_index)>4:return false
	var total=0
	for key in Rules.BUDGET_KEYS:
		if not d.wallet.has(key) or not (d.wallet[key] is int or d.wallet[key] is float):return false
		if int(d.wallet[key])<0 or int(d.wallet[key])>500:return false
		total+=int(d.wallet[key])
	for entry in d.ledger:
		if not entry is Dictionary or not entry.has_all(["amount","name","pocket"]):return false
		if int(entry.amount)<0:return false
		total+=int(entry.amount)
	for n in d.scores:
		if not (n is int or n is float) or int(n)<0 or int(n)>25:return false
	if total!=500 or int(d.wallet.save)!=int(d.initial_wallet.save):return false
	if bool(d.finished)!=(int(d.completed)==4):return false
	return true

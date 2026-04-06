extends Control

enum DemoStep {
	PLACE_PANCAKE,
	ADD_EGG,
	COOK_EGG,
	FLIP,
	COOK_MEAT,
	SAUCE,
	VEGGIES,
	CUT,
	PREP_BOX,
	PACKAGE,
	SERVE,
	COMPLETE,
}

const STEP_LABELS := [
	"下锅",
	"加蛋",
	"煎蛋",
	"翻面",
	"煎肉",
	"刷酱",
	"加菜",
	"切块",
	"备盒",
	"装盒",
	"出餐",
]

const STEP_HINTS := [
	"点击 面饼",
	"点击 鸡蛋",
	"等待 定型 / 开煎",
	"上滑 翻面 / 开煎",
	"煎肉 入饼",
	"点击 刷酱",
	"点击 洋葱 生菜",
	"狂点 切块",
	"点击 纸盒",
	"点击 装盒",
	"拖拽 出餐",
	"完成",
]

const COLOR_PENDING := Color(1.0, 1.0, 1.0, 0.72)
const COLOR_ACTIVE := Color(1.0, 0.78, 0.43, 1.0)
const COLOR_DONE := Color(0.57, 0.96, 0.77, 1.0)
const COLOR_DISABLED := Color(1.0, 1.0, 1.0, 0.45)
const COLOR_BAD := Color(1.0, 0.47, 0.41, 1.0)

const EGG_COOK_TIME := 0.9
const MEAT_COOK_TIME := 1.2
const FLIP_DISTANCE_REQUIRED := -85.0
const CUT_TARGET := 5
const ORDER_MEATS := ["烤肠", "里脊"]
const ORDER_SAUCES := ["甜醋", "爆辣"]
const VEGGIE_ORDER_LABEL := "双菜"

@onready var step_pills: Array[PanelContainer] = [
	$SafeArea/RootLayout/StepStrip/StepPill0,
	$SafeArea/RootLayout/StepStrip/StepPill1,
	$SafeArea/RootLayout/StepStrip/StepPill2,
	$SafeArea/RootLayout/StepStrip/StepPill3,
	$SafeArea/RootLayout/StepStrip/StepPill4,
	$SafeArea/RootLayout/StepStrip/StepPill5,
	$SafeArea/RootLayout/StepStrip/StepPill6,
	$SafeArea/RootLayout/StepStrip/StepPill7,
	$SafeArea/RootLayout/StepStrip/StepPill8,
	$SafeArea/RootLayout/StepStrip/StepPill9,
	$SafeArea/RootLayout/StepStrip/StepPill10,
]

@onready var step_labels: Array[Label] = [
	$SafeArea/RootLayout/StepStrip/StepPill0/StepLabel0,
	$SafeArea/RootLayout/StepStrip/StepPill1/StepLabel1,
	$SafeArea/RootLayout/StepStrip/StepPill2/StepLabel2,
	$SafeArea/RootLayout/StepStrip/StepPill3/StepLabel3,
	$SafeArea/RootLayout/StepStrip/StepPill4/StepLabel4,
	$SafeArea/RootLayout/StepStrip/StepPill5/StepLabel5,
	$SafeArea/RootLayout/StepStrip/StepPill6/StepLabel6,
	$SafeArea/RootLayout/StepStrip/StepPill7/StepLabel7,
	$SafeArea/RootLayout/StepStrip/StepPill8/StepLabel8,
	$SafeArea/RootLayout/StepStrip/StepPill9/StepLabel9,
	$SafeArea/RootLayout/StepStrip/StepPill10/StepLabel10,
]

@onready var status_value: Label = $SafeArea/RootLayout/HeaderBar/TitleBlock/StatusValue
@onready var progress_value: Label = $SafeArea/RootLayout/HeaderBar/MetaBlock/ProgressValue
@onready var result_value: Label = $SafeArea/RootLayout/HeaderBar/MetaBlock/ResultValue
@onready var reset_button: Button = $SafeArea/RootLayout/HeaderBar/ResetButton
@onready var action_value: Label = $SafeArea/RootLayout/BottomBar/BottomBarLabel

@onready var pancake_cell: PanelContainer = $SafeArea/RootLayout/MainRow/LeftPanel/LeftBody/SourceGrid/PancakeCell
@onready var egg_button: Button = $SafeArea/RootLayout/MainRow/LeftPanel/LeftBody/SourceGrid/EggButton
@onready var sausage_button: Button = $SafeArea/RootLayout/MainRow/LeftPanel/LeftBody/SourceGrid/SausageButton
@onready var tenderloin_button: Button = $SafeArea/RootLayout/MainRow/LeftPanel/LeftBody/SourceGrid/TenderloinButton
@onready var onion_button: Button = $SafeArea/RootLayout/MainRow/LeftPanel/LeftBody/SourceGrid/OnionButton
@onready var lettuce_button: Button = $SafeArea/RootLayout/MainRow/LeftPanel/LeftBody/SourceGrid/LettuceButton

@onready var meat_panel: PanelContainer = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/MeatPanel
@onready var meat_status: Label = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/MeatPanel/MeatBody/MeatStatus
@onready var meat_progress: ProgressBar = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/MeatPanel/MeatBody/MeatProgress
@onready var meat_ready_button: Button = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/MeatPanel/MeatBody/MeatReadyButton

@onready var pancake_spot: PanelContainer = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/PancakeSpot
@onready var pancake_visual: Label = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/PancakeSpot/PancakeSpotBody/PancakeVisual
@onready var pancake_state: Label = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/PancakeSpot/PancakeSpotBody/PancakeState
@onready var egg_progress: ProgressBar = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/PancakeSpot/PancakeSpotBody/EggProgress
@onready var cut_counter: Label = $SafeArea/RootLayout/MainRow/CenterPanel/CenterBody/CookArena/PancakeSpot/PancakeSpotBody/CutCounter

@onready var sweet_sauce_cell: PanelContainer = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/SauceRow/SweetSauceCell
@onready var hot_sauce_cell: PanelContainer = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/SauceRow/HotSauceCell
@onready var box_button: Button = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/BoxButton
@onready var packaged_box_source: PanelContainer = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/PackagePanel/PackageBody/PackagedBoxSource
@onready var packaged_box_label: Label = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/PackagePanel/PackageBody/PackagedBoxSource/PackagedBoxLabel
@onready var serve_target: PanelContainer = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/ServeTarget
@onready var serve_state: Label = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/ServeTarget/ServeBody/ServeState
@onready var order_judge_value: Label = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/OrderPanel/OrderBody/OrderHeader/OrderJudgeValue
@onready var order_meat_value: Label = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/OrderPanel/OrderBody/OrderKeywords/OrderMeatValue
@onready var order_sauce_value: Label = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/OrderPanel/OrderBody/OrderKeywords/OrderSauceValue
@onready var order_veg_value: Label = $SafeArea/RootLayout/MainRow/RightPanel/RightBody/OrderPanel/OrderBody/OrderKeywords/OrderVegValue

@onready var drag_ghost: PanelContainer = $DragGhost
@onready var drag_label: Label = $DragGhost/DragGhostLabel
@onready var meat_timer: Timer = $MeatTimer
@onready var egg_timer: Timer = $EggTimer
@onready var finish_overlay: Control = $FinishOverlay
@onready var finish_title: Label = $FinishOverlay/OverlayMargin/FinishCard/FinishBody/FinishTitle
@onready var finish_order: Label = $FinishOverlay/OverlayMargin/FinishCard/FinishBody/FinishOrder
@onready var finish_judge: Label = $FinishOverlay/OverlayMargin/FinishCard/FinishBody/FinishJudge
@onready var finish_button: Button = $FinishOverlay/OverlayMargin/FinishCard/FinishBody/FinishButton

var rng := RandomNumberGenerator.new()

var current_step: DemoStep = DemoStep.PLACE_PANCAKE
var dragging_type := ""
var drag_distance := 0.0
var egg_elapsed := 0.0
var meat_elapsed := 0.0
var order_meat := ORDER_MEATS[0]
var order_sauce := ORDER_SAUCES[0]
var selected_meat := ""
var selected_sauce := ""
var egg_cooking := false
var egg_ready := false
var meat_cooking := false
var meat_ready := false
var pancake_placed := false
var egg_added := false
var meat_added := false
var flipped := false
var sauce_done := false
var onion_added := false
var lettuce_added := false
var cut_count := 0
var box_prepared := false
var packaged := false
var served := false
var flip_drag_start := INF
var last_action := "待命"

func _ready() -> void:
	rng.randomize()
	reset_button.pressed.connect(_reset_demo)
	finish_button.pressed.connect(_reset_demo)
	egg_button.pressed.connect(_on_egg_pressed)
	sausage_button.pressed.connect(_on_sausage_pressed)
	tenderloin_button.pressed.connect(_on_tenderloin_pressed)
	onion_button.pressed.connect(_on_onion_pressed)
	lettuce_button.pressed.connect(_on_lettuce_pressed)
	box_button.pressed.connect(_on_box_pressed)
	meat_ready_button.pressed.connect(_on_meat_ready_pressed)
	egg_timer.timeout.connect(_on_egg_timer_timeout)
	meat_timer.timeout.connect(_on_meat_timer_timeout)
	pancake_spot.gui_input.connect(_on_pancake_spot_gui_input)
	pancake_cell.gui_input.connect(_on_pancake_cell_gui_input)
	sweet_sauce_cell.gui_input.connect(_on_sauce_cell_gui_input.bind("sweet_sauce"))
	hot_sauce_cell.gui_input.connect(_on_sauce_cell_gui_input.bind("hot_sauce"))
	packaged_box_source.gui_input.connect(_on_drag_source_gui_input.bind("packaged_box"))
	drag_ghost.visible = false
	_reset_demo()

func _process(delta: float) -> void:
	if egg_cooking:
		egg_elapsed += delta
		egg_progress.value = minf(100.0, egg_elapsed / EGG_COOK_TIME * 100.0)
	if meat_cooking:
		meat_elapsed += delta
		meat_progress.value = minf(100.0, meat_elapsed / MEAT_COOK_TIME * 100.0)

func _input(event: InputEvent) -> void:
	if dragging_type.is_empty():
		return

	if event is InputEventMouseMotion:
		drag_ghost.position = event.position + Vector2(16, 16)
		drag_distance += event.relative.length()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_finish_drag(event.position)

func _reset_demo() -> void:
	_roll_order()
	current_step = DemoStep.PLACE_PANCAKE
	dragging_type = ""
	drag_distance = 0.0
	egg_elapsed = 0.0
	meat_elapsed = 0.0
	selected_meat = ""
	selected_sauce = ""
	egg_cooking = false
	egg_ready = false
	meat_cooking = false
	meat_ready = false
	pancake_placed = false
	egg_added = false
	meat_added = false
	flipped = false
	sauce_done = false
	onion_added = false
	lettuce_added = false
	cut_count = 0
	box_prepared = false
	packaged = false
	served = false
	flip_drag_start = INF
	last_action = "待命"
	egg_timer.stop()
	meat_timer.stop()
	egg_progress.value = 0.0
	meat_progress.value = 0.0
	drag_ghost.visible = false
	finish_overlay.visible = false
	_update_ui()

func _on_pancake_cell_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if current_step != DemoStep.PLACE_PANCAKE:
			return
		pancake_placed = true
		current_step = DemoStep.ADD_EGG
		last_action = "下锅"
		_update_ui()

func _on_sauce_cell_gui_input(event: InputEvent, sauce_type: String) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if current_step != DemoStep.SAUCE:
			return
		selected_sauce = _sauce_name_for(sauce_type)
		sauce_done = true
		current_step = DemoStep.VEGGIES
		last_action = selected_sauce
		_update_ui()

func _on_drag_source_gui_input(event: InputEvent, drag_type: String) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not _can_start_drag(drag_type):
			return
		dragging_type = drag_type
		drag_distance = 0.0
		drag_label.text = _drag_label_for(drag_type)
		drag_ghost.position = event.position + Vector2(16, 16)
		drag_ghost.visible = true

func _finish_drag(mouse_position: Vector2) -> void:
	var dropped := false

	match dragging_type:
		"packaged_box":
			if current_step == DemoStep.SERVE and serve_target.get_global_rect().has_point(mouse_position):
				served = true
				current_step = DemoStep.COMPLETE
				last_action = "出餐"
				dropped = true

	dragging_type = ""
	drag_distance = 0.0
	drag_ghost.visible = false
	if dropped:
		_update_ui()

func _on_egg_pressed() -> void:
	if current_step != DemoStep.ADD_EGG:
		return
	egg_added = true
	egg_cooking = true
	egg_ready = false
	egg_elapsed = 0.0
	egg_progress.value = 0.0
	current_step = DemoStep.COOK_EGG
	last_action = "加蛋"
	egg_timer.start(EGG_COOK_TIME)
	_update_ui()

func _on_egg_timer_timeout() -> void:
	egg_cooking = false
	egg_ready = true
	egg_progress.value = 100.0
	current_step = DemoStep.FLIP
	last_action = "定型"
	_update_ui()

func _on_sausage_pressed() -> void:
	_start_meat("烤肠")

func _on_tenderloin_pressed() -> void:
	_start_meat("里脊")

func _start_meat(meat_name: String) -> void:
	if current_step not in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.COOK_MEAT] or meat_cooking or meat_ready or meat_added:
		return
	selected_meat = meat_name
	meat_cooking = true
	meat_elapsed = 0.0
	meat_ready = false
	last_action = meat_name
	meat_timer.start(MEAT_COOK_TIME)
	_update_ui()

func _on_meat_timer_timeout() -> void:
	meat_cooking = false
	meat_ready = true
	meat_progress.value = 100.0
	last_action = "起锅"
	_update_ui()

func _on_meat_ready_pressed() -> void:
	if current_step != DemoStep.COOK_MEAT or not meat_ready:
		return
	meat_ready = false
	meat_added = true
	current_step = DemoStep.SAUCE
	last_action = "入饼"
	_update_ui()

func _on_onion_pressed() -> void:
	if current_step != DemoStep.VEGGIES:
		return
	onion_added = true
	last_action = "洋葱"
	if onion_added and lettuce_added:
		current_step = DemoStep.CUT
		last_action = VEGGIE_ORDER_LABEL
	_update_ui()

func _on_lettuce_pressed() -> void:
	if current_step != DemoStep.VEGGIES:
		return
	lettuce_added = true
	last_action = "生菜"
	if onion_added and lettuce_added:
		current_step = DemoStep.CUT
		last_action = VEGGIE_ORDER_LABEL
	_update_ui()

func _on_box_pressed() -> void:
	if current_step != DemoStep.PREP_BOX:
		return
	box_prepared = true
	current_step = DemoStep.PACKAGE
	last_action = "纸盒"
	_update_ui()

func _on_pancake_spot_gui_input(event: InputEvent) -> void:
	if current_step == DemoStep.FLIP:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				flip_drag_start = event.position.y
			else:
				if flip_drag_start != INF and event.position.y - flip_drag_start <= FLIP_DISTANCE_REQUIRED:
					flipped = true
					current_step = DemoStep.COOK_MEAT
					last_action = "翻面"
					_update_ui()
				flip_drag_start = INF
			return

	if current_step == DemoStep.CUT:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			cut_count += 1
			last_action = "切块"
			if cut_count >= CUT_TARGET:
				current_step = DemoStep.PREP_BOX
			_update_ui()
		return

	if current_step == DemoStep.PACKAGE:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			packaged = true
			current_step = DemoStep.SERVE
			last_action = "装盒"
			_update_ui()

func _update_ui() -> void:
	status_value.text = STEP_HINTS[current_step]
	progress_value.text = "%d / %d" % [min(current_step, DemoStep.COMPLETE), STEP_LABELS.size()]
	result_value.text = _result_status_text()
	result_value.modulate = COLOR_DONE if current_step == DemoStep.COMPLETE and _is_order_match() else (COLOR_BAD if current_step == DemoStep.COMPLETE else Color.WHITE)
	action_value.text = last_action

	for index in range(STEP_LABELS.size()):
		var pill := step_pills[index]
		var label := step_labels[index]
		if index < int(current_step):
			pill.self_modulate = COLOR_DONE
			label.modulate = Color.WHITE
		elif index == int(current_step) and current_step != DemoStep.COMPLETE:
			pill.self_modulate = COLOR_ACTIVE
			label.modulate = Color(0.15, 0.1, 0.08, 1.0)
		else:
			pill.self_modulate = COLOR_PENDING
			label.modulate = Color.WHITE

	egg_button.disabled = current_step != DemoStep.ADD_EGG
	sausage_button.disabled = current_step not in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.COOK_MEAT] or meat_cooking or meat_ready or meat_added
	tenderloin_button.disabled = current_step not in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.COOK_MEAT] or meat_cooking or meat_ready or meat_added
	onion_button.disabled = current_step != DemoStep.VEGGIES or onion_added
	lettuce_button.disabled = current_step != DemoStep.VEGGIES or lettuce_added
	box_button.disabled = current_step != DemoStep.PREP_BOX
	meat_ready_button.disabled = not (current_step == DemoStep.COOK_MEAT and meat_ready)
	packaged_box_source.visible = packaged

	meat_status.text = _meat_status_text()
	meat_ready_button.text = "%s / 入饼" % selected_meat if not selected_meat.is_empty() else "入饼"
	pancake_visual.text = _pancake_visual_text()
	pancake_state.text = _pancake_state_text()
	egg_progress.visible = egg_added and not flipped
	cut_counter.text = "切块 %d / %d" % [cut_count, CUT_TARGET]
	serve_state.text = "完成" if served else ("拖出餐" if current_step == DemoStep.SERVE else "待出餐")
	packaged_box_label.text = "冷面盒" if packaged else "空盒"
	box_button.text = "纸盒 ✓" if box_prepared else "纸盒"
	finish_overlay.visible = current_step == DemoStep.COMPLETE
	finish_title.text = "出餐完成"
	finish_order.text = "%s / %s / %s" % [order_meat, order_sauce, VEGGIE_ORDER_LABEL]
	finish_judge.text = _judge_text()
	finish_judge.modulate = COLOR_DONE if _is_order_match() else COLOR_BAD

	_apply_order_keyword(order_meat_value, order_meat, selected_meat)
	_apply_order_keyword(order_sauce_value, order_sauce, selected_sauce)
	_apply_veg_keyword()
	order_judge_value.text = _order_live_text()
	order_judge_value.modulate = _judge_color()

	_set_focus(pancake_cell, current_step == DemoStep.PLACE_PANCAKE, pancake_placed)
	_set_focus(pancake_spot, current_step in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.CUT, DemoStep.PACKAGE], current_step > DemoStep.PACKAGE or packaged)
	_set_focus(meat_panel, current_step in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.COOK_MEAT], meat_added)
	_set_focus(sweet_sauce_cell, current_step == DemoStep.SAUCE, sauce_done)
	_set_focus(hot_sauce_cell, current_step == DemoStep.SAUCE, sauce_done)
	_set_focus(packaged_box_source, current_step == DemoStep.SERVE, served)
	_set_focus(serve_target, current_step == DemoStep.SERVE, served)

func _set_focus(control: Control, active: bool, done: bool) -> void:
	if done:
		control.modulate = COLOR_DONE
	elif active:
		control.modulate = COLOR_ACTIVE
	else:
		control.modulate = COLOR_PENDING

func _can_start_drag(drag_type: String) -> bool:
	match drag_type:
		"packaged_box":
			return current_step == DemoStep.SERVE and packaged
		_:
			return false

func _drag_label_for(drag_type: String) -> String:
	match drag_type:
		"pancake":
			return "面饼"
		"sweet_sauce":
			return "甜醋"
		"hot_sauce":
			return "爆辣"
		"packaged_box":
			return "冷面盒"
		_:
			return drag_type

func _sauce_name_for(drag_type: String) -> String:
	return "甜醋" if drag_type == "sweet_sauce" else "爆辣"

func _roll_order() -> void:
	order_meat = ORDER_MEATS[rng.randi_range(0, ORDER_MEATS.size() - 1)]
	order_sauce = ORDER_SAUCES[rng.randi_range(0, ORDER_SAUCES.size() - 1)]

func _apply_order_keyword(label: Label, required_value: String, selected_value: String) -> void:
	if selected_value.is_empty():
		label.text = required_value
		label.modulate = Color.WHITE
	elif selected_value == required_value:
		label.text = "%s ✓" % required_value
		label.modulate = COLOR_DONE
	else:
		label.text = "%s ×" % required_value
		label.modulate = COLOR_BAD

func _apply_veg_keyword() -> void:
	if onion_added and lettuce_added:
		order_veg_value.text = "%s ✓" % VEGGIE_ORDER_LABEL
		order_veg_value.modulate = COLOR_DONE
	elif onion_added or lettuce_added:
		order_veg_value.text = VEGGIE_ORDER_LABEL
		order_veg_value.modulate = COLOR_ACTIVE
	else:
		order_veg_value.text = VEGGIE_ORDER_LABEL
		order_veg_value.modulate = Color.WHITE

func _order_live_text() -> String:
	if current_step == DemoStep.COMPLETE:
		return _judge_text()
	if _has_order_mistake():
		return "偏单"
	return "制作中"

func _judge_color() -> Color:
	if current_step == DemoStep.COMPLETE:
		return COLOR_DONE if _is_order_match() else COLOR_BAD
	if _has_order_mistake():
		return COLOR_BAD
	return Color.WHITE

func _result_status_text() -> String:
	if current_step == DemoStep.COMPLETE:
		return _judge_text()
	return "进行中"

func _has_order_mistake() -> bool:
	return (not selected_meat.is_empty() and selected_meat != order_meat) or (not selected_sauce.is_empty() and selected_sauce != order_sauce)

func _is_order_match() -> bool:
	return served and selected_meat == order_meat and selected_sauce == order_sauce and onion_added and lettuce_added

func _judge_text() -> String:
	return "完美" if _is_order_match() else "偏单"

func _meat_status_text() -> String:
	if selected_meat.is_empty():
		return "待煎"
	if meat_cooking:
		return "%s / 煎" % selected_meat
	if meat_ready:
		return "%s / 入饼" % selected_meat
	if meat_added:
		return "%s / 完成" % selected_meat
	return "待煎"

func _pancake_visual_text() -> String:
	if served:
		return "完成"
	if packaged:
		return "装盒"
	if current_step == DemoStep.PREP_BOX and cut_count >= CUT_TARGET:
		return "切块"
	if onion_added and lettuce_added:
		return "加菜"
	if sauce_done:
		return "刷酱"
	if meat_added:
		return "入肉"
	if flipped:
		return "翻面"
	if egg_ready:
		return "定型"
	if egg_added:
		return "蛋饼"
	if pancake_placed:
		return "面饼"
	return "空锅"

func _pancake_state_text() -> String:
	if current_step == DemoStep.COMPLETE:
		return "完成"
	return STEP_HINTS[current_step]

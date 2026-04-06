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
	"煎肉 / 点饮料",
	"点击 酱料",
	"点击 洋葱 生菜",
	"狂点 切块",
	"点击 纸盒堆",
	"点击 成品 入盒",
	"拖拽 纸盒 交单",
	"自动收钱",
]

const EGG_COOK_TIME := 0.9
const MEAT_COOK_TIME := 1.2
const DRINK_MAKE_TIME := 1.0
const ORDER_ADVANCE_TIME := 0.8
const FLIP_DISTANCE_REQUIRED := -85.0
const CUT_TARGET := 5
const ORDER_MEATS := ["烤肠", "里脊"]
const ORDER_SAUCES := ["甜醋", "爆辣"]
const ORDER_DRINKS := ["大窑", "酸梅汤"]
const VEGGIE_ORDER_LABEL := "双菜"
const PERFECT_REWARD := 18
const PARTIAL_REWARD := 10
const LEVEL_TIME_LIMIT := 90.0
const LEVEL_TARGET_MONEY := 60
const CUSTOMER_PATIENCE_MIN := 34.0
const CUSTOMER_PATIENCE_MAX := 48.0

const COLOR_PENDING := Color(1.0, 1.0, 1.0, 0.78)
const COLOR_ACTIVE := Color(1.0, 0.78, 0.43, 1.0)
const COLOR_DONE := Color(0.57, 0.96, 0.77, 1.0)
const COLOR_BAD := Color(1.0, 0.47, 0.41, 1.0)
const COLOR_CASH := Color(1.0, 0.894118, 0.556863, 1.0)

@onready var title_label: Label = $SafeArea/RootLayout/HeaderBar/TitleBlock/Title
@onready var subtitle_label: Label = $SafeArea/RootLayout/HeaderBar/TitleBlock/Subtitle
@onready var stat_day_label: Label = $SafeArea/RootLayout/HeaderBar/HeaderStats/StatDay/StatDayLabel
@onready var stat_difficulty_label: Label = $SafeArea/RootLayout/HeaderBar/HeaderStats/StatDifficulty/StatDifficultyLabel
@onready var stat_target_label: Label = $SafeArea/RootLayout/HeaderBar/HeaderStats/StatTarget/StatTargetLabel
@onready var screen_tabs: TabContainer = $SafeArea/RootLayout/ScreenTabs

@onready var gameplay_page: Control = $SafeArea/RootLayout/ScreenTabs/Gameplay
@onready var pressure_strip_text: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/PressureStrip/PressureStripText
@onready var dayao_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/LeftSupplyColumn/DrinkMachineSection/DrinkMachineCells/DrinkCellDayao
@onready var dayao_text: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/LeftSupplyColumn/DrinkMachineSection/DrinkMachineCells/DrinkCellDayao/DrinkCellDayaoBody/DrinkCellDayaoText
@onready var dayao_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/LeftSupplyColumn/DrinkMachineSection/DrinkMachineCells/DrinkCellDayao/DrinkCellDayaoBody/DrinkCellDayaoBar
@onready var suanmei_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/LeftSupplyColumn/DrinkMachineSection/DrinkMachineCells/DrinkCellSuanmei
@onready var suanmei_text: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/LeftSupplyColumn/DrinkMachineSection/DrinkMachineCells/DrinkCellSuanmei/DrinkCellSuanmeiBody/DrinkCellSuanmeiText
@onready var suanmei_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/LeftSupplyColumn/DrinkMachineSection/DrinkMachineCells/DrinkCellSuanmei/DrinkCellSuanmeiBody/DrinkCellSuanmeiBar

@onready var cash_desk: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/CashDesk
@onready var cash_desk_title: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/CashDesk/CashDeskBody/CashDeskTitle
@onready var cash_desk_value: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/CashDesk/CashDeskBody/CashDeskValue
@onready var cash_desk_hint: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/CashDesk/CashDeskBody/CashDeskHint

@onready var customer_a_panel: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerA
@onready var customer_a_name: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerA/CustomerABody/CustomerAName
@onready var customer_a_order: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerA/CustomerABody/CustomerAOrder
@onready var customer_a_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerA/CustomerABody/CustomerAPatience

@onready var customer_b_name: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerB/CustomerBBody/CustomerBName
@onready var customer_b_order: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerB/CustomerBBody/CustomerBOrder
@onready var customer_b_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerB/CustomerBBody/CustomerBPatience
@onready var customer_b_panel: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerB

@onready var customer_c_name: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerC/CustomerCBody/CustomerCName
@onready var customer_c_order: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerC/CustomerCBody/CustomerCOrder
@onready var customer_c_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerC/CustomerCBody/CustomerCPatience
@onready var customer_c_panel: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/Customers/CustomerC

@onready var serve_panel: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/ComboPanel
@onready var serve_title: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/ComboPanel/ComboBody/ComboTitle
@onready var serve_value: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/ComboPanel/ComboBody/ComboValue
@onready var serve_gauge: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/ComboPanel/ComboBody/ComboGauge
@onready var serve_hint: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/TopPressureRow/ComboPanel/ComboBody/ComboHint

@onready var pancake_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/PancakeCell
@onready var pancake_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/PancakeCell/PancakeBody/PancakeDesc
@onready var pancake_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/PancakeCell/PancakeBody/PancakeBar

@onready var egg_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/EggCell
@onready var egg_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/EggCell/EggBody/EggDesc
@onready var egg_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/EggCell/EggBody/EggBar

@onready var sausage_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/SausageCell
@onready var sausage_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/SausageCell/SausageBody/SausageDesc
@onready var sausage_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/SausageCell/SausageBody/SausageBar

@onready var tenderloin_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/TenderloinCell
@onready var tenderloin_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/TenderloinCell/TenderloinBody/TenderloinDesc
@onready var tenderloin_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/TenderloinCell/TenderloinBody/TenderloinBar

@onready var onion_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/OnionCell
@onready var onion_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/OnionCell/OnionBody/OnionDesc
@onready var onion_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/OnionCell/OnionBody/OnionBar

@onready var lettuce_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/LettuceCell
@onready var lettuce_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/LettuceCell/LettuceBody/LettuceDesc
@onready var lettuce_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/IngredientStrip/LettuceCell/LettuceBody/LettuceBar

@onready var meat_panel: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/MeatZoneHot
@onready var meat_zone_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/MeatZoneHot/MeatZoneHotBody/MeatZoneHotDesc
@onready var meat_status: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/MeatZoneHot/MeatZoneHotBody/MeatStatusA
@onready var meat_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/MeatZoneHot/MeatZoneHotBody/MeatStatusBarA
@onready var meat_action_hint: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/MeatZoneHot/MeatZoneHotBody/MeatActionHint
@onready var meat_ready_button: Button = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/MeatZoneHot/MeatZoneHotBody/MeatReadyButton

@onready var pancake_zone: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/PancakeZone
@onready var pancake_zone_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/PancakeZone/PancakeZoneBody/PancakeZoneDesc
@onready var pancake_state: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/PancakeZone/PancakeZoneBody/PancakeState
@onready var egg_progress: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/PancakeZone/PancakeZoneBody/EggProgress
@onready var pancake_stage_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/PancakeZone/PancakeZoneBody/PancakeStageBar
@onready var cut_counter: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/CenterStagePanel/IronStageBody/IronZones/PancakeZone/PancakeZoneBody/CutCounter

@onready var sweet_sauce_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/SauceCells/SauceCellSweet
@onready var sweet_sauce_text: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/SauceCells/SauceCellSweet/SauceCellSweetBody/SauceCellSweetText
@onready var sweet_sauce_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/SauceCells/SauceCellSweet/SauceCellSweetBody/SauceCellSweetBar
@onready var hot_sauce_cell: PanelContainer = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/SauceCells/SauceCellHot
@onready var hot_sauce_text: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/SauceCells/SauceCellHot/SauceCellHotBody/SauceCellHotText
@onready var hot_sauce_bar: ProgressBar = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/SauceCells/SauceCellHot/SauceCellHotBody/SauceCellHotBar
@onready var sauce_hint: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/SauceHint
@onready var paper_boxes_desc: Label = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/PaperBoxes/PaperBoxesBody/PaperBoxesDesc
@onready var paper_boxes_button: Button = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/PaperBoxes/PaperBoxesBody/PaperBoxesButton
@onready var chopping_board_button: Button = $SafeArea/RootLayout/ScreenTabs/Gameplay/GameplayLayout/MiddleStageRow/RightSupplyColumn/ChoppingBoard/ChoppingBoardBody/ChoppingBoardButton

@onready var egg_timer: Timer = $EggTimer
@onready var meat_timer: Timer = $MeatTimer
@onready var drink_timer: Timer = $DrinkTimer
@onready var order_advance_timer: Timer = $OrderAdvanceTimer
@onready var drag_ghost: PanelContainer = $DragGhost
@onready var drag_ghost_label: Label = $DragGhost/DragGhostLabel

@onready var customer_panels: Array[PanelContainer] = [customer_a_panel, customer_b_panel, customer_c_panel]
@onready var customer_names: Array[Label] = [customer_a_name, customer_b_name, customer_c_name]
@onready var customer_orders: Array[Label] = [customer_a_order, customer_b_order, customer_c_order]
@onready var customer_bars: Array[ProgressBar] = [customer_a_bar, customer_b_bar, customer_c_bar]

var rng := RandomNumberGenerator.new()

var current_step: DemoStep = DemoStep.PLACE_PANCAKE
var dragging_type := ""
var egg_elapsed := 0.0
var meat_elapsed := 0.0
var drink_elapsed := 0.0
var order_meat := ORDER_MEATS[0]
var order_sauce := ORDER_SAUCES[0]
var order_drink := ORDER_DRINKS[0]
var active_customer_index := 0
var customer_queue: Array[Dictionary] = []
var next_customer_serial := 1
var selected_meat := ""
var selected_sauce := ""
var selected_drink := ""
var egg_cooking := false
var egg_ready := false
var meat_cooking := false
var meat_ready := false
var drink_making := false
var drink_ready := false
var drink_served := false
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
var meal_served := false
var served := false
var flip_drag_start := INF
var order_advance_pending := false
var total_earned := 0
var last_income := 0
var orders_completed := 0
var level_time_left := LEVEL_TIME_LIMIT
var level_target_money := LEVEL_TARGET_MONEY
var level_failed := false
var level_cleared := false
var last_action := "待命"

func _ready() -> void:
	rng.randomize()
	screen_tabs.current_tab = 0
	title_label.text = "烤冷面传奇"

	egg_timer.timeout.connect(_on_egg_timer_timeout)
	meat_timer.timeout.connect(_on_meat_timer_timeout)
	drink_timer.timeout.connect(_on_drink_timer_timeout)
	order_advance_timer.timeout.connect(_on_order_advance_timer_timeout)
	meat_ready_button.pressed.connect(_on_meat_ready_pressed)
	paper_boxes_button.pressed.connect(_on_box_button_pressed)

	pancake_cell.gui_input.connect(_on_cell_gui_input.bind("pancake"))
	egg_cell.gui_input.connect(_on_cell_gui_input.bind("egg"))
	sausage_cell.gui_input.connect(_on_cell_gui_input.bind("sausage"))
	tenderloin_cell.gui_input.connect(_on_cell_gui_input.bind("tenderloin"))
	dayao_cell.gui_input.connect(_on_cell_gui_input.bind("dayao"))
	suanmei_cell.gui_input.connect(_on_cell_gui_input.bind("suanmei"))
	onion_cell.gui_input.connect(_on_cell_gui_input.bind("onion"))
	lettuce_cell.gui_input.connect(_on_cell_gui_input.bind("lettuce"))
	sweet_sauce_cell.gui_input.connect(_on_cell_gui_input.bind("sweet_sauce"))
	hot_sauce_cell.gui_input.connect(_on_cell_gui_input.bind("hot_sauce"))
	pancake_zone.gui_input.connect(_on_pancake_zone_gui_input)
	serve_panel.gui_input.connect(_on_box_area_gui_input)
	cash_desk.gui_input.connect(_on_cash_desk_gui_input)

	_make_clickable_panel(pancake_cell)
	_make_clickable_panel(egg_cell)
	_make_clickable_panel(sausage_cell)
	_make_clickable_panel(tenderloin_cell)
	_make_clickable_panel(dayao_cell)
	_make_clickable_panel(suanmei_cell)
	_make_clickable_panel(onion_cell)
	_make_clickable_panel(lettuce_cell)
	_make_clickable_panel(sweet_sauce_cell)
	_make_clickable_panel(hot_sauce_cell)
	_make_clickable_panel(pancake_zone)
	_make_clickable_panel(serve_panel)
	_make_clickable_panel(cash_desk)
	drag_ghost.visible = false

	_reset_demo()

func _process(delta: float) -> void:
	if egg_cooking:
		egg_elapsed += delta
		egg_progress.value = minf(100.0, egg_elapsed / EGG_COOK_TIME * 100.0)
		egg_bar.value = egg_progress.value
	if meat_cooking:
		meat_elapsed += delta
		meat_bar.value = minf(100.0, meat_elapsed / MEAT_COOK_TIME * 100.0)
		_active_meat_bar().value = meat_bar.value
	if drink_making:
		drink_elapsed += delta
	if _is_level_over():
		return
	level_time_left = maxf(0.0, level_time_left - delta)
	if not order_advance_pending:
		var queue_changed := _tick_customer_queue(delta)
		if queue_changed:
			_update_ui()
			if _is_level_over():
				return
	if level_time_left <= 0.0:
		_fail_level()
		return
	_update_ui()

func _input(event: InputEvent) -> void:
	if dragging_type.is_empty():
		return

	if event is InputEventMouseMotion:
		drag_ghost.position = event.position + Vector2(16, 16)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_finish_drag(event.position)

func _reset_demo() -> void:
	next_customer_serial = 1
	total_earned = 0
	last_income = 0
	orders_completed = 0
	level_time_left = LEVEL_TIME_LIMIT
	level_target_money = LEVEL_TARGET_MONEY
	level_failed = false
	level_cleared = false
	customer_queue.clear()
	for _index in range(customer_panels.size()):
		customer_queue.append(_make_customer())
	_start_round("待命")

func _start_round(action_text: String) -> void:
	_roll_order()
	current_step = DemoStep.PLACE_PANCAKE
	dragging_type = ""
	egg_elapsed = 0.0
	meat_elapsed = 0.0
	drink_elapsed = 0.0
	selected_meat = ""
	selected_sauce = ""
	selected_drink = ""
	egg_cooking = false
	egg_ready = false
	meat_cooking = false
	meat_ready = false
	drink_making = false
	drink_ready = false
	drink_served = false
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
	meal_served = false
	served = false
	flip_drag_start = INF
	order_advance_pending = false
	last_income = 0
	last_action = action_text
	egg_timer.stop()
	meat_timer.stop()
	drink_timer.stop()
	order_advance_timer.stop()
	drag_ghost.visible = false
	_update_ui()

func _make_customer() -> Dictionary:
	var customer := {
		"serial": next_customer_serial,
		"meat": ORDER_MEATS[rng.randi_range(0, ORDER_MEATS.size() - 1)],
		"sauce": ORDER_SAUCES[rng.randi_range(0, ORDER_SAUCES.size() - 1)],
		"drink": ORDER_DRINKS[rng.randi_range(0, ORDER_DRINKS.size() - 1)],
		"patience_total": rng.randf_range(CUSTOMER_PATIENCE_MIN, CUSTOMER_PATIENCE_MAX),
		"patience_left": 0.0,
	}
	customer["patience_left"] = customer["patience_total"]
	next_customer_serial += 1
	return customer

func _advance_customer_queue() -> void:
	if not customer_queue.is_empty():
		customer_queue.remove_at(0)
	while customer_queue.size() < customer_panels.size():
		customer_queue.append(_make_customer())

func _tick_customer_queue(delta: float) -> bool:
	var changed := false
	for index in range(customer_queue.size() - 1, -1, -1):
		var customer: Dictionary = customer_queue[index]
		customer["patience_left"] = maxf(0.0, float(customer["patience_left"]) - delta)
		customer_queue[index] = customer
		if float(customer["patience_left"]) <= 0.0:
			if index == active_customer_index:
				_handle_active_customer_timeout()
				return true
			customer_queue.remove_at(index)
			customer_queue.append(_make_customer())
			changed = true
	return changed

func _handle_active_customer_timeout() -> void:
	last_action = "走人"
	dragging_type = ""
	drag_ghost.visible = false
	order_advance_pending = false
	_drop_delivered_work()
	_advance_customer_queue()
	_roll_order()
	_refresh_step_from_current_work()
	_update_ui()

func _is_level_over() -> bool:
	return level_failed or level_cleared

func _drop_delivered_work() -> void:
	if meal_served:
		pancake_placed = false
		egg_added = false
		egg_cooking = false
		egg_ready = false
		egg_elapsed = 0.0
		flipped = false
		selected_meat = ""
		meat_cooking = false
		meat_ready = false
		meat_added = false
		meat_elapsed = 0.0
		selected_sauce = ""
		sauce_done = false
		onion_added = false
		lettuce_added = false
		cut_count = 0
		box_prepared = false
		packaged = false
		meal_served = false
		egg_timer.stop()
		meat_timer.stop()
	if drink_served:
		selected_drink = ""
		drink_making = false
		drink_ready = false
		drink_served = false
		drink_elapsed = 0.0
		drink_timer.stop()
	served = false

func _refresh_step_from_current_work() -> void:
	if not pancake_placed:
		current_step = DemoStep.PLACE_PANCAKE
		return
	if not egg_added:
		current_step = DemoStep.ADD_EGG
		return
	if egg_cooking:
		current_step = DemoStep.COOK_EGG
		return
	if not flipped:
		current_step = DemoStep.FLIP
		return
	if not meat_added:
		current_step = DemoStep.COOK_MEAT
		return
	if not sauce_done:
		current_step = DemoStep.SAUCE
		return
	if not (onion_added and lettuce_added):
		current_step = DemoStep.VEGGIES
		return
	if cut_count < CUT_TARGET:
		current_step = DemoStep.CUT
		return
	if not box_prepared:
		current_step = DemoStep.PREP_BOX
		return
	if not packaged:
		current_step = DemoStep.PACKAGE
		return
	current_step = DemoStep.SERVE

func _clear_level() -> void:
	level_cleared = true
	order_advance_pending = false
	egg_timer.stop()
	meat_timer.stop()
	drink_timer.stop()
	order_advance_timer.stop()
	dragging_type = ""
	drag_ghost.visible = false
	last_action = "达标"
	_update_ui()

func _fail_level() -> void:
	if level_failed or level_cleared:
		return
	level_failed = true
	order_advance_pending = false
	egg_timer.stop()
	meat_timer.stop()
	drink_timer.stop()
	order_advance_timer.stop()
	dragging_type = ""
	drag_ghost.visible = false
	last_action = "超时"
	_update_ui()

func _make_clickable_panel(root: Control) -> void:
	for child in root.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_make_clickable_panel(child)

func _on_cell_gui_input(event: InputEvent, cell_type: String) -> void:
	if _is_level_over():
		return
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return

	match cell_type:
		"pancake":
			if current_step == DemoStep.PLACE_PANCAKE:
				pancake_placed = true
				current_step = DemoStep.ADD_EGG
				last_action = "下锅"
		"egg":
			if current_step == DemoStep.ADD_EGG:
				egg_added = true
				egg_cooking = true
				egg_ready = false
				egg_elapsed = 0.0
				current_step = DemoStep.COOK_EGG
				last_action = "加蛋"
				egg_timer.start(EGG_COOK_TIME)
		"sausage":
			_start_meat("烤肠")
		"tenderloin":
			_start_meat("里脊")
		"dayao":
			_prepare_drink("大窑")
		"suanmei":
			_prepare_drink("酸梅汤")
		"onion":
			if current_step == DemoStep.VEGGIES:
				onion_added = true
				last_action = "洋葱"
		"lettuce":
			if current_step == DemoStep.VEGGIES:
				lettuce_added = true
				last_action = "生菜"
		"sweet_sauce":
			if current_step == DemoStep.SAUCE:
				selected_sauce = "甜醋"
				sauce_done = true
				current_step = DemoStep.VEGGIES
				last_action = "甜醋"
		"hot_sauce":
			if current_step == DemoStep.SAUCE:
				selected_sauce = "爆辣"
				sauce_done = true
				current_step = DemoStep.VEGGIES
				last_action = "爆辣"

	if current_step == DemoStep.VEGGIES and onion_added and lettuce_added:
		current_step = DemoStep.CUT
		last_action = VEGGIE_ORDER_LABEL

	_update_ui()

func _start_meat(meat_name: String) -> void:
	if _is_level_over():
		return
	if current_step not in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.COOK_MEAT] or meat_cooking or meat_ready or meat_added:
		return
	selected_meat = meat_name
	meat_cooking = true
	meat_ready = false
	meat_elapsed = 0.0
	last_action = meat_name
	meat_timer.start(MEAT_COOK_TIME)
	_update_ui()

func _prepare_drink(drink_name: String) -> void:
	if current_step == DemoStep.COMPLETE or order_advance_pending:
		return
	if selected_drink.is_empty():
		selected_drink = drink_name
		drink_making = true
		drink_ready = false
		drink_elapsed = 0.0
		last_action = "接杯 %s" % drink_name
		drink_timer.start(DRINK_MAKE_TIME)
	elif selected_drink == drink_name and drink_ready and not drink_served:
		_start_drag("drink_cup")
	_update_ui()

func _on_drink_timer_timeout() -> void:
	drink_making = false
	drink_ready = true
	last_action = "出杯 %s" % selected_drink
	_update_ui()

func _on_egg_timer_timeout() -> void:
	egg_cooking = false
	egg_ready = true
	egg_progress.value = 100.0
	egg_bar.value = 100.0
	current_step = DemoStep.FLIP
	last_action = "定型"
	_update_ui()

func _on_meat_timer_timeout() -> void:
	meat_cooking = false
	meat_ready = true
	meat_bar.value = 100.0
	_active_meat_bar().value = 100.0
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

func _on_box_button_pressed() -> void:
	if _is_level_over():
		return
	if current_step == DemoStep.PREP_BOX:
		box_prepared = true
		current_step = DemoStep.PACKAGE
		last_action = "放盒"
		_update_ui()

func _on_pancake_zone_gui_input(event: InputEvent) -> void:
	if _is_level_over():
		return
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
			if not box_prepared:
				return
			packaged = true
			current_step = DemoStep.SERVE
			last_action = "装盒"
			_update_ui()

func _on_box_area_gui_input(event: InputEvent) -> void:
	if _is_level_over():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if current_step != DemoStep.SERVE or not packaged or meal_served:
			return
		_start_drag("packaged_box")

func _on_cash_desk_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _is_level_over():
			_reset_demo()

func _start_drag(drag_type: String) -> void:
	if _is_level_over():
		return
	dragging_type = drag_type
	drag_ghost_label.text = "冷面盒" if drag_type == "packaged_box" else selected_drink
	drag_ghost.position = get_viewport().get_mouse_position() + Vector2(16, 16)
	drag_ghost.visible = true
	last_action = "拖盒" if drag_type == "packaged_box" else "拖杯"
	_update_ui()

func _finish_drag(mouse_position: Vector2) -> void:
	var target_index := _customer_index_at(mouse_position)
	if dragging_type == "packaged_box":
		if target_index == active_customer_index:
			meal_served = true
			last_action = "交餐"
			if drink_served:
				_complete_current_order()
		elif target_index != -1:
			last_action = "错客"
	elif dragging_type == "drink_cup":
		if target_index == active_customer_index and drink_ready:
			drink_ready = false
			drink_served = true
			last_action = "交饮料"
			if meal_served:
				_complete_current_order()
		elif target_index != -1:
			last_action = "错客"

	dragging_type = ""
	drag_ghost.visible = false
	_update_ui()

func _complete_current_order() -> void:
	served = true
	current_step = DemoStep.COMPLETE
	last_income = _current_order_reward()
	total_earned += last_income
	orders_completed += 1
	last_action = "收钱 +%d" % last_income
	if total_earned >= level_target_money:
		_clear_level()
		return
	order_advance_pending = true
	order_advance_timer.start(ORDER_ADVANCE_TIME)

func _on_order_advance_timer_timeout() -> void:
	if not order_advance_pending:
		return
	_advance_customer_queue()
	_start_round("新客")

func _customer_index_at(mouse_position: Vector2) -> int:
	for index in range(customer_panels.size()):
		if customer_panels[index].get_global_rect().has_point(mouse_position):
			return index
	return -1

func _update_ui() -> void:
	var progress_steps: int = min(int(current_step), STEP_LABELS.size())
	var progress_percent: float = float(progress_steps) / float(STEP_LABELS.size()) * 100.0

	subtitle_label.text = "%s / %s / %s / %s" % [order_meat, order_sauce, order_drink, VEGGIE_ORDER_LABEL]
	stat_day_label.text = "剩余 %02d" % ceili(level_time_left)
	stat_difficulty_label.text = "目标 ¥%d" % level_target_money
	stat_target_label.text = _header_hint_text()
	pressure_strip_text.text = "%s | %s | %s" % [_header_hint_text(), _selection_status_text(), _level_progress_text()]

	cash_desk_title.text = "收银"
	cash_desk_value.text = "¥ %d" % total_earned
	cash_desk_value.modulate = _judge_color() if _is_level_over() else COLOR_CASH
	cash_desk_hint.text = _cash_desk_hint_text()

	for index in range(customer_panels.size()):
		customer_names[index].text = _customer_name_text(index)
		customer_orders[index].text = _customer_order_text(index)
		customer_bars[index].value = _customer_bar_value(index)

	serve_title.text = "纸盒区"
	serve_value.text = _box_area_value_text()
	serve_gauge.value = _box_area_progress()
	serve_hint.text = _box_area_hint_text()

	meat_zone_desc.text = "点击 肉格"
	meat_status.text = _meat_status_text()
	meat_action_hint.text = _meat_action_text()
	meat_ready_button.text = "%s / 入饼" % selected_meat if not selected_meat.is_empty() else "入饼"
	meat_ready_button.disabled = not (current_step == DemoStep.COOK_MEAT and meat_ready)
	meat_bar.value = _meat_progress_percent()

	pancake_zone_desc.text = _pancake_zone_desc_text()
	pancake_state.text = _pancake_state_text()
	egg_progress.visible = egg_added and not flipped
	egg_progress.value = _egg_progress_percent()
	pancake_stage_bar.value = progress_percent
	cut_counter.visible = cut_count > 0 or current_step in [DemoStep.CUT, DemoStep.PREP_BOX, DemoStep.PACKAGE, DemoStep.SERVE, DemoStep.COMPLETE]
	cut_counter.text = "切块 %d / %d" % [cut_count, CUT_TARGET]

	pancake_desc.text = "完成" if pancake_placed else "点击"
	pancake_bar.value = 100.0 if pancake_placed else 18.0

	egg_desc.text = _egg_desc_text()
	egg_bar.value = _egg_progress_percent() if egg_added else 22.0

	sausage_desc.text = _meat_cell_desc("烤肠")
	tenderloin_desc.text = _meat_cell_desc("里脊")
	sausage_bar.value = _meat_cell_bar("烤肠")
	tenderloin_bar.value = _meat_cell_bar("里脊")
	dayao_text.text = _drink_cell_desc("大窑")
	suanmei_text.text = _drink_cell_desc("酸梅汤")
	dayao_bar.value = _drink_cell_bar("大窑")
	suanmei_bar.value = _drink_cell_bar("酸梅汤")

	onion_desc.text = "已加" if onion_added else "点击"
	onion_bar.value = 100.0 if onion_added else 38.0
	lettuce_desc.text = "已加" if lettuce_added else "点击"
	lettuce_bar.value = 100.0 if lettuce_added else 46.0

	sweet_sauce_text.text = "已刷" if selected_sauce == "甜醋" else "点击"
	hot_sauce_text.text = "已刷" if selected_sauce == "爆辣" else "点击"
	sweet_sauce_bar.value = 100.0 if selected_sauce == "甜醋" else 58.0
	hot_sauce_bar.value = 100.0 if selected_sauce == "爆辣" else 31.0
	sauce_hint.text = _sauce_hint_text()

	paper_boxes_desc.text = _box_state_text()
	paper_boxes_button.text = _box_button_text()
	paper_boxes_button.disabled = current_step != DemoStep.PREP_BOX
	chopping_board_button.disabled = true

	for index in range(customer_panels.size()):
		_set_customer_focus(index)
	_set_focus(serve_panel, current_step in [DemoStep.PACKAGE, DemoStep.SERVE] and not meal_served, served)
	_set_focus(pancake_cell, current_step == DemoStep.PLACE_PANCAKE, pancake_placed)
	_set_focus(egg_cell, current_step == DemoStep.ADD_EGG, egg_added)
	_set_choice_focus(sausage_cell, "烤肠")
	_set_choice_focus(tenderloin_cell, "里脊")
	_set_choice_focus(dayao_cell, "大窑")
	_set_choice_focus(suanmei_cell, "酸梅汤")
	_set_focus(pancake_zone, current_step in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.CUT, DemoStep.PACKAGE], current_step >= DemoStep.SERVE)
	_set_focus(meat_panel, current_step in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.COOK_MEAT], meat_added)
	_set_choice_focus(sweet_sauce_cell, "甜醋")
	_set_choice_focus(hot_sauce_cell, "爆辣")
	_set_focus(onion_cell, current_step == DemoStep.VEGGIES and not onion_added, onion_added)
	_set_focus(lettuce_cell, current_step == DemoStep.VEGGIES and not lettuce_added, lettuce_added)

func _roll_order() -> void:
	if customer_queue.is_empty():
		customer_queue.append(_make_customer())
	var current_customer: Dictionary = customer_queue[0]
	order_meat = String(current_customer["meat"])
	order_sauce = String(current_customer["sauce"])
	order_drink = String(current_customer["drink"])
	active_customer_index = 0

func _current_step_label() -> String:
	if level_failed:
		return "失败"
	if level_cleared:
		return "过关"
	if current_step == DemoStep.COMPLETE:
		return "完成"
	return STEP_LABELS[int(current_step)]

func _selected_summary_text() -> String:
	var meat_text := selected_meat if not selected_meat.is_empty() else "待选"
	var sauce_text := selected_sauce if not selected_sauce.is_empty() else "待选"
	var drink_text := selected_drink if not selected_drink.is_empty() else "待做"
	var veg_text := "双菜" if onion_added and lettuce_added else ("单菜" if onion_added or lettuce_added else "待加")
	return "%s / %s / %s / %s" % [meat_text, sauce_text, drink_text, veg_text]

func _customer_name_text(index: int) -> String:
	if index >= customer_queue.size():
		return "--"
	var serial := int(customer_queue[index]["serial"])
	if index == active_customer_index:
		return "%02d · 当前" % serial
	return "%02d · 排队" % serial

func _customer_order_text(index: int) -> String:
	if index >= customer_queue.size():
		return ""
	var customer: Dictionary = customer_queue[index]
	var order_text := "%s / %s / %s / %s" % [String(customer["meat"]), String(customer["sauce"]), String(customer["drink"]), VEGGIE_ORDER_LABEL]
	if index == active_customer_index and current_step == DemoStep.COMPLETE:
		return "%s / 已交" % order_text
	return order_text

func _customer_bar_value(index: int) -> float:
	if index >= customer_queue.size():
		return 0.0
	if index == active_customer_index:
		if served:
			return 100.0
	return clampf(float(customer_queue[index]["patience_left"]) / float(customer_queue[index]["patience_total"]) * 100.0, 0.0, 100.0)

func _selection_match_percent() -> float:
	var total := 5.0
	var matched := 0.0
	if selected_meat.is_empty() or selected_meat == order_meat:
		matched += 1.0
	if selected_sauce.is_empty() or selected_sauce == order_sauce:
		matched += 1.0
	if selected_drink.is_empty() or selected_drink == order_drink:
		matched += 1.0
	if onion_added:
		matched += 1.0
	if lettuce_added:
		matched += 1.0
	return matched / total * 100.0

func _stage_progress_percent() -> float:
	if egg_cooking:
		return _egg_progress_percent()
	if meat_cooking or meat_ready:
		return _meat_progress_percent()
	if current_step == DemoStep.CUT:
		return float(cut_count) / float(CUT_TARGET) * 100.0
	return 100.0 if current_step == DemoStep.COMPLETE else 28.0

func _egg_progress_percent() -> float:
	if not egg_added:
		return 0.0
	if egg_ready or flipped:
		return 100.0
	if egg_cooking:
		return minf(100.0, egg_elapsed / EGG_COOK_TIME * 100.0)
	return 12.0

func _meat_progress_percent() -> float:
	if selected_meat.is_empty():
		return 0.0
	if meat_added:
		return 100.0
	if meat_ready:
		return 100.0
	if meat_cooking:
		return minf(100.0, meat_elapsed / MEAT_COOK_TIME * 100.0)
	return 18.0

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

func _meat_action_text() -> String:
	if current_step in [DemoStep.COOK_EGG, DemoStep.FLIP] and selected_meat.is_empty():
		return "可并行 开煎"
	if meat_cooking:
		return "等待 起锅"
	if meat_ready and current_step == DemoStep.COOK_MEAT:
		return "点击 入饼"
	if meat_added:
		return "已回饼"
	return "待起锅"

func _pancake_zone_desc_text() -> String:
	if _is_level_over():
		return "点收银台 重开"
	if current_step == DemoStep.COOK_EGG:
		return "煎蛋定型 / 同步开煎"
	if current_step == DemoStep.FLIP:
		return "上滑 翻面"
	if current_step == DemoStep.CUT:
		return "狂点 切块"
	if current_step in [DemoStep.PREP_BOX, DemoStep.PACKAGE]:
		return "右侧 纸盒"
	return "点击面饼 / 点击鸡蛋 / 上滑翻面"

func _pancake_state_text() -> String:
	if current_step == DemoStep.COMPLETE:
		return _judge_text()
	if served:
		return "完成"
	if meal_served:
		return "交餐"
	if packaged:
		return "装盒"
	if box_prepared:
		return "备盒"
	if cut_count >= CUT_TARGET:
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

func _egg_desc_text() -> String:
	if egg_cooking:
		return "定型"
	if egg_ready or flipped:
		return "完成"
	return "点击" if not egg_added else "待煎"

func _meat_cell_desc(meat_name: String) -> String:
	if selected_meat == meat_name:
		if meat_added:
			return "入饼"
		if meat_ready:
			return "起锅"
		if meat_cooking:
			return "煎制"
		return "已选"
	return "点击"

func _meat_cell_bar(meat_name: String) -> float:
	if selected_meat == meat_name:
		return _meat_progress_percent()
	return 24.0 if current_step in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.COOK_MEAT] else 14.0

func _active_meat_bar() -> ProgressBar:
	return sausage_bar if selected_meat == "烤肠" else tenderloin_bar

func _sauce_hint_text() -> String:
	if _is_level_over():
		return "已封单"
	if current_step == DemoStep.SAUCE:
		return "点击 %s" % order_sauce
	if sauce_done:
		return "%s 已刷" % selected_sauce
	return "待刷酱"

func _box_state_text() -> String:
	if level_cleared:
		return "已过关"
	if level_failed:
		return "未达标"
	if served:
		return "已交单"
	if meal_served:
		return "餐已交"
	if packaged:
		return "盒已满"
	if box_prepared:
		return "空盒"
	if current_step == DemoStep.PREP_BOX:
		return "点纸盒堆"
	return "待纸盒"

func _box_button_text() -> String:
	if current_step == DemoStep.PREP_BOX:
		return "放盒"
	return "纸盒堆"

func _box_area_value_text() -> String:
	if level_cleared:
		return "过关"
	if level_failed:
		return "失败"
	if served:
		return "已交单"
	if meal_served:
		return "餐已交"
	if packaged:
		return "冷面盒"
	if box_prepared:
		return "空盒"
	return "待放盒"

func _box_area_progress() -> float:
	if served:
		return 100.0
	if meal_served:
		return 100.0
	if packaged:
		return 100.0
	if box_prepared:
		return 52.0
	return 8.0

func _box_area_hint_text() -> String:
	if _is_level_over():
		return "点收银台 重开"
	if meal_served and not drink_served:
		return _drink_delivery_hint_text()
	if current_step == DemoStep.PREP_BOX:
		return "点纸盒堆 放盒"
	if current_step == DemoStep.PACKAGE:
		return "点成品 入盒"
	if current_step == DemoStep.SERVE:
		return "拖纸盒 给客人"
	if current_step == DemoStep.COMPLETE:
		return "自动收钱 换客"
	return "等纸盒"

func _selection_status_text() -> String:
	if level_cleared:
		return "过关"
	if level_failed:
		return "失败"
	if meal_served and not drink_served:
		return "待饮料"
	if current_step == DemoStep.COMPLETE:
		return _judge_text()
	if _has_order_mistake():
		return "偏单"
	return "制作中"

func _has_order_mistake() -> bool:
	return (not selected_meat.is_empty() and selected_meat != order_meat) or (not selected_sauce.is_empty() and selected_sauce != order_sauce) or (not selected_drink.is_empty() and selected_drink != order_drink)

func _is_order_match() -> bool:
	return served and meal_served and drink_served and selected_meat == order_meat and selected_sauce == order_sauce and selected_drink == order_drink and onion_added and lettuce_added

func _judge_text() -> String:
	return "完美" if _is_order_match() else "偏单"

func _judge_color() -> Color:
	if level_cleared:
		return COLOR_DONE
	if level_failed:
		return COLOR_BAD
	if current_step == DemoStep.COMPLETE:
		return COLOR_DONE if _is_order_match() else COLOR_BAD
	if _has_order_mistake():
		return COLOR_BAD
	return Color.WHITE

func _header_hint_text() -> String:
	if level_cleared:
		return "达标 过关"
	if level_failed:
		return "超时 失败"
	if meal_served and not drink_served:
		return _drink_delivery_hint_text()
	if drink_ready and not drink_served:
		return "拖饮料 给客人"
	return STEP_HINTS[current_step]

func _level_progress_text() -> String:
	return "¥%d / ¥%d" % [total_earned, level_target_money]

func _drink_delivery_hint_text() -> String:
	if selected_drink.is_empty():
		return "点饮料机"
	if drink_making:
		return "等待 出杯"
	if drink_ready:
		return "拖饮料 给客人"
	if drink_served:
		return "饮料已交"
	return "点饮料机"

func _drink_cell_desc(drink_name: String) -> String:
	if selected_drink == drink_name:
		if drink_served:
			return "已交"
		if drink_ready:
			return "拖给客人"
		if drink_making:
			return "制作中"
		return "待出"
	return "点击"

func _drink_cell_bar(drink_name: String) -> float:
	if selected_drink == drink_name:
		if drink_served or drink_ready:
			return 100.0
		if drink_making:
			return minf(100.0, drink_elapsed / DRINK_MAKE_TIME * 100.0)
		return 24.0
	return 56.0 if drink_name == order_drink and not _is_level_over() else 24.0

func _current_order_reward() -> int:
	return PERFECT_REWARD if _is_order_match() else PARTIAL_REWARD

func _cash_desk_hint_text() -> String:
	if level_cleared:
		return "达标 / 点收银台"
	if level_failed:
		return "未达标 / 点收银台"
	if current_step == DemoStep.COMPLETE:
		return "%s / +%d" % [_judge_text(), last_income]
	return "自动收钱 / %s" % last_action

func _set_focus(control: Control, active: bool, done: bool) -> void:
	if done:
		control.modulate = COLOR_DONE
	elif active:
		control.modulate = COLOR_ACTIVE
	else:
		control.modulate = COLOR_PENDING

func _set_customer_focus(index: int) -> void:
	if level_failed:
		customer_panels[index].modulate = COLOR_BAD if index == active_customer_index else COLOR_PENDING
		return
	if level_cleared:
		customer_panels[index].modulate = COLOR_DONE if index == active_customer_index else COLOR_PENDING
		return
	if index == active_customer_index:
		_set_focus(customer_panels[index], current_step != DemoStep.COMPLETE, served)
	else:
		customer_panels[index].modulate = COLOR_PENDING

func _set_choice_focus(control: Control, expected_value: String) -> void:
	var selected_value: String = ""
	if control == sweet_sauce_cell or control == hot_sauce_cell:
		selected_value = selected_sauce
	elif control == dayao_cell or control == suanmei_cell:
		selected_value = selected_drink
	else:
		selected_value = selected_meat

	if not selected_value.is_empty():
		if selected_value == expected_value:
			control.modulate = COLOR_DONE
		elif current_step != DemoStep.COMPLETE:
			control.modulate = COLOR_BAD
		else:
			control.modulate = COLOR_PENDING
	elif (control == sweet_sauce_cell or control == hot_sauce_cell) and current_step == DemoStep.SAUCE:
		control.modulate = COLOR_ACTIVE
	elif (control == dayao_cell or control == suanmei_cell) and not _is_level_over():
		control.modulate = COLOR_ACTIVE
	elif (control == sausage_cell or control == tenderloin_cell) and current_step in [DemoStep.COOK_EGG, DemoStep.FLIP, DemoStep.COOK_MEAT]:
		control.modulate = COLOR_ACTIVE
	else:
		control.modulate = COLOR_PENDING

extends Node

func _ready() -> void:
	print("\n========================================================")
	print("  ЗАПУСК ТЕСТОВ: ЗАЩИТА ОТ ДВОЙНОЙ УЛЬТЫ ЖОАНА")
	print("========================================================\n")
	
	var bm: BattleManager = BattleManager.new()
	bm.phase = BattleManager.Phase.RUNNING
	
	var joan: CombatUnit = JoanSpiritAbilities.create_unit(0)
	assert(joan != null, "Жоан должен быть создан")
	
	var enemy: CombatUnit = CombatUnit.new()
	enemy.id = "dummy_enemy"
	enemy.display_name = "Манекен"
	enemy.is_ally = false
	enemy.stats.hp = 1000.0
	enemy.stats.max_hp = 1000.0
	
	bm.allies = [joan]
	bm.enemies = [enemy]
	
	# Сценарий 1: Другой ультимейт уже исполняется (_is_processing_ult_queue = true)
	# Проверяем нахождение в очереди и защиту от спама в очереди
	bm._is_processing_ult_queue = true
	joan.set_meta("joan_spirit_form", false)
	joan.set_meta("joan_last_wish", 12)
	joan.energy = 12.0
	joan.max_energy = 12.0
	
	bm.queue_ultimate(joan)
	assert(joan in bm.ult_queue, "Жоан должен быть добавлен в ult_queue")
	assert(int(joan.get_meta("joan_last_wish", 0)) == 0, "Желания Жоана должны сразу списаться до 0")
	assert(bm.ult_queue.size() == 1, "Размер ult_queue должен быть равен 1")
	print("  [PASS] Добавление в ult_queue немедленно списывает желания.")
	
	# Второй вызов queue_ultimate пока Жоан в очереди (спам кликов)
	bm.queue_ultimate(joan)
	assert(bm.ult_queue.size() == 1, "Повторный вызов queue_ultimate не должен дублировать ульт в очереди!")
	print("  [PASS] Спам нажатий во время ожидания в ult_queue успешно заблокирован.")
	
	# Сценарий 2: Симуляция активного исполнения ультимейта Жоана
	bm.ult_queue.clear()
	bm.active_ult_unit = joan
	
	# Попытка нажать ульт во время анимации / выполнения (когда он active_ult_unit)
	bm.queue_ultimate(joan)
	assert(bm.ult_queue.is_empty(), "Ульт не должен ставиться в очередь, пока Жоан активен в active_ult_unit!")
	print("  [PASS] Попытка активации во время выполнения ультимейта (active_ult_unit) успешно заблокирована.")
	
	# Сценарий 3: Завершение ультимейта и проверка при недостатке желаний
	bm.active_ult_unit = null
	bm._is_processing_ult_queue = false
	# У Жоана сейчас 0 желаний
	bm.queue_ultimate(joan)
	assert(bm.ult_queue.is_empty(), "Ульт не должен ставиться в очередь, если недостаточно желаний (< 12)!")
	assert(bm.active_ult_unit == null, "active_ult_unit не должен устанавливаться при нехватке желаний")
	print("  [PASS] Блокировка ультимейта при недостатке желаний работает корректно.")
	
	# Сценарий 4: Форма Духа (требуется 8 желаний)
	bm._is_processing_ult_queue = true
	joan.set_meta("joan_spirit_form", true)
	joan.set_meta("joan_last_wish", 8)
	bm.queue_ultimate(joan)
	assert(joan in bm.ult_queue, "Жоан в форме Духа должен встать в очередь при 8 желаниях")
	assert(int(joan.get_meta("joan_last_wish", 0)) == 0, "Желания в форме Духа должны уменьшиться на 8")
	
	bm.queue_ultimate(joan)
	assert(bm.ult_queue.size() == 1, "Повторный клик в форме Духа должен быть заблокирован")
	print("  [PASS] В форме Духа списание 8 желаний и защита от повторного клика работают корректно.")
	
	print("\n--------------------------------------------------------")
	print("  РЕЗУЛЬТАТ: Все сценарии защиты от спама ультимейта пройдены!")
	print("========================================================\n")
	get_tree().quit(0)

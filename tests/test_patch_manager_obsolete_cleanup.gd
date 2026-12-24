extends SceneTree

func _init() -> void:
	print("\n--- ТЕСТ: PATCH MANAGER ЗАЩИТА ОТ УСТАРЕВШИХ ПАТЧЕЙ ---")
	var PM_SCRIPT = load("res://scripts/updater/patch_manager.gd")
	var pm = PM_SCRIPT.new()
	print("Base build version: ", PM_SCRIPT.BASE_BUILD_VERSION)

	# 1. Проверяем сравнение версий
	assert(PM_SCRIPT.compare_versions("1.7", "1.8.0") < 0, "1.7 должна быть меньше 1.8.0")
	assert(PM_SCRIPT.compare_versions("1.7.2", "1.8.0") < 0, "1.7.2 должна быть меньше 1.8.0")
	assert(PM_SCRIPT.compare_versions("1.8.0", "1.8.0") == 0, "1.8.0 должна быть равна 1.8.0")
	assert(PM_SCRIPT.compare_versions("1.8.1", "1.8.0") > 0, "1.8.1 должна быть больше 1.8.0")
	print("✓ compare_versions работает корректно!")

	# 2. Проверяем сравнение версий с базовой версией
	assert(PM_SCRIPT.compare_versions("1.7", PM_SCRIPT.BASE_BUILD_VERSION) <= 0, "1.7 должна считаться устаревшей")
	assert(PM_SCRIPT.compare_versions("1.7.2", PM_SCRIPT.BASE_BUILD_VERSION) <= 0, "1.7.2 должна считаться устаревшей")
	assert(PM_SCRIPT.compare_versions("1.8.0", PM_SCRIPT.BASE_BUILD_VERSION) <= 0, "1.8.0 не должна монтировать старый патч")
	assert(PM_SCRIPT.compare_versions("1.8.1", PM_SCRIPT.BASE_BUILD_VERSION) > 0, "1.8.1 новее базовой версии")

	# 3. Вызываем load_existing_patches и убеждаемся, что версия остается BASE_BUILD_VERSION
	pm.load_existing_patches()
	print("Current version after load_existing_patches: ", pm.CURRENT_VERSION)
	assert(pm.CURRENT_VERSION == PM_SCRIPT.BASE_BUILD_VERSION, "CURRENT_VERSION должна оставаться BASE_BUILD_VERSION")

	print("✓ Все проверки защиты патч-менеджера успешно пройдены!")
	quit(0)

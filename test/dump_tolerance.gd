extends SceneTree
## Mide cuántos segundos por consulta aguanta cada noche de los 3 modos (Plan 9.14, docs/43 §4): el mayor tiempo por
## consulta con el que todavía se sobrevive (BalanceModel.survives: nada vence, Trust en 30 o más y la holgura alcanza).
## Sirve para volver a calibrar la escalera de las dificultades. No es una prueba.
## Uso (unos minutos): $G --headless --path "$PWD" -s res://test/dump_tolerance.gd -- [semillas] 2>&1 | tr -d '\r' | grep aguanta
## Sin argumento, 20 semillas, como test_balance.gd.

const BalanceModel := preload("res://test/balance_model.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var seeds := int(args[0]) if not args.is_empty() else 20
	var catalog: ContentCatalog = load("res://data/catalog.tres")
	for difficulty: DifficultyData in catalog.difficulties:
		var balance := difficulty.balance_for(catalog.balance)
		var row: Array[String] = []
		for night: NightData in difficulty.nights:
			row.append("%.0f" % BalanceModel.tolerance(night, balance, seeds, catalog.friends))
		print("%s aguanta (s por consulta, noches 1 a 5): %s" % [difficulty.id, " · ".join(row)])
	quit()

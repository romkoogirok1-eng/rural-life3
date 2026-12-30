extends SceneTree
var failed = false

func _initialize():
	run()

func frames(n):
	for i in n:
		await physics_frame

func check(ok, name):
	print(("OK   " if ok else "FAIL ") + name)
	failed = failed or not ok

func run():
	var m = load("res://Main.tscn").instantiate()
	root.add_child(m)
	await frames(30)
	check(m.player.position.y > -0.2, "гравець стоїть на землі")
	m.player.position = m.tractor.position + Vector3(2, 0, 0)
	m.on_button("use")
	check(m.driving, "посадка в трактор")
	var start = m.tractor.position
	m.hud.held[0] = "gas"
	await frames(60)
	check(m.tractor.position.distance_to(start) > 1.0, "трактор їде")
	m.hud.held.clear()
	await frames(240)
	m.on_button("use")
	check(not m.driving, "вихід із трактора")
	m.player.position = m.world.bales[0].position + Vector3(-1.5, -0.5, 0)
	m.on_button("act")
	check(m.carried != null, "взяти тюк")
	m.on_button("act")
	check(m.carried == null, "покласти тюк")
	print("SMOKE FAILED" if failed else "SMOKE OK")
	quit(1 if failed else 0)

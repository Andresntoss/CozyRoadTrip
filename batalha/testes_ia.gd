extends SceneTree
const Tela = preload("res://batalha/duelo_debug.gd")

func _initialize() -> void:
	_testar.call_deferred()

func _testar() -> void:
	var base := []
	for ritmo: int in [1, 2, 4]:
		var tela := Tela.new()
		root.add_child(tela)
		tela._controle(1)
		if tela._automatico() or tela._estado.pets.has(5):
			quit(1)
			return
		tela._controle(2)
		while tela._ritmo != ritmo:
			tela._velocidade()
		tela._process(0.8 / ritmo)
		if tela._tempo < 0.79 or tela._tempo > 0.81:
			quit(1)
			return
		for passo in range(300):
			if tela.motor.resultado != "":
				break
			tela._process(1.21 / ritmo)
			if tela._estado.pets.has(5) and not tela.motor.visao(0).pets.has(5):
				quit(1)
				return
		print(ritmo, "x ", tela.motor.resultado, " rodada ", tela.motor.rodada)
		if tela.motor.resultado == "" or (ritmo > 1 and base != tela.motor.eventos):
			quit(1)
			return
		base = tela.motor.eventos.duplicate(true)
		tela.free()
	quit(0)

extends SceneTree
const Motor = preload("res://batalha/motor.gd")
const Calculo = preload("res://batalha/calculo.gd")
const A := ["soprino", "musgato", "marecula"]
const B := ["cinzeiro", "ferruxo", "farolento"]
var erros := 0
var total := 0
var usados := {}

func checar(ok: bool, caso: String) -> void:
	total += 1
	if not ok:
		push_error(caso)
		erros += 1

func novo() -> Motor:
	var m := Motor.new(Calculo.new(12))
	checar(m.iniciar(A,B), "iniciar")
	return m

func _initialize() -> void:
	var m := Motor.new(Calculo.new(12))
	checar(not m.iniciar(["marecula","marevia","musgato"],B), "linha repetida")
	checar(m.iniciar(A,B), "reiniciar após entrada inválida")
	checar(not m.visao(0).pets.has(5) and not m.visao(1).pets.has(2), "reserva oculta")
	checar(m.vez() == 0 and not m.agir(["13",5]), "reserva fora do alvo")
	checar(m.agir(["inverter",1]) and m.vez() == 3 and m._pets[1].frente, "inverter")
	checar(m.agir(["08",1]) and m.vez() == 1, "aliado mantém ação")
	m._pets[1].estagios.atk = -2
	checar(m.agir(["trocar",1]) and m.vez() == 4, "troca consome ação")
	checar(m._pets[1].estagios.is_empty() and m.agir(["11",0]), "limpeza e provocar")
	checar(m.rodada == 2 and m._pets[1].hp == 100 and m._pets[1].status == "queimadura", "reserva congelada")
	checar(m.vez() == 0 and ["13",4] in m.acoes() and ["13",3] not in m.acoes(), "alvo forçado")
	checar(["trocar",0] in m.acoes() and ["14",4] not in m.acoes(), "troca sob provocar")
	m.calculo.dados = m.calculo.dados.duplicate(true)
	m.calculo.dados.formas.soprino.golpes = ["14","15"]
	checar(m.agir(["25",4]) and m._pets[0].hp < 70, "desespero")
	usados["25"] = true
	m = novo()
	m._pets[3].hp = 1
	checar(m.agir(["13",3]) and m.vez() == 1 and not m._pets[4].frente, "vaga preservada")
	checar(m.agir(["17",4]) and m.agir(["19",1]), "concluir rodada")
	checar(m.vez() == 5 and m.agir(["entrar",1]) and m._pets[4].frente and m.rodada == 2, "entrada")
	m = novo()
	m._pets[3].hp = 1
	m._pets[4].hp = 1
	checar(m.agir(["13",3]) and m.agir(["16",4]) and m.rodada == 2 and m._pets[5].frente, "dupla derrotada")
	m = novo()
	for i in [0,3]:
		m._pets[i].hp = 1
		m._pets[i].status = "veneno"
	m._ordem.clear()
	m._avancar()
	checar(m.agir(["entrar",1]) and m.agir(["entrar",0]) and m.rodada == 2, "dupla reposição")
	m = novo()
	m._pets[0].status = "queimadura"
	m._pets[0].hp = 4
	m._fim_rodada()
	checar(m._pets[0].hp == 4, "saldo simultâneo")
	m._pets[0].status = "sonolencia"
	m._pets[0].estagios.def = -1
	m._fim_rodada()
	checar(m._pets[0].sono == 1, "sono")
	m._vida(0,-1)
	checar(m._pets[0].status == "" and m._pets[0].estagios.def == -1, "acordar")
	m.rodada = 30
	m._ordem.clear()
	m._avancar()
	checar(m.resultado == "empate" and m.vez() == -1 and m._pets[2].hp == 0, "fadiga inclui reserva")
	for seed_id in range(300):
		var historico := simular(seed_id)
		checar(historico == simular(seed_id), "reprodução %d" % seed_id)
	checar(usados.size() == 25, "cobertura de golpes")
	print("0.0.2 • %d verificações, %d falhas, %d golpes" % [total, erros, usados.size()])
	quit(1 if erros else 0)

func simular(semente: int) -> Array:
	var motor := Motor.new(Calculo.new(semente))
	var rng := RandomNumberGenerator.new()
	rng.seed = semente + 1
	var ids := ["soprino","musgato","marecula","cinzeiro","ferruxo","farolento","marco_lito"]
	var times := []
	for lado in range(2):
		var opcoes := ids.duplicate()
		var t := []
		for pos in range(3):
			t.append(opcoes.pop_at(rng.randi_range(0,opcoes.size()-1)))
		times.append(t)
	checar(motor.iniciar(times[0],times[1]), "equipes")
	for passo in range(180):
		if motor.resultado != "":
			break
		var lista := motor.acoes()
		if lista.is_empty():
			break
		var cmd: Array = lista[rng.randi_range(0,lista.size()-1)]
		if cmd[0] in motor.calculo.dados.golpes:
			usados[cmd[0]] = true
		checar(motor.agir(cmd), "ação legal")
		for t: Array in motor._times:
			checar(t[0] != t[1] and t[1] != t[2] and t[0] != t[2], "formação")
	checar(motor.resultado != "" and motor.rodada <= 30, "impasse %d" % semente)
	return motor.eventos

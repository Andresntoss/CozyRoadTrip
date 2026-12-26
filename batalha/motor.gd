extends RefCounted
## Duelo 2+1. Cada índice identifica um indivíduo durante toda a partida.
## A formação contém os índices em ordem de frente, retaguarda e reserva.
const Calculo = preload("res://batalha/calculo.gd")
const FRENTE := 0
const ATRAS := 1
const RESERVA := 2
var calculo: Calculo
var rodada := 0
var resultado := ""
var eventos: Array[Dictionary] = []
var _pets: Array[Dictionary] = []
var _ordem: Array[int] = []
var _reposicoes: Array[int] = []
var _times: Array = [[0, 1, 2], [3, 4, 5]]

func _init(nucleo: Calculo) -> void:
	calculo = nucleo

## Usar uma instância nova por duelo. Aceita IDs ou {id, iv, ev}.
func iniciar(a: Array, b: Array) -> bool:
	if rodada != 0 or a.size() != 3 or b.size() != 3:
		return false
	var fichas: Array[Dictionary] = []
	for time: Array in [a, b]:
		var presentes := {}
		for entrada: Variant in time:
			if entrada is String:
				entrada = {"id": entrada}
			if not entrada is Dictionary or not entrada.get("id") is String:
				return false
			if not entrada.get("iv", {}) is Dictionary or not entrada.get("ev", {}) is Dictionary:
				return false
			var f := calculo.ficha(entrada.id, entrada.get("iv", {}), entrada.get("ev", {}))
			if f.is_empty():
				return false
			var linhagem: String = calculo.dados.formas[f.id].linhagem
			if presentes.has(linhagem):
				return false
			presentes[linhagem] = true
			f.merge({"sono": 0, "provocador": -1, "revelado": presentes.size() < 3})
			fichas.append(f)
	_pets = fichas
	_abrir()
	return true

func _lado(i: int) -> int:
	return 0 if i < 3 else 1

func _vivo(i: int) -> bool:
	return i >= 0 and _pets[i].hp > 0

func _campo(i: int) -> bool:
	return _vivo(i) and _times[_lado(i)][RESERVA] != i

func _par(i: int) -> int:
	for j: int in _times[_lado(i)].slice(0, 2):
		if j != i and _vivo(j):
			return j
	return -1

func _apoio(i: int) -> Dictionary:
	var j := _par(i)
	return _pets[j] if j >= 0 else {}

func _posicoes() -> void:
	for t: Array in _times:
		for pos in range(3):
			var f: Dictionary = _pets[t[pos]]
			f.frente = pos == FRENTE
			if pos != RESERVA:
				f.revelado = true
			if not _campo(f.provocador):
				f.provocador = -1

func _abrir() -> void:
	rodada += 1
	_posicoes()
	var spd := {}
	for i in range(6):
		if _campo(i):
			spd[i] = calculo.atributo(_pets[i], "spd", _apoio(i))
			_ordem.append(i)
	# Embaralhar antes da ordenação estável evita enviesar os empates.
	for i in range(_ordem.size() - 1, 0, -1):
		var j := calculo.rng.randi_range(0, i)
		var salvo := _ordem[i]
		_ordem[i] = _ordem[j]
		_ordem[j] = salvo
	for i in range(1, _ordem.size()):
		var atual := _ordem[i]
		var j := i
		while j > 0 and spd[_ordem[j - 1]] < spd[atual]:
			_ordem[j] = _ordem[j - 1]
			j -= 1
		_ordem[j] = atual
	eventos.append({"rodada": rodada, "ordem": _ordem.duplicate()})

func vez() -> int:
	if not _reposicoes.is_empty():
		return _times[_reposicoes[0]][RESERVA]
	return -1 if _ordem.is_empty() else _ordem[0]

## Cópia para a interface e a IA. O histórico integral é privado do simulador.
func visao(lado: int) -> Dictionary:
	if rodada == 0 or lado not in [0, 1]:
		return {}
	var vistos := {}
	for i in range(6):
		if lado == _lado(i):
			vistos[i] = _pets[i].duplicate(true)
		elif _pets[i].revelado:
			var f: Dictionary = _pets[i]
			vistos[i] = {"id": f.id, "hp": f.hp, "max": f.atributos.hp, "status": f.status,
				"estagios": f.estagios.duplicate(), "sono": f.sono, "provocador": f.provocador}
	var opcoes: Array = acoes() if vez() >= 0 and _lado(vez()) == lado else []
	return {"rodada": rodada, "vez": vez(), "times": _times.duplicate(true), "pets": vistos,
		"fila": _ordem.duplicate(), "acoes": opcoes, "resultado": resultado}

## Cada comando é [nome ou ID de golpe, alvo ou posição].
func acoes() -> Array:
	var i := vez()
	if i < 0:
		return []
	if not _reposicoes.is_empty():
		return [["entrar", FRENTE], ["entrar", ATRAS]]
	var opcoes := []
	var f: Dictionary = _pets[i]
	var p: int = f.provocador
	var t: Array = _times[_lado(i)]
	var aliado := _par(i)
	for id: String in calculo.dados.formas[f.id].golpes:
		var g: Dictionary = calculo.dados.golpes[id]
		if p >= 0:
			if g.poder > 0:
				opcoes.append([id, p])
		elif g.alvo == "usuario":
			opcoes.append([id, i])
		elif g.alvo == "aliado":
			if aliado >= 0:
				opcoes.append([id, aliado])
		else:
			for j: int in _times[1 - _lado(i)].slice(0, 2):
				if _vivo(j):
					opcoes.append([id, j])
	if p >= 0 and opcoes.is_empty():
		opcoes.append(["25", p])
	if aliado >= 0 and p < 0:
		opcoes.append(["inverter", aliado])
	if _vivo(t[RESERVA]):
		opcoes.append(["trocar", FRENTE])
		opcoes.append(["trocar", ATRAS])
	return opcoes

func agir(comando: Array) -> bool:
	if comando not in acoes():
		return false
	var i := vez()
	var chave: String = comando[0]
	var j: int = comando[1]
	eventos.append({"ator": i, "acao": chave, "destino": j})
	if chave == "entrar":
		var lado: int = _reposicoes.pop_front()
		_inserir(lado, i, j)
		if _reposicoes.is_empty():
			_abrir()
		return true
	_ordem.pop_front()
	var f: Dictionary = _pets[i]
	f.provocador = -1
	match chave:
		"inverter":
			_inserir(_lado(i), i, int(f.frente))
		"trocar":
			var t: Array = _times[_lado(i)]
			var reserva: int = t[RESERVA]
			t[t.find(i)] = reserva
			t[RESERVA] = i
			f.estagios.clear()
			f.critico = 0
			for pet: Dictionary in _pets:
				if pet.provocador == i:
					pet.provocador = -1
			_inserir(_lado(i), reserva, j)
		_:
			_golpe(chave, i, j)
	_avancar()
	return true

func _inserir(lado: int, i: int, pos: int) -> void:
	var t: Array = _times[lado]
	if t[RESERVA] == i:
		var vaga := ATRAS if _vivo(t[FRENTE]) else FRENTE
		t[RESERVA] = t[vaga]
		t[vaga] = i
	if t[pos] != i:
		t[1-pos] = t[pos]
		t[pos] = i
	_posicoes()

func _estagio(f: Dictionary, chave: String, delta: int) -> void:
	var limite := calculo.cfg.limite
	f.estagios[chave] = clampi(int(f.estagios.get(chave, 0)) + delta, -limite, limite)

func _status(f: Dictionary, nome: String) -> void:
	if nome.is_empty() or f.status == "":
		f.status = nome
		f.sono = 0

func _vida(i: int, delta: int) -> void:
	if not _vivo(i) or delta == 0:
		return
	var f: Dictionary = _pets[i]
	var anterior: int = f.hp
	f.hp = clampi(anterior + delta, 0, f.atributos.hp)
	if delta < 0 and f.status == "sonolencia":
		_status(f, "")
	eventos.append({"individuo": i, "variacao": f.hp - anterior, "hp": f.hp})

func _golpe(id: String, i: int, j: int) -> void:
	var u: Dictionary = _pets[i]
	var alvo: Dictionary = _pets[j]
	var r := calculo.golpe(id, u, alvo, _apoio(j))
	if r.real > 0:
		eventos.append({"dano": r.real, "critico": r.critico})
		_vida(j, -r.real)
		if alvo.hp == 0:
			eventos.append({"nocaute":i})
		_vida(i, -r.recuo)
		_vida(i if u.frente else _par(i), r.cura)
		if alvo.frente and alvo.passiva == "rede_micelial" and calculo.rng.randf() < calculo.cfg.chance_esporos:
			_status(u, "paralisia")
	match id:
		"02": _estagio(u, "sp_def", -1)
		"03": _status(alvo, "")
		"04": _estagio(alvo, "spd", -1)
		"08": _status(alvo, "queimadura")
		"10": _estagio(alvo, "atk", -1)
		"11": alvo.provocador = i
		"12":
			_estagio(u, "def", 2)
			_estagio(u, "spd", -1)
		"14": _status(alvo, "paralisia")
		"15": _estagio(alvo, "spd", 2)
		"17": _status(alvo, "veneno")
		"18":
			var teto := roundi(u.atributos.hp * calculo.dados.golpes[id].transferencia)
			var valor := mini(teto, mini(u.hp - 1, alvo.atributos.hp - alvo.hp))
			_vida(i, -valor)
			_vida(j, valor)
		"20": _estagio(alvo, "sp_def", 2)
		"21": _estagio(alvo, "sp_atk", -1)
		"24": _status(alvo, "sonolencia")

func _terminou() -> bool:
	var vivos := [false, false]
	for i in range(6):
		if _vivo(i):
			vivos[_lado(i)] = true
	if vivos[0] and vivos[1]:
		return false
	resultado = "empate" if vivos[0] == vivos[1] else ("a" if vivos[0] else "b")
	_ordem.clear()
	eventos.append({"resultado": resultado})
	return true

func _avancar() -> void:
	if _terminou():
		return
	_posicoes()
	for i in range(6):
		if not _campo(i):
			_ordem.erase(i)
	var lados := [false, false]
	for i in range(6):
		if _campo(i):
			lados[_lado(i)] = true
	if not _ordem.is_empty() and lados[0] and lados[1]:
		return
	# Sem oponentes em campo, encerrar a rodada antes de repor a dupla.
	_ordem.clear()
	_fim_rodada()
	if _terminou():
		return
	for lado in range(2):
		var t: Array = _times[lado]
		if _vivo(t[0]) and _vivo(t[1]):
			continue
		if _vivo(t[2]):
			if _vivo(t[0]) or _vivo(t[1]):
				_reposicoes.append(lado)
			else:
				_inserir(lado, t[2], FRENTE)
		elif _vivo(t[1]):
			_inserir(lado, t[1], FRENTE)
	_posicoes()
	if _reposicoes.is_empty():
		_abrir()

func _fim_rodada() -> void:
	var cfg := calculo.cfg
	var saldo := [0, 0, 0, 0, 0, 0]
	for i in range(6):
		if not _campo(i):
			continue
		var f: Dictionary = _pets[i]
		var maximo: int = f.atributos.hp
		match f.status:
			"veneno": saldo[i] -= roundi(maximo * cfg.veneno_hp)
			"queimadura": saldo[i] -= roundi(maximo * cfg.queimadura_hp)
		var parceiro := _apoio(i)
		if not parceiro.is_empty() and not parceiro.frente and parceiro.passiva == "rede_micelial":
			saldo[i] += roundi(maximo * cfg.regeneracao)
	for i in range(6):
		_vida(i, saldo[i])
		if _campo(i) and _pets[i].status == "sonolencia":
			_pets[i].sono = mini(cfg.limite, _pets[i].sono + 1)
	var taxa := calculo.fadiga(rodada)
	if taxa > 0:
		for i in range(6):
			_vida(i, -roundi(_pets[i].atributos.hp * taxa))

extends RefCounted
## Estima os adversários pelos atributos básicos da espécie revelada.
const Calculo = preload("res://batalha/calculo.gd")
var _calc := Calculo.new(0)

func escolher(v: Dictionary) -> Array:
	var melhor := []
	var pontos := -INF
	for cmd: Array in v.acoes:
		var valor := _avaliar(v, cmd)
		if valor > pontos:
			pontos = valor
			melhor = cmd
	return melhor

func _avaliar(v: Dictionary, cmd: Array) -> float:
	var id: String = cmd[0]
	if not _calc.dados.golpes.has(id):
		return 0.0
	if _calc.dados.golpes[id].poder == 0:
		return 0.0
	var i: int = cmd[1]
	var visto: Dictionary = v.pets[i]
	var alvo := _calc.ficha(visto.id)
	alvo.merge(visto, true)
	alvo.frente = i == v.times[0][0] or i == v.times[1][0]
	var autor: Dictionary = v.pets[v.vez]
	var golpe := _calc.golpe(id, autor, alvo, {}, true)
	var valor := float(golpe.real) - 0.5 * float(golpe.recuo)
	if golpe.real >= alvo.hp:
		valor += 200.0
	if golpe.recuo >= autor.hp:
		valor -= 80.0
	return maxf(1.0, valor)

extends SceneTree
const Calculo = preload("res://batalha/calculo.gd")
var total := 0
var erros := 0

func testar(ok: bool, caso: String) -> void:
	total += 1
	if not ok:
		push_error(caso)
		erros += 1

func _initialize() -> void:
	var m := Calculo.new(123)
	var c := m.dados
	testar(c.formas.size() == 14 and c.golpes.size() == 25 and c.passivas.size() == 7, "catálogo")
	for id: String in c.formas:
		var f: Dictionary = c.formas[id]
		var soma := 0
		for n: int in f.base.values():
			soma += n
		testar(soma == (450 if id == f.linhagem else 500), id)
		testar(c.passivas.has(f.passiva) and f.golpes.size() == 4, id)
		var vistos := {}
		for g: String in f.golpes:
			testar(c.golpes.has(g) and not vistos.has(g) and g != "25", id + g)
			vistos[g] = true
			for outro: String in c.formas:
				var r := m.golpe(g, m.ficha(id), m.ficha(outro), {}, true)
				testar((r.dano > 0) == (c.golpes[g].poder > 0), id + g + outro)
	testar(c.tipos.size() == 7, "tipos")
	for a: String in c.tipos:
		for b: String in c.tipos:
			testar(c.tipos[a][b] == -c.tipos[b][a], a + b)
		testar(c.tipos[a].values().count(1) == 2 and c.tipos[a].values().count(-1) == 2, a)
	testar(m.pontos("marevia","marecula") == 5 and m.pontos("marecula","ferruxo") == 2, "treino")
	m.dados = c.duplicate(true)
	m.dados.formas.ferruxo.tipo = "agua"
	testar(m.pontos("marecula","ferruxo") == 3, "outra linhagem")
	m.dados = c
	testar(m.ficha("musgato", {}, {"atk":20,"hp":20,"spd":1}).is_empty(), "total EV")
	testar(m.ficha("musgato", {"hp":21}).is_empty(), "máximo IV")
	testar(m.ficha("musgato", {}, {"spd":-1}).is_empty(), "EV negativo")
	testar(m.ficha("cinzeiro", {"spd":20},{"spd":20}).atributos.spd == 130, "treino máximo")
	testar(is_equal_approx(m.metodo_d(60,100,100)*m.cfg.stab,27), "D simétrico")
	testar(is_equal_approx(m.metodo_d(60,100,25),40), "expoente")
	var fogo := m.ficha("cinzeiro")
	var ar := m.ficha("soprino")
	ar.estagios.spd = -3
	ar.status = "paralisia"
	testar(m.atributo(ar,"spd") == 125, "imunidade")
	ar.frente = false
	testar(is_equal_approx(m.atributo(ar,"spd"),79.6875), "reduções voltam")
	testar(is_equal_approx(m.atributo(fogo,"spd",ar),110), "vento")
	fogo.frente = false
	testar(is_equal_approx(m.chance(fogo),0.30), "crítico +2")
	var agua := m.ficha("marecula")
	agua.hp = 5
	var estado := m.rng.state
	var recuo := m.golpe("25",fogo,agua,{},true)
	testar(recuo.recuo == 5 and agua.hp == 5 and estado == m.rng.state, "recuo real e prévia")
	testar(m.golpe("01",agua,fogo,{},true).dano == 55, "STAB e fraqueza")
	testar(m.fadiga(10) == 0 and is_equal_approx(m.fadiga(16),0.30) and m.fadiga(31) == 1,"fadiga")
	var outro_motor := Calculo.new(123)
	m.cfg = m.cfg.duplicate()
	m.cfg.variar = true
	outro_motor.cfg = m.cfg
	for i in range(100):
		testar(m.golpe("05",fogo,ar) == outro_motor.golpe("05",fogo,ar), "semente")
	print("Monster Taming 0.0.1 • %d verificações, %d falhas" % [total, erros])
	quit(1 if erros else 0)

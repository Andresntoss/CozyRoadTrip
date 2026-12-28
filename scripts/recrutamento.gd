extends RefCounted

const Salvamento := preload("res://scripts/salvamento.gd")
const Inventario := preload("res://scripts/inventario.gd")
const Catalogo := preload("res://criaturas/catalogo.gd")
const CHANCE := 0.2
const LIMITE := 3

const Jornada = preload("res://criaturas/jornada.gd")
var j: Jornada
var catalogo: Catalogo = preload("res://criaturas/catalogo.tres")
var _salvamento: Salvamento
var _inventario: Inventario


func _init(salvamento: Salvamento, inventario: Inventario) -> void:
	_salvamento = salvamento
	_inventario = inventario
	for secao: String in ["encontros", "colecao"]:
		if not _salvamento.dados.has(secao):
			_salvamento.dados[secao] = []


func encontros() -> Array:
	return _salvamento.dados["encontros"]


func colecao() -> Array:
	return _salvamento.dados["colecao"]


func carregar(jornada: Jornada) -> void:
	j = jornada
	var antigos: Array = j.d.get("especiais",[]).map(func(i): return int(i))
	for i in encontros().size():
		if encontros()[i] is String:
			encontros()[i] = _grupo(i in antigos,encontros()[i])
		var g: Dictionary = encontros()[i]
		for p: Dictionary in g.membros:
			for a: String in p.iv:
				p.iv[a] = int(p.iv[a])
	j.d.erase("especiais")

func _grupo(especial: bool, primeiro := "") -> Dictionary:
	var opcoes := catalogo.formas.keys().filter(func(id): return catalogo.formas[id].linhagem == id and id != primeiro)
	opcoes.shuffle()
	if primeiro:
		opcoes.push_front(primeiro)
	var membros := []
	for id: String in opcoes.slice(0,3):
		var iv := {}
		for a: String in Jornada.ATR:
			iv[a] = j.rng.randi_range(0,j.calc.cfg.iv_max)
		membros.append({"id":id,"iv":iv,"shiny":j.rng.randi_range(1,32 if especial else 512)==1,"tentou":false})
		j.visto(id)
	return {"origem":j.rota(),"especial":especial,"membros":membros,"venceu":false}

func encontrar(especial := false) -> bool:
	if encontros().size() >= LIMITE:
		return false
	encontros().append(_grupo(especial))
	_salvamento.gravar()
	return true

func concluir(i: int, venceu: bool) -> void:
	if venceu:
		encontros()[i].venceu = true
	else:
		encontros().remove_at(i)
	_salvamento.gravar()

func pode_oferecer(i: int, k: int) -> bool:
	return i >= 0 and i < encontros().size() and encontros()[i].venceu and k >= 0 and k < 3 and not encontros()[i].membros[k].tentou and _inventario.quantidade(Inventario.AGRADO) > 0

func oferecer(i: int, k: int) -> bool:
	if not pode_oferecer(i,k):
		return false
	var g: Dictionary = encontros()[i]
	var membro: Dictionary = g.membros[k]
	membro.tentou = true
	var sucesso := j.rng.randf() < CHANCE
	if sucesso:
		var p := {"id_individual":"%d-%d" % [Time.get_unix_time_from_system(),randi()],
			"origem":g.get("origem",Jornada.Biomas.NOMES[0]),"especie":membro.id,"shiny":membro.shiny,"iv":membro.iv.duplicate()}
		colecao().append(p)
		j.capturar(p,g.especial)
	if g.membros.all(func(m): return m.tentou):
		encontros().remove_at(i)
	_inventario.consumir(Inventario.AGRADO)
	return sucesso

func nome(m: Dictionary) -> String:
	return ("✦ " if m.shiny else "") + catalogo.formas[m.id].nome

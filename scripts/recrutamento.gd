extends RefCounted
## Encontros reservados, captura e coleção. Provisório: o sorteio e a coleção
## são da frente Criaturas pelo CONTRATO.md. O catálogo dela é apenas lido.

const Salvamento := preload("res://scripts/salvamento.gd")
const Inventario := preload("res://scripts/inventario.gd")
const Catalogo := preload("res://criaturas/catalogo.gd")
const CHANCE := 0.6
const LIMITE := 3
const TIPOS: Dictionary = {"agua": "Água", "fogo": "Fogo", "terra": "Terra", "ar": "Ar",
	"natureza": "Natureza", "artificial": "Artificial", "espirito": "Espírito"}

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


## Sorteia uma forma básica. Retorna false se a reserva estiver cheia.
func encontrar() -> bool:
	if encontros().size() >= LIMITE:
		return false
	var basicas := catalogo.formas.keys().filter(
		func(id: String) -> bool: return catalogo.formas[id].linhagem == id)
	encontros().append(basicas.pick_random())
	if j:
		j.visto(encontros().back())
	_salvamento.gravar()
	return true


## Gasta 1 agrado. Na falha, o encontro continua reservado.
func oferecer(indice: int) -> bool:
	if indice < 0 or indice >= encontros().size() or _inventario.quantidade(Inventario.AGRADO) < 1:
		return false
	var capturou := randf() < CHANCE
	if capturou:
		colecao().append({"id_individual": "%d-%d" % [Time.get_unix_time_from_system(), randi()],
			"especie": encontros().pop_at(indice), "apelido": "", "favorito": false,
			"shiny": false, "iv": {}, "ev": {}})
		if j:
			j.capturar(colecao().back(),indice in j.d.especiais)
			j.d.especiais.erase(indice)
			for k in j.d.especiais.size():
				if j.d.especiais[k] > indice:
					j.d.especiais[k] -= 1
	_inventario.consumir(Inventario.AGRADO) # grava tudo de uma vez
	return capturou


func nome(id: String) -> String:
	return catalogo.formas.get(id, {}).get("nome", id)


func descricao(id: String) -> String:
	var f: Dictionary = catalogo.formas.get(id, {})
	if f.is_empty():
		return id
	var b: Dictionary = f.base
	return "%s | %s | %s | %s\nHP %d  ATK %d  DEF %d  SP.ATK %d  SP.DEF %d  SPD %d" % [
		f.nome, TIPOS.get(f.tipo, f.tipo), f.arquetipo, catalogo.passivas[f.passiva].nome,
		b.hp, b.atk, b.def, b.sp_atk, b.sp_def, b.spd]

extends RefCounted
## Uma sessão controla o resultado e a pausa de um único duelo por vez.
signal voltar(grupo: int, venceu: bool)
const Duelo := preload("res://batalha/duelo_debug.gd")
var tela: Duelo
var _pausa_anterior: bool
const World := preload("res://scripts/world.gd")
const Recrutamento := preload("res://scripts/recrutamento.gd")
var _mundo: World
var _recrutamento: Recrutamento
var _batalha := -1
const Jornada = preload("res://criaturas/jornada.gd")
var _j: Jornada

func _init(mundo: World, recruta: Recrutamento) -> void:
	_mundo = mundo
	_recrutamento = recruta
	_j = recruta.j

func iniciar(grupo: int) -> Duelo:
	_batalha = grupo
	_pausa_anterior = _mundo.pausado
	_mundo.pausado = true
	_mundo.hide()
	tela = Duelo.new()
	tela.usar_fichas(_j.equipe.map(func(id):
		var p: Dictionary = _j.pets[id]
		return {"id":p.especie,"iv":p.iv,"ev":p.ev,"shiny":p.get("shiny",false)}))
	if _batalha >= 0:
		tela.grupo(_recrutamento.encontros()[_batalha].membros)
	tela.finalizado.connect(_fim_batalha)
	tela.sair.connect(encerrar)
	return tela

func encerrar() -> void:
	var venceu := tela.motor.resultado == "a"
	if _batalha >= 0 and tela.motor.resultado == "":
		_recrutamento.concluir(_batalha,false)
	tela.hide()
	tela.queue_free()
	tela = null
	_mundo.pausado = _pausa_anterior
	_mundo.show()
	var grupo := _batalha
	_batalha = -1
	voltar.emit(grupo,venceu)

func _fim_batalha(motor: RefCounted) -> void:
	if _batalha >= 0:
		_recrutamento.concluir(_batalha,motor.resultado == "a")
	_j.resultado(motor)

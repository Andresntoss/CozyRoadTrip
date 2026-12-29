extends RefCounted
## Inventário compartilhado: a viagem adiciona, o recrutamento consome.

signal mudou

const Salvamento := preload("res://scripts/salvamento.gd")
const AGRADO := "agrado"
const MOEDA := "moeda"
const NOMES: Dictionary = {AGRADO: "Agrado",MOEDA:"Moeda"}

var _salvamento: Salvamento


func _init(salvamento: Salvamento) -> void:
	_salvamento = salvamento
	if not _salvamento.dados.has("inventario"):
		_salvamento.dados["inventario"] = {}


func quantidade(id: String) -> int:
	return int(_salvamento.dados["inventario"].get(id, 0))


func adicionar(id: String, qtd: int = 1) -> void:
	_definir(id, quantidade(id) + maxi(qtd, 0))


## Retorna false, sem consumir nada, se não houver o suficiente.
func consumir(id: String, qtd: int = 1) -> bool:
	if qtd <= 0 or quantidade(id) < qtd:
		return false
	_definir(id, quantidade(id) - qtd)
	return true


func _definir(id: String, qtd: int) -> void:
	_salvamento.dados["inventario"][id] = qtd
	_salvamento.gravar()
	mudou.emit()


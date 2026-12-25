extends SceneTree
const Main = preload("res://scripts/main.gd")
var erros := 0

func _initialize() -> void:
	_testar.call_deferred()

func _checar(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		erros += 1

func _testar() -> void:
	var cena := Main.new()
	root.add_child(cena)
	for ligacao: Dictionary in cena.tree_exiting.get_connections():
		cena.tree_exiting.disconnect(ligacao.callable)
	cena._abrir("criaturas")
	cena._painel.size = Vector2(960,160)
	await process_frame
	await process_frame
	var c := cena._colecao
	_checar(c.is_visible_in_tree() and not cena._mundo.pausado, "Viagem")
	_checar(c._ficha.text == "Farolento | Espírito | Atacante misto | Chama Errante", "Ficha")
	_checar(c._stats.text.begins_with("HP 75"), "HP")
	for n in c.get_children():
		_checar(Rect2(Vector2.ZERO,Vector2(960,160)).encloses(n.get_rect()),str(n.get_rect()))
	c._linhas[3].pressed.emit()
	c._posicoes[0].pressed.emit()
	_checar(c.equipe == [1,0,4], "Duplicata bloqueada")
	c._posicoes[1].pressed.emit()
	_checar(c.equipe == [1,3,4], "Segundo Musgato")
	c._posicoes[0].pressed.emit()
	_checar(c.equipe == [3,1,4], "Inversão")
	c._abaixo.pressed.emit()
	c._linhas[6].pressed.emit()
	c._posicoes[2].pressed.emit()
	var ids := ["musgato","soprino","marco_lito"]
	_checar(c.escalacao() == ids, "Reserva")
	cena._abrir("inventario")
	_checar(not c.visible and cena._texto.visible, "Inventário")
	cena._abrir("criaturas")
	cena._alternar_duelo()
	var v := cena._duelo.motor.visao(0)
	for i in range(3):
		_checar(v.pets[i].id == ids[i], "F5")
	cena._alternar_duelo()
	_checar(c.escalacao() == ids, "Retorno")
	print("Coleção • %d falhas" % erros)
	quit(1 if erros else 0)

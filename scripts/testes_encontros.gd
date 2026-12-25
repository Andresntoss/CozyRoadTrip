extends SceneTree
const Main = preload("res://scripts/main.gd")
var erros := 0

func _initialize() -> void:
	_testar.call_deferred()

func _tecla(tecla: Key) -> void:
	var evento := InputEventKey.new()
	evento.keycode = tecla
	evento.pressed = true
	root.push_input(evento)
	evento = evento.duplicate()
	evento.pressed = false
	root.push_input(evento)

func _verificar(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		erros += 1

func _testar() -> void:
	var jogo := Main.new()
	root.add_child(jogo)
	var r := jogo._recrutamento
	# Isola o inventário e a coleção do teste sem escrever no save.
	r._salvamento.pode_gravar = false
	r._salvamento.dados = {"encontros": [], "colecao": [], "inventario": {}}
	jogo._espera = 0
	jogo._coleta = 0
	var inicial := jogo._colecao.lista.size()
	_tecla(KEY_F7)
	_verificar(r.encontros().size() == 1 and jogo._botao_encontro.visible, "F7")
	jogo._botao_encontro.pressed.emit()
	_verificar(jogo._ofertas.get_child(0).disabled, "Sem agrado")
	_tecla(KEY_F7)
	_tecla(KEY_F7)
	_tecla(KEY_F7)
	_verificar(r.encontros().size() == 3 and jogo._resultado.contains("cheia"), "Limite")
	seed(42)
	for i in range(20):
		_tecla(KEY_F6)
		jogo._ofertas.get_child(0).pressed.emit()
		_verificar(jogo._inventario.quantidade(Main.Inventario.AGRADO) == 0, "Consumo")
		if not r.colecao().is_empty():
			break
	_verificar(r.encontros().size() == 2 and jogo._colecao.lista.size() == inicial+1, "Captura")
	_tecla(KEY_F5)
	_tecla(KEY_F7)
	_verificar(r.encontros().size() == 2, "F7 bloqueado no duelo")
	_tecla(KEY_ESCAPE)
	jogo._process(Main.INTERVALO_ENCONTRO)
	_verificar(r.encontros().size() == 3, "Encontro automático")
	print("Encontros • %d falhas" % erros)
	quit(int(erros > 0))

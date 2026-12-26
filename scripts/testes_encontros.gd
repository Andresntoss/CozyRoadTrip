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
	jogo.salvamento = Main.Salvamento.new()
	jogo.salvamento.pode_gravar = false
	root.add_child(jogo)
	var r := jogo._recrutamento
	jogo._espera = 0
	jogo._coleta = 0
	var inicial := jogo._j.pets.size()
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
		if r.colecao().size() > inicial:
			break
	_verificar(r.encontros().size() == 2 and jogo._j.pets.size() == inicial+1, "Captura")
	_tecla(KEY_F5)
	_tecla(KEY_F7)
	_verificar(r.encontros().size() == 2, "F7 bloqueado no duelo")
	_tecla(KEY_ESCAPE)
	jogo._process(Main.INTERVALO_ENCONTRO)
	_verificar(r.encontros().size() == 3, "Encontro automático")
	var hud := jogo._hud
	_verificar(hud.velocidade.text.contains("60 km/h"),"Velocidade inicial")
	hud.velocidade.pressed.emit()
	_verificar(jogo._kmh() == 90,"Acelerador")
	_tecla(KEY_F4)
	_verificar(jogo._kmh() == 30,"Ritmo lento")
	_tecla(KEY_F4)
	jogo._j.d.km = 49.99
	_tecla(KEY_SPACE)
	jogo._process(1.2)
	_verificar(jogo._j.d.km == 49.99 and hud.velocidade.text.contains("0 km/h"),"Pausa")
	_verificar(hud.barra.tooltip_text.contains("cheia") and hud.barra.value > 49.9,"Aviso e progresso")
	r.encontros().clear()
	_tecla(KEY_SPACE)
	jogo._process(1.2)
	_verificar(hud.total.text.begins_with("50.01") and hud.barra.value < 0.02 and r.encontros().size()==1,"Virada de 50 km")
	for largura in [640,960,1280]:
		jogo._mundo.largura = largura
		jogo._posicionar_hud()
		_verificar(not hud.get_global_rect().intersects(jogo._botoes.get_global_rect()),"Sobreposição %d" % largura)
	print("Encontros • %d falhas" % erros)
	quit(int(erros > 0))

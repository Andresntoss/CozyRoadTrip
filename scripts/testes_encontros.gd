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
	_verificar(r.encontros().size() == 1 and jogo._interface._botao_encontro.visible, "F7")
	jogo._interface._botao_encontro.pressed.emit()
	_verificar(not r.pode_oferecer(0,0),"Sem vitória")
	var grupo: Dictionary = r.encontros()[0]
	var especies := {}
	for m: Dictionary in grupo.membros:
		especies[m.id] = true
	_verificar(especies.size()==3,"Três espécies")
	grupo.membros[0].shiny = true
	jogo._interface.encontros._ofertas.get_child(0).pressed.emit()
	_verificar(jogo._duelo.selvagem and jogo._duelo._nome(3).begins_with("✦"),"Batalha shiny")
	_tecla(KEY_ESCAPE)
	_verificar(jogo._duelo.confirmar_fuga,"Confirmar fuga")
	_tecla(KEY_ESCAPE)
	_verificar(not jogo._duelo.confirmar_fuga,"Cancelar fuga")
	_tecla(KEY_F5)
	jogo._duelo.sair.emit()
	_verificar(r.encontros().is_empty(),"Fuga")
	jogo._espera = 0
	jogo._process(599.0)
	_verificar(r.encontros().is_empty(),"Antes dos 10 minutos")
	jogo._process(1.0)
	_verificar(r.encontros().size()==1,"Encontro aos 10 minutos")
	# Confronto completo contra IA.
	jogo._interface.encontros._escolher_grupo(0)
	jogo._duelo._controle(2)
	for passo in 300:
		if jogo._duelo.motor.resultado != "":
			break
		jogo._duelo._process(1.3)
	var venceu := jogo._duelo.motor.resultado == "a"
	_verificar(jogo._duelo.motor.resultado != "","Fim")
	_tecla(KEY_ESCAPE)
	_verificar(r.encontros().size()==int(venceu),"Resultado")
	if not venceu:
		r.encontrar()
		r.concluir(0,true)
		jogo._interface.encontros._escolher_grupo(0)
	jogo._inventario.consumir(Main.Inventario.AGRADO,jogo._inventario.quantidade(Main.Inventario.AGRADO))
	_verificar(jogo._interface.encontros._ofertas.get_child(0).disabled,"Guardar sem agrado")
	for i in 3:
		_tecla(KEY_F6)
	var m: Dictionary = r.encontros()[0].membros[0]
	m.shiny = true
	var original := m.duplicate(true)
	for s in 100:
		jogo._j.rng.seed = s
		if jogo._j.rng.randf() < r.CHANCE:
			jogo._j.rng.seed = s
			break
	jogo._interface.encontros._ofertas.get_child(0).pressed.emit()
	_verificar(r.colecao().size()==inicial+1 and r.colecao().back().iv==original.iv and r.colecao().back().shiny,"Captura e IV")
	jogo._interface.encontros._oferecer(0)
	_verificar(jogo._inventario.quantidade(Main.Inventario.AGRADO)==2,"Sem repetir")
	jogo._interface.encontros._selecionar_grupo(-1)
	jogo._interface.encontros._escolher_grupo(0)
	jogo._interface.encontros._oferecer(1)
	jogo._interface.encontros._oferecer(2)
	_verificar(r.encontros().is_empty(),"Grupo concluído")
	_tecla(KEY_F7)
	_tecla(KEY_F7)
	_tecla(KEY_F7)
	_tecla(KEY_F7)
	_verificar(r.encontros().size()==3 and jogo._interface.encontros._resultado.contains("cheia"),"Limite")
	_tecla(KEY_F5)
	_tecla(KEY_F7)
	_verificar(r.encontros().size()==3,"F7 bloqueado no duelo")
	_tecla(KEY_ESCAPE)
	var hud := jogo._interface._hud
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
	var b := jogo._mundo.biomas
	b.avancar(6)
	_verificar(b.cobre==1 and jogo._j.rota()=="Vale dos Gigantes" and r.encontros()[0].origem==jogo._j.rota(),"Bioma e origem aos 50 km")
	jogo._interface.debug.bioma_escolhido.emit(1)
	b.avancar(1)
	_verificar(b.cobre==0 and jogo._j.rota()=="Vale dos Gigantes","Prévia sem alterar viagem")
	jogo._interface.debug.bioma_escolhido.emit(0)
	b.avancar(6)
	_verificar(b.cobre==1,"Retorno ao natural")
	b.iniciar(100)
	_verificar(b.cobre==0,"Floresta aos 100 km")
	for largura in [640,960,1280]:
		jogo._mundo.largura = largura
		jogo._interface._posicionar_hud()
		_verificar(not hud.get_global_rect().intersects(jogo._interface._botoes.get_global_rect()),"Sobreposição %d" % largura)
	print("Encontros • %d falhas" % erros)
	quit(int(erros > 0))

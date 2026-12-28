extends SceneTree
const Main = preload("res://scripts/main.gd")
const Trafego = preload("res://scripts/trafego.gd")
var erros := 0

func _initialize() -> void:
	testar.call_deferred()

func verificar(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		erros += 1

func testar() -> void:
	var jogo := Main.new()
	jogo.salvamento = Main.Salvamento.new()
	jogo.salvamento.pode_gravar = false
	root.add_child(jogo)
	var mundo := jogo._mundo
	var t := mundo.trafego
	# O teste controla o delta mesmo enquanto aguarda o desenho de um quadro.
	mundo.set_process(false)
	mundo.largura = 960
	jogo._interface._botao_debug.pressed.emit()
	mundo.largura = 960
	jogo._interface.dimensionar(1)
	await process_frame
	var painel := jogo._interface.debug
	for b in painel.trafego:
		verificar(jogo._interface._painel.get_global_rect().encloses(b.get_global_rect()),"Limites do Debug")
		for outro in painel.climas + painel.comandos.values():
			verificar(not b.get_global_rect().intersects(outro.get_global_rect()),"Sobreposição")
	t.avancar(16.0,960,2.0)
	verificar(t.fase==Trafego.Fase.APROXIMACAO,"Sorteio natural")
	for ritmo: float in [1.0,2.0,3.0]:
		mundo.multiplicador = ritmo
		for tipo in 3:
			painel.trafego[tipo].pressed.emit()
			verificar(int(t.tipo)==tipo,"Prévia")
			var inicio := t.x
			mundo.pausado = true
			mundo._process(1.0)
			verificar(t.x==inicio,"Pausa")
			mundo.pausado = false
			var lado := 0
			var cruzamentos := 0
			for i in 2400:
				var x := t.x
				t.avancar(1.0/30,960,ritmo)
				if t.fase==Trafego.Fase.LADO:
					lado += 1
				if (x<480) != (t.x<480):
					cruzamentos += 1
					mundo.queue_redraw()
					await process_frame
				if t.fase==Trafego.Fase.ESPERA:
					break
			verificar(t.fase==Trafego.Fase.ESPERA,"Fim do evento")
			if tipo==2:
				verificar(cruzamentos==1 and t.x<0,"Ciclista")
			else:
				verificar(cruzamentos==3 and t.x>960 and absi(lado-360)<=2,"Emparelhamento")
	verificar(jogo._recrutamento.encontros().is_empty(),"Reserva independente")
	print("Tráfego • %d falhas" % erros)
	quit(int(erros>0))

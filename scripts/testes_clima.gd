extends SceneTree
const Clima = preload("res://scripts/clima.gd")
const Main = preload("res://scripts/main.gd")
var falhas := 0

func _initialize() -> void:
	testar.call_deferred()

func conferir(ok: bool, nome: String) -> void:
	if not ok:
		falhas += 1
		push_error(nome)

func testar() -> void:
	var c := Clima.new()
	c.carregar({"clima":{"segundos":0.0,"semente":123}})
	var fases := {0:1.0,5:1.0,6:0.5,7:0.0,12:0.0,17:0.0,18:0.5,19:1.0,24:1.0}
	for h: int in fases:
		c.dados.segundos = h*Clima.HORA
		c.avancar(0)
		conferir(is_equal_approx(c.noite,fases[h]),"Hora %d" % h)
	conferir(c.hora==0.0,"Ciclo de 60 minutos")
	var choveu := false
	var nevoa := false
	var meteoros := false
	for i in range(2000):
		c.avancar(180.0 if i else 65.0)
		choveu = choveu or c.chuva==1.0
		nevoa = nevoa or c.neblina==1.0
		if c.tempestade:
			meteoros = true
			conferir(c.noite==1.0 and c.chuva+c.neblina==0.0,"Meteoros em noite limpa")
	conferir(choveu and nevoa and meteoros,"Sorteios naturais")
	var copia := Clima.new()
	copia.carregar(JSON.parse_string(JSON.stringify({"clima":c.dados})))
	conferir(c.hora==copia.hora and c.chuva==copia.chuva and c.neblina==copia.neblina and c.tempestade==copia.tempestade,"Reabertura")
	var jogo := Main.new()
	jogo.salvamento = Main.Salvamento.new()
	jogo.salvamento.pode_gravar = false
	root.add_child(jogo)
	var mundo := jogo._mundo
	var antes := mundo.clima.tempo
	mundo.multiplicador = 3.0
	mundo._process(150.0)
	conferir(mundo.clima.tempo==antes+150.0 and mundo.clima.hora==9.0,"Independência da velocidade")
	mundo.pausado = true
	var ui := jogo._interface
	mundo.largura = 960
	ui.dimensionar(1)
	await process_frame
	var fechar := ui._botoes.get_child(-1) as Button
	var rect := ui._botao_debug.get_global_rect()
	var x := fechar.get_global_rect()
	conferir(fechar.text=="X" and absf(rect.end.x-x.end.x)<1 and rect.position.y>=x.end.y,"Debug abaixo do X")
	ui._botao_debug.pressed.emit()
	await process_frame
	mundo.largura = 960
	ui.dimensionar(1)
	await process_frame
	for botao: Button in ui.debug.climas:
		conferir(ui._painel.get_global_rect().encloses(botao.get_global_rect()),"Área de prévia")
	conferir(ui.debug.is_visible_in_tree(),"Abrir Debug")
	var ev := InputEventKey.new()
	ev.keycode = KEY_F8
	ev.pressed = true
	root.push_input(ev)
	conferir(mundo.clima.previa==0,"F8 livre")
	for i in Clima.PREVIAS.size():
		var indice := (i+1)%Clima.PREVIAS.size()
		ui.debug.climas[indice].pressed.emit()
		await process_frame
		conferir(mundo.clima.previa==indice,"Prévia pelo painel")
	var saldo := jogo._inventario.quantidade(Main.Inventario.AGRADO)
	ui.debug.comandos[KEY_F6].pressed.emit()
	conferir(jogo._inventario.quantidade(Main.Inventario.AGRADO)==saldo+1,"Agrado pelo painel")
	ui.debug.comandos[KEY_ESCAPE].pressed.emit()
	conferir(not ui.painel_aberto(),"Fechar Debug")
	conferir(mundo.clima.tempo==antes+150.0 and mundo.clima.hora==9.0,"Pausa e retorno da prévia")
	print("Clima • %d falhas" % falhas)
	quit(int(falhas>0))

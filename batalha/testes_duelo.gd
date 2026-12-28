extends SceneTree
const Main = preload("res://scripts/main.gd")
var cena: Main
var erros := 0

func _initialize() -> void:
	_teste.call_deferred()

func _tecla(codigo: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = codigo
	ev.pressed = true
	root.push_input(ev)
	ev = ev.duplicate()
	ev.pressed = false
	root.push_input(ev)

func _clicar(txt: String) -> bool:
	for n in cena._duelo._tela.get_children():
		if n is Button and (n.text == txt or (txt != "" and n.text.begins_with(txt))) and not n.disabled:
			var centro: Vector2 = n.get_global_rect().get_center()
			for pressionado: bool in [true,false]:
				var mouse := InputEventMouseButton.new()
				mouse.button_index = MOUSE_BUTTON_LEFT
				mouse.position = centro
				mouse.pressed = pressionado
				root.push_input(mouse, true)
			return true
	push_error("Botão ausente: " + txt)
	erros += 1
	return false

func _verificar(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		erros += 1

func _teste() -> void:
	cena = Main.new()
	cena.salvamento = Main.Salvamento.new()
	cena.salvamento.pode_gravar = false
	root.add_child(cena)
	for ligacao: Dictionary in cena.tree_exiting.get_connections():
		cena.tree_exiting.disconnect(ligacao.callable)
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1360, 558)
	await process_frame
	_tecla(KEY_F5)
	await process_frame
	if cena._duelo == null:
		quit(1)
		return
	var d := cena._duelo
	_verificar(cena._mundo.pausado and not cena._mundo.visible, "viagem")
	print("arena ", d.size, " viewport ", root.size)
	_verificar(d.size.x > 0 and d._tela.scale.x > 0, "dimensão")
	_verificar(d._palco.atores.size()==4,"Quatro criaturas em campo")
	_verificar(d.Palco.PES[0].x>d.Palco.PES[1].x and d.Palco.PES[2].x<d.Palco.PES[3].x,"Vanguardas ao centro")
	var palco := d.Palco.new()
	d.add_child(palco)
	for id: String in d.motor.calculo.dados.formas:
		for i in [0,3]:
			var rect := palco.adicionar(i,id,0,false,false)
			var sprite: Sprite2D = palco.atores[i].sprite
			var lado := 1 if i==0 else 0
			_verificar(sprite.texture==d.Palco.poses[id][lado] and rect.has_area(),"Pose "+id)
			var a: Dictionary = palco.atores[i]
			_verificar(is_equal_approx(rect.end.y,a.pe.y),"Base "+id)
			_verificar(a.sombra==a.pe if id in ["farolento","fuliastro"] else a.sombra.y<a.pe.y,"Contato "+id)
			var rara := palco.adicionar(i,id,0,false,false,true)
			var variante: Sprite2D = palco.atores[i].sprite
			var basica := d.Palco.REGIOES.has(id)
			var esperada: Texture2D = d.Palco.raras[id][lado] if basica else sprite.texture
			_verificar(variante.texture==esperada and (variante.texture!=sprite.texture)==basica,"Variante "+id)
			_verificar(rara==rect and palco.atores[i].sombra==a.sombra,"Geometria Shiny "+id)
	d.remove_child(palco)
	palco.free()
	var esperados := [Rect2(556,551,254,67),Rect2(823,551,250,67),Rect2(556,630,254,67),Rect2(823,630,250,67),Rect2(1107,551,218,35),Rect2(1107,597,218,35),Rect2(1107,643,218,35),Rect2(949,9,111,34)]
	for b in d._tela.get_children():
		if b is Button:
			esperados.erase(b.get_rect())
	_verificar(esperados.is_empty(),"Botões fora da referência "+str(esperados))
	_clicar("Rajada")
	_verificar(d._selecionado == "13","seleção")
	_clicar("")
	_verificar(d.motor.vez() == 3,"lado B")
	_clicar("Trocar")
	_clicar("Retaguarda")
	_verificar(d.motor.vez() == 1,"lado A")
	_clicar("Inverter")
	_clicar("Provocar")
	_clicar("")
	_verificar(d.motor.rodada == 2,"rodada")
	_clicar("Sortear")
	_verificar(d.motor.rodada == 1,"sorteio")
	_clicar("Fugir")
	_verificar(cena._duelo == null and cena._mundo.visible and not cena._mundo.pausado,"fuga")
	cena._mundo.pausado = true
	_tecla(KEY_F5)
	d = cena._duelo
	for passo in range(180):
		if d.motor.resultado != "":
			break
		var a: Array = d.motor.acoes()[0]
		if a[0] == "entrar":
			_clicar("Vanguarda")
		else:
			_clicar(d.motor.calculo.dados.golpes[a[0]].nome)
			if d._selecionado != "":
				_clicar("")
		await process_frame
	_verificar(d.motor.resultado != "", "fim")
	_clicar("Revanche")
	_tecla(KEY_ESCAPE)
	_verificar(cena._duelo == null and cena._mundo.pausado, "restaurar pausa")
	_tecla(KEY_F5)
	_tecla(KEY_F5)
	_verificar(cena._duelo == null, "F5 fecha")
	print("Duelo manual • %d falhas" % erros)
	quit(1 if erros else 0)

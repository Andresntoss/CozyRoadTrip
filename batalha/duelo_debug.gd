extends ColorRect
## Arena local com controle manual ou automático. Não lê nem altera o salvamento.
signal sair
signal finalizado(motor_atual: Motor)
var selvagem := false
var confirmar_fuga := false
var brilhos := []

func grupo(membros: Array) -> void:
	selvagem = true
	_modo = 1
	for i in 3:
		_elenco[i+3] = membros[i]
		if membros[i].shiny:
			brilhos.append(i+3)

func pedir_saida() -> void:
	if selvagem and motor.resultado == "":
		confirmar_fuga = not confirmar_fuga
		_mostrar()
	else:
		sair.emit()

var _personalizado := false
const Motor = preload("res://batalha/motor.gd")
const Calculo = preload("res://batalha/calculo.gd")
const LARGURA := 1344.0
const ALTURA := 756.0
const Palco = preload("res://batalha/palco.gd")
var _palco: Palco
const LADOS := ["Equipe A", "Equipe B"]
const CORES := [Color("71e1bf"), Color("ffae89")]
const OURO := Color("ffda87")
const TEXTO := Color("f5f5e9")
const SUAVE := Color("bbcbd0")
const FUNDO := Color("101d29")
var motor: Motor
var _tela := Control.new()
var _selecionado := ""
var _nota := ""
var _elenco := ["soprino", "musgato", "marecula", "cinzeiro", "ferruxo", "farolento", "marco_lito"]
var _estado: Dictionary
var _vez: int
var _acoes: Array


const IA = preload("res://batalha/ia.gd")
var _ia := IA.new()
var _modo := 0
var _ritmo := 1
var _tempo := 0.0

func _automatico() -> bool:
	return _vez >= 0 and (_modo == 2 or (_modo == 1 and _vez >= 3))

func _process(delta: float) -> void:
	if confirmar_fuga or not visible or not _automatico():
		return
	_tempo += delta * _ritmo
	if _tempo >= 1.2:
		_tempo = 0.0
		_agir(_ia.escolher(motor.visao(1 if _vez >= 3 else 0)))

func _controle(modo: int) -> void:
	_modo = modo
	_tempo = 0.0
	_selecionado = ""
	_nota = ["Você controla as duas equipes.", "Você controla A. A IA controla B.", "A IA controla as duas equipes."][_modo]
	_mostrar()

func _velocidade() -> void:
	_ritmo = 1 if _ritmo == 4 else _ritmo * 2
	_mostrar()

func _ready() -> void:
	color = FUNDO
	get_window().size_changed.connect(_dimensionar)
	_dimensionar()
	_tela.size = Vector2(LARGURA,ALTURA)
	add_child(_tela)
	resized.connect(_ajustar)
	_ajustar()
	_novo(false)

func _dimensionar() -> void:
	size = Vector2(get_window().size)

func _ajustar() -> void:
	var zoom := minf(size.x / LARGURA, size.y / ALTURA)
	_tela.scale = Vector2.ONE * zoom
	_tela.position = (size - Vector2(LARGURA, ALTURA) * zoom) * 0.5

func definir_equipe(ids: Array) -> void:
	var restantes := _elenco.filter(func(id: String) -> bool: return id not in ids)
	_elenco = ids + restantes

func usar_fichas(fichas: Array) -> void:
	definir_equipe(fichas.map(func(f): return motor_linhagem(f.id)))
	for i in 3:
		_elenco[i] = fichas[i]
		if fichas[i].get("shiny",false):
			brilhos.append(i)
	_personalizado = true

func motor_linhagem(id: String) -> String:
	return preload("res://criaturas/catalogo.tres").formas[id].linhagem

func _novo(sortear: bool) -> void:
	if sortear:
		if _personalizado:
			for i in 3:
				_elenco[i] = motor_linhagem(_elenco[i].id)
			_personalizado = false
		brilhos.clear()
		_elenco.shuffle()
	motor = Motor.new(Calculo.new(123))
	motor.iniciar(_elenco.slice(0, 3), _elenco.slice(3, 6))
	_controle(_modo)

func _estilo(cor: Color, borda: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(9)
	s.border_color = borda
	s.set_border_width_all(2)
	return s

func _rotulo(txt: String, x: int, y: int, w: int, h: int, px: int = 16, tom: Color = TEXTO) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", tom)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = Vector2(x,y)
	l.size = Vector2(w,h)
	_tela.add_child(l)
	return l

func _botao(txt: String, x: int, y: int, w: int, h: int, acao: Callable,
		tom: Color = TEXTO, marcado: bool = false) -> Button:
	var b := Button.new()
	b.text = txt
	b.clip_text = true
	b.position = Vector2(x,y)
	b.size = Vector2(w,h)
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not acao.is_valid()
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", tom)
	b.add_theme_color_override("font_hover_color", OURO)
	b.add_theme_color_override("font_disabled_color", SUAVE.darkened(0.32))
	b.add_theme_stylebox_override("normal", _estilo(Color("365266"), OURO if marcado else Color("7392a6")))
	b.add_theme_stylebox_override("hover", _estilo(Color("35566a"), OURO))
	b.add_theme_stylebox_override("pressed", _estilo(Color("416074")))
	b.add_theme_stylebox_override("disabled", _estilo(Color("192b39")))
	if not b.disabled:
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(acao)
	_tela.add_child(b)
	b.size = Vector2(w,h)
	return b

func _nome(i: int) -> String:
	if not _estado.pets.has(i):
		return "Oculta"
	return ("✦ " if i in brilhos else "") + motor.calculo.dados.formas[_estado.pets[i].id].nome

func _painel(x:int,y:int,w:int,h:int) -> void:
	var painel := Panel.new()
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel.add_theme_stylebox_override("panel",_estilo(Color("1e2e3c"),Color("678296")))
	painel.position = Vector2(x,y)
	painel.size = Vector2(w,h)
	_tela.add_child(painel)

func _tipo(id:String) -> String:
	return {"agua":"Água", "espirito":"Espírito"}.get(id,id.capitalize())

func _carta(i: int, pos: int) -> void:
	var f: Dictionary = _estado.pets[i]
	var alvo := _selecionado not in ["","trocar"] and [_selecionado,i] in _acoes
	var ativo := i == _vez
	var clicou := _agir.bind([_selecionado,i]) if alvo else Callable()
	var pe := Palco.ancora(i,pos)
	var r := _palco.adicionar(i,f.id,pos,ativo,alvo,i in brilhos) if f.hp>0 else Rect2(pe-Vector2(0,165),Vector2(0,165))
	var x := roundi(pe.x-118.5)
	var y := roundi(r.position.y)-118 if i<3 else roundi(pe.y)+24
	var card := _botao("",x,y,237,92,clicou)
	card.add_theme_stylebox_override("disabled",_estilo(Color("674a36") if ativo else Color("223848f7"),Color("ffb268") if ativo else Color("7893a4")))
	if f.hp <= 0:
		_rotulo("Vaga livre",x+14,y+20,206,45,19,SUAVE)
		return
	var tipo: String = motor.calculo.dados.formas[f.id].tipo
	var posto := "Vanguarda" if pos==0 else "Retaguarda"
	if alvo:
		card.add_theme_stylebox_override("normal",_estilo(Color("493e2c"),OURO))
		var hit := _botao("",int(r.position.x),int(r.position.y),int(r.size.x),int(r.size.y),clicou)
		for estilo in ["normal","hover","pressed"]:
			hit.add_theme_stylebox_override(estilo,StyleBoxEmpty.new())
		var golpe: Dictionary = motor.calculo.dados.golpes[_selecionado]
		posto = "ALVO"
		if golpe.poder:
			posto += " ×"+str(motor.calculo.efetividade(golpe.tipo,tipo))
	_rotulo(_nome(i).to_upper(),x+12,y+5,148,26,18)
	_rotulo(_tipo(tipo).to_upper(),x+156,y+8,70,21,11,CORES[0 if i<3 else 1]).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var hp_max: int = f.atributos.hp if f.has("atributos") else f.max
	_rotulo("%d / %d HP" % [f.hp,hp_max],x+12,y+31,98,21,14)
	for cheio in [false,true]:
		var barra := ColorRect.new()
		barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		barra.position = Vector2(x+111,y+37)
		barra.size = Vector2(roundi(112.0*f.hp/hp_max) if cheio else 112,10)
		barra.color = (Color("54cf80") if f.hp*4>hp_max else Color("ff8569")) if cheio else FUNDO
		_tela.add_child(barra)
	var efeitos := PackedStringArray()
	if f.status != "":
		efeitos.append("Sonolência" if f.status == "sonolencia" else f.status.capitalize())
	if f.provocador >= 0:
		efeitos.append("Provocado")
	for k: String in f.estagios:
		efeitos.append("%s %+d" % [k.to_upper(),f.estagios[k]])
	if f.sono:
		efeitos.append("DEF −%d" % f.sono)
	var info := "  ·  ".join(efeitos)
	_rotulo(posto,x+12,y+53,210,17,12,OURO if alvo else SUAVE)
	_rotulo(info,x+12,y+69,214,18,12,OURO)
	card.tooltip_text = _nome(i)+" • "+_tipo(tipo)+"  "+info

func _agir(cmd: Array) -> void:
	var i := _vez
	var nome := _nome(i)
	var antes := motor.eventos.size()
	if not motor.agir(cmd):
		return
	if _personalizado and motor.resultado != "":
		finalizado.emit(motor)
	var id: String = cmd[0]
	var golpes := motor.calculo.dados.golpes
	if golpes.has(id):
		_nota = "%s usou %s em %s." % [nome, golpes[id].nome, _nome(cmd[1])]
	else:
		_nota = nome + " • " + str({"trocar":"substituição", "entrar":"entrada da reserva", "inverter":"inversão de posições"}[id])
	for ev: Dictionary in motor.eventos.slice(antes):
		if ev.has("critico") and ev.critico:
			_nota += " Crítico!"
		if ev.has("variacao") and ev.variacao != 0 and _estado.pets.has(ev.individuo):
			_nota += "   %s %+d HP" % [_nome(ev.individuo),ev.variacao]
	_selecionado = ""
	_mostrar()
	_palco.impacto(i,motor.eventos.slice(antes))

func _escolher(id: String) -> void:
	if id != "trocar":
		var alvos := _acoes.filter(func(a: Array) -> bool: return a[0] == id)
		if alvos.size() == 1:
			_agir(alvos[0])
			return
	_selecionado = "" if id == _selecionado else id
	_mostrar()

func _mostrar() -> void:
	for n in _tela.get_children():
		_tela.remove_child(n)
		n.queue_free()
	_vez = motor.vez()
	var lado := 1 if _vez >= 3 else 0
	_estado = motor.visao(lado if _modo == 0 else 0)
	_acoes = _estado.acoes
	var fim := motor.resultado != ""
	var entrada: bool = not fim and not _automatico() and _acoes[0][0] == "entrar"
	_palco = Palco.new()
	_tela.add_child(_palco)
	_rotulo("DUELO — RODADA %02d" % motor.rodada,20,5,287,42,22)
	if not selvagem:
		_botao("Sortear equipes",310,9,173,34,_novo.bind(true))
	if not fim:
		_botao("Cancelar" if confirmar_fuga else "Fugir (Esc)",949,9,111,34,pedir_saida)
	if confirmar_fuga:
		_painel(362,188,620,160)
		_rotulo("Fugir encerra este encontro sem captura.",430,206,520,45,21,OURO)
		_botao("Continuar",440,267,220,54,pedir_saida)
		_botao("Confirmar fuga",680,267,220,54,sair.emit,CORES[1])
		return
	for t in 2:
		var equipe: Array = _estado.times[t]
		var r: int = equipe[2]
		var reserva := _nome(r)
		if _estado.pets.has(r):
			reserva = reserva + " (%d HP)" % _estado.pets[r].hp if _estado.pets[r].hp > 0 else "—"
		var x := 1072 if t==0 else 650
		_painel(x,9,252,34)
		_rotulo("Reserva "+("A" if t==0 else "B")+" • "+reserva,x+8,9,236,34,15,CORES[t]).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		for pos in 2:
			_carta(equipe[pos],pos)
	_painel(19,551,516,147)
	var resumo := _rotulo(_nota,37,593,480,52,15,SUAVE)
	resumo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumo.max_lines_visible = 2
	resumo.mouse_filter = Control.MOUSE_FILTER_STOP
	resumo.tooltip_text = _nota
	if fim:
		_rotulo("Empate" if motor.resultado=="empate" else "Vitória da equipe "+motor.resultado.to_upper(),37,560,475,34,23,OURO)
		if selvagem:
			_botao("Recrutar" if motor.resultado == "a" else "Voltar à viagem",556,551,254,67,sair.emit,OURO)
			return
		_botao("Revanche",556,551,254,67,_novo.bind(false),OURO)
		_botao("Voltar ao carro",823,551,250,67,sair.emit)
		return
	for k in range(1 if selvagem else 0,3):
		_botao(["Dois jogadores (P1 vs P2)", "Contra IA", "Automático"][k],[19,289,415][k],713,[260,116,141][k],34,_controle.bind(k),TEXTO,k == _modo)
	_botao("%dx" % _ritmo,566,713,43,34,_velocidade)
	_rotulo(("✦ Variante rara   •   " if brilhos.any(func(i: int) -> bool: return _estado.pets.has(i)) else "") + ("Esc para fugir" if selvagem else "F5  •  Voltar ao carro"),626,713,450,34,16,SUAVE)
	var fila := PackedStringArray()
	for i: int in _estado.fila:
		fila.append(_nome(i))
	_painel(1107,687,218,55)
	var ordem := _rotulo("Ordem • "+" → ".join(fila),1116,689,200,51,13,SUAVE)
	ordem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _automatico():
		_rotulo("A IA escolhe a ação de " + _nome(_vez),37,560,475,34,21,CORES[lado])
		return
	if entrada or _selecionado == "trocar":
		var reserva: int = _estado.times[lado][2]
		var modo := "entrar" if entrada else "trocar"
		_rotulo("Onde " + _nome(reserva) + " deve entrar?",37,560,475,34,21)
		_botao("Vanguarda",556,551,254,67,_agir.bind([modo,0]),OURO)
		_botao("Retaguarda",823,551,250,67,_agir.bind([modo,1]),OURO)
		if not entrada:
			_botao("Cancelar",1107,597,218,35,_escolher.bind("trocar"))
		return
	_rotulo("O que "+_nome(_vez).to_upper()+" vai fazer?" if _selecionado=="" else "Clique em um alvo dourado",37,560,480,35,23,OURO if _selecionado!="" else TEXTO)
	var f: Dictionary = _estado.pets[_vez]
	var p: Dictionary = motor.calculo.dados.passivas[f.passiva]
	var passive := _rotulo("PASSIVA • "+p.nome+" — "+str(p.frente if f.frente else p.atras),37,648,480,45,14,SUAVE)
	passive.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var ids: Array = motor.calculo.dados.formas[f.id].golpes
	for k in 4:
		var id: String = ids[k]
		var g: Dictionary = motor.calculo.dados.golpes[id]
		var permitido := _acoes.any(func(a: Array) -> bool: return a[0] == id)
		var texto: String = g.nome + "\n" + ("Físico" if g.categoria == "fisico" else g.categoria.capitalize())
		if g.poder:
			texto += " • " + str(g.poder)
		texto += " • "+_tipo(g.tipo)
		var botao := _botao(texto,556+267*(k%2),551+(79 if k>1 else 0),254 if k%2==0 else 250,67,_escolher.bind(id) if permitido else Callable(),TEXTO,id == _selecionado)
		botao.tooltip_text = _tipo(g.tipo) + " • " + g.descricao
		if permitido and id!=_selecionado:
			botao.add_theme_stylebox_override("normal",_estilo(Color("32627b") if g.poder else Color("495d73"),Color("80b6c8")))
	var inverter := Callable()
	var desespero := Callable()
	for a: Array in _acoes:
		if a[0]=="inverter":
			inverter = _agir.bind(a)
		if a[0]=="25":
			desespero = _agir.bind(a)
	if desespero.is_valid():
		_botao("Desespero",1107,551,218,35,desespero)
	else:
		_botao("Cancelar" if _selecionado else "Lutar",1107,551,218,35,_escolher.bind(_selecionado) if _selecionado else Callable(),TEXTO,true)
	_botao("Trocar",1107,597,218,35,_escolher.bind("trocar") if ["trocar",0] in _acoes else Callable())
	_botao("Inverter posições",1107,643,218,35,inverter)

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
const LARGURA := 1160.0
const ALTURA := 476.0
const ICONES := {"marecula":"🐌", "cinzeiro":"🦉", "marco_lito":"🗿",
	"soprino":"🐿", "musgato":"🐱", "ferruxo":"🐶", "farolento":"🏮"}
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
var _fonte := SystemFont.new()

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
	_fonte.font_names = PackedStringArray(["Segoe UI Emoji", "Noto Color Emoji", "Apple Color Emoji"])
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
	_personalizado = true

func motor_linhagem(id: String) -> String:
	return preload("res://criaturas/catalogo.tres").formas[id].linhagem

func _novo(sortear: bool) -> void:
	if sortear:
		if _personalizado:
			for i in 3:
				_elenco[i] = motor_linhagem(_elenco[i].id)
			_personalizado = false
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
	b.add_theme_stylebox_override("normal", _estilo(Color("284152"), OURO if marcado else Color.TRANSPARENT))
	b.add_theme_stylebox_override("hover", _estilo(Color("35566a"), OURO))
	b.add_theme_stylebox_override("pressed", _estilo(Color("416074")))
	b.add_theme_stylebox_override("disabled", _estilo(Color("192b39")))
	if not b.disabled:
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(acao)
	_tela.add_child(b)
	return b

func _nome(i: int) -> String:
	if not _estado.pets.has(i):
		return "Oculta"
	return ("✦ " if i in brilhos else "") + motor.calculo.dados.formas[_estado.pets[i].id].nome

func _carta(i: int, x: int, pos: int) -> void:
	var f: Dictionary = _estado.pets[i]
	var cor: Color = CORES[0 if i < 3 else 1]
	var alvo := _selecionado != "" and [_selecionado,i] in _acoes
	var ativo := i == _vez
	var clicou := _agir.bind([_selecionado,i]) if alvo else Callable()
	var card := _botao("", x, 94, 274, 132, clicou)
	card.add_theme_stylebox_override("disabled", _estilo(Color("223b49") if ativo else Color("192d3c"), cor if ativo else Color.TRANSPARENT))
	if alvo:
		card.add_theme_stylebox_override("normal", _estilo(Color("493e2c"), OURO))
	var qual := "VANGUARDA" if pos == 0 else "RETAGUARDA"
	_rotulo(qual, x+13, 100, 144, 19, 12, cor)
	_rotulo("ALVO" if alvo else ("VEZ DA IA" if ativo and _automatico() else "SUA VEZ" if ativo else ""), x+195,100,73,19,12,OURO)
	if f.hp <= 0:
		_rotulo("Vaga livre", x+14,136,240,40,19,SUAVE)
		return
	_rotulo(ICONES[motor_linhagem(f.id)], x+12,119,46,49,32).add_theme_font_override("font", _fonte)
	_rotulo(_nome(i), x+62,119,198,25,18)
	var hp_max: int = f.atributos.hp if f.has("atributos") else f.max
	_rotulo("%d / %d HP" % [f.hp,hp_max],x+62,144,192,22,14,SUAVE)
	for preenchido: bool in [false, true]:
		var largura := roundi(248.0*f.hp/hp_max) if preenchido else 248
		var barra := ColorRect.new()
		barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
		barra.position = Vector2(x+13,173)
		barra.size = Vector2(largura,6)
		barra.color = cor if preenchido else FUNDO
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
	var tipo: String = motor.calculo.dados.formas[f.id].tipo
	var elemento: String = {"agua":"Água", "espirito":"Espírito"}.get(tipo,tipo.capitalize())
	_rotulo(info if info else elemento,x+13,188,249,25,14,OURO if info else SUAVE)
	card.tooltip_text = elemento + "  " + info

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
	_rotulo("DUELO   /   RODADA %02d" % motor.rodada,18,10,290,36,16,OURO)
	var titulo := ""
	if fim:
		titulo = "Empate" if motor.resultado == "empate" else "Vitória da equipe " + motor.resultado.to_upper()
	else:
		titulo = LADOS[lado] + ("   /   Entrada da reserva" if entrada else "   /   Vez de " + _nome(_vez))
	_rotulo(titulo,315,6,455,43,22,CORES[lado] if not fim else OURO)
	if not selvagem:
		_botao("Sortear equipes",785,9,180,36,_novo.bind(true))
	if not fim:
		_botao("Cancelar" if confirmar_fuga else "Fugir   ·   Esc",975,9,167,36,pedir_saida,CORES[1])
	if confirmar_fuga:
		_rotulo("Fugir encerra este encontro sem captura.",320,147,670,50,22,OURO)
		_botao("Continuar",350,235,220,54,pedir_saida)
		_botao("Confirmar fuga",590,235,220,54,sair.emit,CORES[1])
		return
	for t in range(2):
		var equipe: Array = _estado.times[t]
		var r: int = equipe[2]
		var reserva := _nome(r)
		if _estado.pets.has(r):
			reserva = reserva + "  (%d HP)" % _estado.pets[r].hp if _estado.pets[r].hp > 0 else "—"
		_rotulo(LADOS[t].to_upper() + "      /      Reserva   " + reserva,18+t*575,54,550,32,16,CORES[t])
		for pos in range(2):
			var col := 1-pos if t == 0 else pos
			_carta(equipe[pos],18+t*575+col*282,pos)
	var resumo := _rotulo(_nota,18,231,1124,28,16,SUAVE)
	resumo.mouse_filter = Control.MOUSE_FILTER_STOP
	resumo.tooltip_text = _nota
	if fim:
		if selvagem:
			_botao("Recrutar" if motor.resultado == "a" else "Voltar à viagem",440,322,280,54,sair.emit,OURO)
			return
		_botao("Revanche",350,322,220,54,_novo.bind(false),OURO)
		_botao("Voltar ao carro",590,322,220,54,sair.emit)
		return
	for k in range(1 if selvagem else 0,3):
		_botao(["Dois jogadores", "Contra IA", "Automático"][k],18+k*169,438,162,34,_controle.bind(k),TEXTO,k == _modo)
	_botao("%dx" % _ritmo,530,438,74,34,_velocidade)
	_rotulo("✦ Shiny   /   Esc para fugir" if selvagem else "F5  ·  Voltar ao carro",630,438,500,34,14,SUAVE)
	if _automatico():
		_rotulo("A IA escolhe a ação de " + _nome(_vez),18,306,1100,46,21,CORES[lado])
		return
	if entrada or _selecionado == "trocar":
		var reserva: int = _estado.times[lado][2]
		var modo := "entrar" if entrada else "trocar"
		_rotulo("Onde " + _nome(reserva) + " deve entrar?",18,275,900,38,21)
		_botao("Vanguarda",18,330,260,58,_agir.bind([modo,0]),OURO)
		_botao("Retaguarda",290,330,260,58,_agir.bind([modo,1]),OURO)
		if not entrada:
			_botao("Cancelar",562,330,180,58,_escolher.bind("trocar"))
		return
	var f: Dictionary = _estado.pets[_vez]
	var p: Dictionary = motor.calculo.dados.passivas[f.passiva]
	_rotulo("PASSIVA    " + p.nome + "    /    " + str(p.frente if f.frente else p.atras),18,263,1124,31,16,CORES[lado])
	var ids: Array = motor.calculo.dados.formas[f.id].golpes
	for k in range(4):
		var id: String = ids[k]
		var g: Dictionary = motor.calculo.dados.golpes[id]
		var permitido := _acoes.any(func(a: Array) -> bool: return a[0] == id)
		var texto: String = g.nome + "\n" + ("Físico" if g.categoria == "fisico" else g.categoria.capitalize())
		if g.poder:
			texto += "   " + str(g.poder)
		var botao := _botao(texto,18+k*284,304,272,71,_escolher.bind(id) if permitido else Callable(),TEXTO,id == _selecionado)
		botao.tooltip_text = g.tipo.capitalize() + " • " + g.descricao
	_botao("Trocar",18,391,145,42,_escolher.bind("trocar") if ["trocar",0] in _acoes else Callable())
	for a: Array in _acoes:
		if a[0] == "inverter" or a[0] == "25":
			_botao("Inverter posições" if a[0] == "inverter" else "Desespero",173,391,185,42,_agir.bind(a))
	if _selecionado != "":
		_rotulo("Clique no alvo dourado ou repita o golpe para cancelar.",375,391,765,42,16,OURO)
	else:
		var fila := PackedStringArray()
		for i: int in _estado.fila:
			fila.append(_nome(i))
		_rotulo("Ordem    " + "   →   ".join(fila),375,391,765,42,16,SUAVE)

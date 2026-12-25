extends Control
## Os índices identificam indivíduos, inclusive quando a espécie se repete.
const DADOS = preload("res://criaturas/catalogo.tres")
const TIPOS := {"agua":"Água", "espirito":"Espírito"}
const POS := ["1  Vanguarda", "2  Retaguarda", "3  Reserva"]
var lista := ["musgato","soprino","farolento","musgato","marecula","cinzeiro","ferruxo","marco_lito"]
var equipe := [1,0,4]
var escolhido := 2
var inicio := 0
var _linhas: Array[Button] = []
var _posicoes: Array[Button] = []
var _ficha: Label
var _stats: Label
var _golpes: Label
var _aviso: Label
var _acima: Button
var _abaixo: Button

func adicionar(especie: String) -> void:
	if not DADOS.formas.has(especie):
		return
	lista.append(especie)
	if is_node_ready():
		escolhido = lista.size()-1
		_rolar(lista.size())

func escalacao() -> Array:
	var ids := []
	for i: int in equipe:
		ids.append(lista[i])
	return ids

func _ready() -> void:
	_acima = _botao("▲",111,4,22,_rolar.bind(-1))
	_abaixo = _botao("▼",111,133,22,_rolar.bind(1))
	for i in range(7):
		var b := _botao("",6,3+i*22,104,_selecionar.bind(i))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.flat = true
		_linhas.append(b)
	_rotulo("Características",156,3)
	_ficha = _rotulo("",156,22)
	_stats = _rotulo("",164,41)
	_golpes = _rotulo("",156,64)
	for i in range(3):
		_posicoes.append(_botao(POS[i],156+i*111,98,105,_atribuir.bind(i)))
	_aviso = _rotulo("",156,124)
	_atualizar()

func _rotulo(txt: String, x: int, y: int) -> Label:
	var l := Label.new()
	l.position = Vector2(x,y)
	l.anchor_right = 1
	l.offset_right = -34
	l.offset_bottom = y+18
	l.clip_text = true
	l.add_theme_font_size_override("font_size",11)
	l.text = txt
	add_child(l)
	return l

func _botao(txt: String, x: int, y: int, w: int, acao: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.position = Vector2(x,y)
	b.clip_text = true
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",10)
	b.pressed.connect(acao)
	add_child(b)
	b.size = Vector2(w,20)
	return b

func _draw() -> void:
	draw_rect(Rect2(2,2,134,156),Color("929292"),false,2)
	for k in range(_linhas.size()):
		var y := 3 + k*22
		if inicio+k == escolhido:
			draw_rect(Rect2(6,y,104,22),Color("30c3ff"),false,1)
		if equipe.has(inicio+k):
			var p := Vector2(24,y+6)
			draw_colored_polygon(PackedVector2Array([p,p+Vector2(3,4),p+Vector2(6,0),p+Vector2(9,4),p+Vector2(12,0),p+Vector2(10,9),p+Vector2(2,9)]),Color("ffbd48"))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			_rolar(1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
			accept_event()

func _rolar(delta: int) -> void:
	inicio = clampi(inicio+delta,0,lista.size()-_linhas.size())
	_atualizar()

func _selecionar(linha: int) -> void:
	escolhido = inicio+linha
	_atualizar()

func _atribuir(pos: int) -> void:
	var anterior := equipe.find(escolhido)
	if anterior >= 0:
		equipe[anterior] = equipe[pos]
	else:
		for k in range(3):
			if k != pos and DADOS.formas[lista[equipe[k]]].linhagem == DADOS.formas[lista[escolhido]].linhagem:
				_aviso.text = "Essa linhagem já ocupa a posição %d. Substitua esse integrante." % (k+1)
				return
	equipe[pos] = escolhido
	_atualizar()

func _atualizar() -> void:
	_acima.disabled = inicio == 0
	_abaixo.disabled = inicio+_linhas.size() >= lista.size()
	for k in range(_linhas.size()):
		var i := inicio+k
		var pos := equipe.find(i)
		var prefixo := "%d#     " % (pos+1) if pos >= 0 else "          "
		_linhas[k].text = prefixo + DADOS.formas[lista[i]].nome
		_linhas[k].tooltip_text = "Indivíduo %02d" % (i+1)
	var f: Dictionary = DADOS.formas[lista[escolhido]]
	var p: Dictionary = DADOS.passivas[f.passiva]
	_ficha.text = "%s | %s | %s | %s" % [f.nome,TIPOS.get(f.tipo,f.tipo.capitalize()),f.arquetipo,p.nome]
	_ficha.tooltip_text = "Vanguarda — %s\nRetaguarda — %s" % [p.frente,p.atras]
	var a: Dictionary = f.base
	_stats.text = "HP %d   ATK %d   DEF %d   SP.ATK %d   SP.DEF %d   SPD %d" % [a.hp,a.atk,a.def,a.sp_atk,a.sp_def,a.spd]
	var nomes := PackedStringArray()
	var descricoes := PackedStringArray()
	for id: String in f.golpes:
		var g: Dictionary = DADOS.golpes[id]
		nomes.append(g.nome)
		descricoes.append(g.nome + " — " + g.descricao)
	_golpes.text = "   •   ".join(nomes)
	_golpes.tooltip_text = "\n".join(descricoes)
	for k in range(3):
		_posicoes[k].disabled = equipe[k] == escolhido
		_posicoes[k].tooltip_text = DADOS.formas[lista[equipe[k]]].nome
	_aviso.text = "Escolha a posição de %s. A equipe vale para o próximo duelo (F5)." % f.nome
	queue_redraw()

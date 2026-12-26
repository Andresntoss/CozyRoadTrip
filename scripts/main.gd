extends Node2D
## Janela, atalhos e interface.

const Duelo := preload("res://batalha/duelo_debug.gd")
var _duelo: Duelo
var _pausa_anterior: bool

const World := preload("res://scripts/world.gd")
const Salvamento := preload("res://scripts/salvamento.gd")
const Inventario := preload("res://scripts/inventario.gd")
const Recrutamento := preload("res://scripts/recrutamento.gd")
## Segundos de viagem. Valores de teste.
const INTERVALO_AGRADO := 360.0
const INTERVALO_ENCONTRO := 600.0
const ALTURA_PAINEL := 160
const VELOCIDADES: Array[float] = [2.0, 3.0, 1.0] # média, bônus, lenta

var _escala := 2
var _indice_velocidade := 0
var _mundo: World
var _inventario: Inventario
var _coleta := 0.0
var _recrutamento: Recrutamento
var _espera := 0.0
var _grupo := -1
var _batalha := -1
var _descartar := false
var _resultado := ""
const Jornada = preload("res://criaturas/jornada.gd")
var _j: Jornada
var _colecao := preload("res://criaturas/colecao.gd").new()
var _coluna := VBoxContainer.new()
var _ofertas := HBoxContainer.new()
var _botao_encontro: Button
var _texto := Label.new()
var _secao := "criaturas"
var _botao_inventario: Button
var _botao_fixar: Button
var _botao_fechar_painel: Button
var _interface := Control.new()
var _botoes := HBoxContainer.new()
var _painel := PanelContainer.new()
var _hud := preload("res://scripts/velocimetro.gd").new()
var _info := Label.new()


var salvamento: Salvamento

func _ready() -> void:
	if salvamento == null:
		salvamento = Salvamento.new()
		salvamento.carregar()
	_inventario = Inventario.new(salvamento)
	_coleta = float(salvamento.dados.get("coleta", 0.0))
	_recrutamento = Recrutamento.new(salvamento, _inventario)
	_espera = float(salvamento.dados.get("espera_encontro", 0.0))
	_inventario.mudou.connect(_atualizar_textos)
	_mundo = World.new()
	add_child(_mundo)
	# Texto vetorial nítido; o filtro suave vale só para a interface, não para a pixel art.
	_interface.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_interface)
	var migrar := not salvamento.dados.has("equipe") or salvamento.dados.has("especiais")
	_j = Jornada.new(salvamento)
	_recrutamento.carregar(_j)
	_espera = minf(_espera,INTERVALO_ENCONTRO)
	if migrar:
		salvamento.gravar()
	_colecao.j = _j
	_montar_interface()
	_definir_topo(true)
	_aplicar_janela()
	_atualizar_textos()
	# O progresso parcial também é salvo ao fechar.
	tree_exiting.connect(func() -> void:
		salvamento.dados["coleta"] = _coleta
		salvamento.dados["espera_encontro"] = _espera
		salvamento.gravar())


func _montar_interface() -> void:
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto.add_theme_font_size_override("font_size", 10)
	_ofertas.alignment = BoxContainer.ALIGNMENT_CENTER
	rolagem.add_child(_texto)
	_coluna.add_child(rolagem)
	_coluna.add_child(_ofertas)
	_painel.add_child(_coluna)
	_painel.add_child(_colecao)
	_painel.visible = false
	_interface.add_child(_painel)
	_interface.add_child(_hud)
	_hud.acelerar.connect(_acelerar)
	_interface.add_child(_botoes)
	_botao_encontro = _botao("Encontro", _abrir.bind("encontro"))
	_botao_inventario = _botao("Inventário", _abrir.bind("inventario"))
	_botao("Criaturas", _abrir.bind("criaturas"))
	_botao("Viagem", _abrir.bind("viagem"))
	_botao("Diário", _abrir.bind("diario"))
	_botao_fixar = _botao("Fixar", _alternar_topo)
	_botao("_", func() -> void: get_window().mode = Window.MODE_MINIMIZED)
	_botao("X", func() -> void: get_tree().quit())
	# Fechar o painel ativo.
	_botao_fechar_painel = _botao("X", _alternar_painel)
	_botao_fechar_painel.reparent(_interface)
	_botao_fechar_painel.visible = false
	_info.visible = false
	_interface.add_child(_info)


func _botao(rotulo: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = rotulo
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 10)
	b.pressed.connect(acao)
	_botoes.add_child(b)
	return b


func _abrir(secao: String) -> void:
	var mesma := _painel.visible and _secao == secao
	_secao = secao
	_grupo = -1
	_descartar = false
	if secao in ["criaturas","viagem","diario"]:
		_colecao.secao = secao
		_colecao.mostrar("" if salvamento.pode_gravar else "Modo temporário. O salvamento original está protegido.")
	_resultado = ""
	_atualizar_textos()
	if mesma or not _painel.visible:
		_alternar_painel()


func _atualizar_textos() -> void:
	var total := _inventario.quantidade(Inventario.AGRADO)
	_botao_inventario.text = "Inventário (%d)" % total
	var pendentes := _recrutamento.encontros()
	_botao_encontro.visible = not pendentes.is_empty()
	_botao_encontro.text = "Encontro! (%d)" % pendentes.size()
	# Os botões mudam de largura; reposiciona só eles, sem mexer na janela.
	_botoes.reset_size()
	_posicionar_hud()
	for antigo: Node in _ofertas.get_children():
		_ofertas.remove_child(antigo)
		antigo.queue_free()
	_colecao.visible = _secao in ["criaturas","viagem","diario"]
	_coluna.visible = not _colecao.visible
	match _secao:
		"inventario":
			_texto.text = "%s: %d" % [Inventario.NOMES[Inventario.AGRADO], total]
		"encontro":
			_menu_encontro(pendentes,total)

func _opcao(txt: String,acao: Callable,ativo := true) -> void:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not ativo
	b.add_theme_font_size_override("font_size",10)
	b.pressed.connect(acao)
	_ofertas.add_child(b)

func _selecionar_grupo(i: int, msg := "") -> void:
	_grupo = i
	_resultado = msg
	_descartar = false
	_atualizar_textos()

func _menu_encontro(grupos: Array,total: int) -> void:
	_texto.text = _resultado + "\nAgrados • %d\n" % total
	if _grupo < 0 or _grupo >= grupos.size():
		_grupo = -1
		for i in grupos.size():
			var g: Dictionary = grupos[i]
			_texto.text += "\n%d   %s   %s" % [i+1,"Especial" if g.especial else "Comum",", ".join(g.membros.map(_recrutamento.nome))]
			_opcao(("Recrutar" if g.venceu else "Batalhar")+" • %d" % (i+1),_escolher_grupo.bind(i))
		return
	var grupo: Dictionary = grupos[_grupo]
	if _descartar:
		_texto.text = "Dispensar o grupo? As tentativas restantes serão perdidas."
		_opcao("Cancelar",_selecionar_grupo.bind(_grupo))
		_opcao("Dispensar",_dispensar)
		return
	_texto.text += "Uma tentativa por criatura • 1 agrado • 20% de chance\nVolte depois para usar as tentativas restantes."
	for k in 3:
		var m: Dictionary = grupo.membros[k]
		_opcao(_recrutamento.nome(m)+(" • usada" if m.tentou else ""),_oferecer.bind(k),not m.tentou and total>0)
	_opcao("Guardar",_selecionar_grupo.bind(-1))
	_opcao("Dispensar…",func(): _descartar = true; _atualizar_textos())

func _dispensar() -> void:
	_recrutamento.concluir(_grupo,false)
	_selecionar_grupo(-1,"Grupo dispensado.")

func _escolher_grupo(i: int) -> void:
	if _recrutamento.encontros()[i].venceu:
		_selecionar_grupo(i)
	else:
		_batalha = i
		_alternar_duelo()

func _oferecer(k: int) -> void:
	if not _recrutamento.pode_oferecer(_grupo,k):
		return
	var nome := _recrutamento.nome(_recrutamento.encontros()[_grupo].membros[k])
	var antes := _recrutamento.encontros().size()
	var capturou := _recrutamento.oferecer(_grupo,k)
	if capturou:
		_colecao.captura(_recrutamento.colecao().back().id_individual)
	if antes > _recrutamento.encontros().size():
		_grupo = -1
	_resultado = nome + (" entrou para a coleção." if capturou else " fugiu.")
	_atualizar_textos()

func _fim_batalha(motor: RefCounted) -> void:
	if _batalha >= 0:
		_recrutamento.concluir(_batalha,motor.resultado == "a")
	_j.resultado(motor)

## A base da janela fica presa no topo da barra de tarefas; o painel cresce para cima.
func _aplicar_janela() -> void:
	var janela := get_window()
	var tela := DisplayServer.get_primary_screen()
	var area := DisplayServer.screen_get_usable_rect(tela)
	_escala = maxi(1, DisplayServer.screen_get_size(tela).y / 540)
	var cena: int = World.ALTURA_CENA
	var painel := ALTURA_PAINEL if _painel.visible else 0
	var tamanho := Vector2i(area.size.x, (cena + painel) * _escala)
	janela.size = tamanho
	janela.position = Vector2i(area.position.x, area.end.y - tamanho.y)

	_mundo.largura = ceili(float(area.size.x) / _escala)
	_mundo.scale = Vector2(_escala, _escala)
	_mundo.position.y = painel * _escala
	_mundo.queue_redraw()

	_interface.scale = Vector2(_escala, _escala)
	_painel.position = Vector2.ZERO
	_painel.size = Vector2(_mundo.largura, ALTURA_PAINEL)
	_botoes.reset_size()
	_posicionar_hud()
	_botao_fechar_painel.visible = _painel.visible
	_botao_fechar_painel.reset_size()
	_botao_fechar_painel.position = Vector2(_mundo.largura - _botao_fechar_painel.size.x - 4, 4)

func _posicionar_hud() -> void:
	var y := (ALTURA_PAINEL if _painel.visible else 0) + 4
	var largura := maxi(1,_mundo.largura-8)
	var escala := minf(1.0,largura / maxf(1.0,_botoes.size.x))
	_botoes.scale = Vector2.ONE * escala
	_botoes.position = Vector2(_mundo.largura-4-_botoes.size.x*escala,y)
	if _botoes.position.x < _hud.LARGURA + 8:
		y += ceili(_botoes.size.y*escala)+3
	_hud.position = Vector2(4,y)
	_hud.scale = Vector2.ONE * minf(1.0,float(largura)/_hud.LARGURA)
	_info.position = Vector2(4,y+33)
	_instrumentos()

func _acelerar() -> void:
	_indice_velocidade = (_indice_velocidade + 1) % VELOCIDADES.size()
	_mundo.multiplicador = VELOCIDADES[_indice_velocidade]
	_instrumentos()

func _kmh() -> int:
	return roundi(_mundo.multiplicador * 30.0)

func _instrumentos() -> void:
	_hud.atualizar(_j.d.km,_kmh(),_mundo.pausado,_recrutamento.encontros().size() >= Recrutamento.LIMITE)



func _alternar_painel() -> void:
	_painel.visible = not _painel.visible
	_aplicar_janela()


func _alternar_topo() -> void:
	_definir_topo(not get_window().always_on_top)


## Verde: sempre visível. Vermelho: pode ser coberta por outras janelas.
func _definir_topo(ligado: bool) -> void:
	get_window().always_on_top = ligado
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color("2e7d32") if ligado else Color("c62828")
	fundo.set_content_margin_all(4)
	fundo.set_corner_radius_all(3)
	for estado: String in ["normal", "hover", "pressed"]:
		_botao_fixar.add_theme_stylebox_override(estado, fundo)


func _process(delta: float) -> void:
	# Só conta com a viagem em movimento; com o jogo fechado, nada é coletado.
	if not _mundo.pausado:
		var anterior := floori(_j.d.km)
		salvamento.dados.coleta = _coleta
		salvamento.dados.espera_encontro = _espera
		_j.avancar(delta * _kmh() / 3600.0,_inventario,_recrutamento)
		if anterior != floori(_j.d.km):
			_atualizar_textos()
			if _colecao.is_visible_in_tree():
				_colecao.tick()
		_coleta += delta
		if _coleta >= INTERVALO_AGRADO:
			_coleta -= INTERVALO_AGRADO
			salvamento.dados.coleta = _coleta
			_inventario.adicionar(Inventario.AGRADO)
		_espera += delta
		if _espera >= INTERVALO_ENCONTRO:
			_espera = 0.0
			salvamento.dados.espera_encontro = 0.0
			_encontrar()
	if _duelo == null:
		_instrumentos()
	if _info.visible:
		_info.text = "FPS %d | escala %dx | Sempre visível: %s" % [
			Engine.get_frames_per_second(), _escala, "sim" if get_window().always_on_top else "não"]


func _unhandled_key_input(event: InputEvent) -> void:
	var tecla := event as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	if tecla.keycode == KEY_F5 or (_duelo != null and tecla.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		if _duelo != null:
			_duelo.pedir_saida()
		else:
			_alternar_duelo()
		return
	if _duelo != null:
		return
	match tecla.keycode:
		KEY_F1: _info.visible = not _info.visible
		KEY_F2: _alternar_topo()
		KEY_F4: _acelerar()
		KEY_F6: _inventario.adicionar(Inventario.AGRADO) # apenas para teste
		KEY_F7:
			if _recrutamento.encontros().size() >= Recrutamento.LIMITE:
				_secao = "encontro"
				_grupo = -1
				_descartar = false
				_resultado = "Reserva cheia. Finalize um grupo para liberar espaço."
				_atualizar_textos()
				if not _painel.visible:
					_alternar_painel()
			else:
				_resultado = ""
				_encontrar()
		KEY_SPACE: _mundo.pausado = not _mundo.pausado
		KEY_ESCAPE:
			if _painel.visible:
				_alternar_painel()


func _encontrar() -> void:
	if _recrutamento.encontrar():
		_atualizar_textos()


func _alternar_duelo() -> void:
	if _duelo != null:
		if _batalha >= 0:
			var resultado := _duelo.motor.resultado
			if resultado == "":
				_recrutamento.concluir(_batalha,false)
			_grupo = _batalha if resultado == "a" else -1
			_resultado = "Vitória! Escolha quem recrutar." if resultado == "a" else "Encontro encerrado sem captura."
			_batalha = -1
			_painel.show()
			_atualizar_textos()
		_duelo.hide()
		_duelo.queue_free()
		_duelo = null
		_mundo.pausado = _pausa_anterior
		_interface.show()
		_mundo.show()
		_aplicar_janela()
		return
	_pausa_anterior = _mundo.pausado
	_mundo.pausado = true
	_mundo.hide()
	_interface.hide()
	_painel.hide()
	var area := DisplayServer.screen_get_usable_rect(DisplayServer.get_primary_screen())
	var largura := maxi(1, area.size.x)
	var altura := mini(area.size.y, ceili(Duelo.ALTURA * minf(1.35, largura / Duelo.LARGURA)))
	if altura > 0:
		get_window().size = Vector2i(largura, altura)
		get_window().position = Vector2i(area.position.x, area.end.y - altura)
	_duelo = Duelo.new()
	_duelo.usar_fichas(_j.equipe.map(func(id):
		var p: Dictionary = _j.pets[id]
		return {"id":p.especie,"iv":p.iv,"ev":p.ev}))
	if _batalha >= 0:
		_duelo.grupo(_recrutamento.encontros()[_batalha].membros)
	_duelo.finalizado.connect(_fim_batalha)
	_duelo.sair.connect(_alternar_duelo)
	add_child(_duelo)

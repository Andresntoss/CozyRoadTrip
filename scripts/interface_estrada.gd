extends Control
## Barra da estrada, navegação e organização dos painéis.
signal acelerar
signal redimensionar
signal fixar
const Painel = preload("res://scripts/painel_encontros.gd")
const Janela = preload("res://scripts/janela.gd")
const World := preload("res://scripts/world.gd")
const Salvamento := preload("res://scripts/salvamento.gd")
const Inventario := preload("res://scripts/inventario.gd")
const Recrutamento := preload("res://scripts/recrutamento.gd")
var _inventario: Inventario
var _recrutamento: Recrutamento
var _colecao := preload("res://criaturas/colecao.gd").new()
var _botao_encontro: Button
var _secao := "criaturas"
var _botao_inventario: Button
var _botao_fixar: Button
var _botao_fechar_painel: Button
var _botoes := HBoxContainer.new()
var _painel := PanelContainer.new()
var _hud := preload("res://scripts/velocimetro.gd").new()
var debug := preload("res://scripts/painel_debug.gd").new()
var _botao_debug: Button
var _previa := Label.new()
var _info := Label.new()
var encontros := Painel.new()
var _mundo: World
var salvamento: Salvamento

func configurar(mundo: World, inv: Inventario, recruta: Recrutamento, save: Salvamento) -> void:
	_mundo = mundo
	_inventario = inv
	_recrutamento = recruta
	salvamento = save
	encontros.configurar(recruta)
	encontros.atualizar.connect(atualizar)
	encontros.captura_realizada.connect(_colecao.captura)
	inv.mudou.connect(atualizar)
	_colecao.j = recruta.j
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_montar_interface()

func _montar_interface() -> void:
	_painel.add_child(encontros)
	_painel.add_child(_colecao)
	_painel.add_child(debug)
	_painel.visible = false
	add_child(_painel)
	add_child(_hud)
	_hud.acelerar.connect(acelerar.emit)
	add_child(_botoes)
	_botao_encontro = _botao("Encontro", _abrir.bind("encontro"))
	_botao_inventario = _botao("Inventário", _abrir.bind("inventario"))
	_botao("Criaturas", _abrir.bind("criaturas"))
	_botao("Viagem", _abrir.bind("viagem"))
	_botao("Diário", _abrir.bind("diario"))
	_botao_fixar = _botao("Fixar", fixar.emit)
	_botao("_", func() -> void: get_window().mode = Window.MODE_MINIMIZED)
	_botao("X", func() -> void: get_tree().quit())
	_botao_debug = _botao("Debug",_abrir.bind("debug"))
	_botao_debug.reparent(self)
	_botao_debug.tooltip_text = "Atalhos e prévias do clima"
	_botao_debug.reset_size()
	# Fechar o painel ativo.
	_botao_fechar_painel = _botao("X", _alternar_painel)
	_botao_fechar_painel.reparent(self)
	_botao_fechar_painel.visible = false
	_info.visible = false
	add_child(_info)
	_previa.add_theme_font_size_override("font_size",10)
	_previa.add_theme_constant_override("outline_size",4)
	add_child(_previa)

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
	encontros.limpar()
	if secao in ["criaturas","viagem","diario"]:
		_colecao.secao = secao
		_colecao.mostrar("" if salvamento.pode_gravar else "Modo temporário. O salvamento original está protegido.")
	atualizar()
	if mesma or not _painel.visible:
		_alternar_painel()

func atualizar() -> void:
	var total := _inventario.quantidade(Inventario.AGRADO)
	_botao_inventario.text = "Inventário (%d)" % total
	var pendentes := _recrutamento.encontros()
	_botao_encontro.visible = not pendentes.is_empty()
	_botao_encontro.text = "Encontro! (%d)" % pendentes.size()
	# Os botões mudam de largura; reposiciona só eles, sem mexer na janela.
	_botoes.reset_size()
	_posicionar_hud()
	encontros.limpar_ofertas()
	_colecao.visible = _secao in ["criaturas","viagem","diario"]
	debug.visible = _secao == "debug"
	encontros.visible = not (_colecao.visible or debug.visible)
	match _secao:
		"inventario":
			encontros.inventario("Agrados: %d     •     Moedas: %d" % [total,_inventario.quantidade(Inventario.MOEDA)])
		"encontro":
			encontros.exibir(pendentes,total)

func reserva_cheia() -> void:
	_secao = "encontro"
	encontros.limpar()
	encontros.mensagem("Reserva cheia. Finalize um grupo para liberar espaço.")
	atualizar()
	if not _painel.visible:
		_alternar_painel()

func retorno(grupo: int, venceu: bool) -> void:
	encontros.retorno(grupo,venceu)
	_painel.show()
	atualizar()

func dimensionar(_escala: int) -> void:
	scale = Vector2(_escala, _escala)
	_painel.position = Vector2.ZERO
	_painel.size = Vector2(_mundo.largura, Janela.ALTURA_PAINEL)
	_botoes.reset_size()
	_posicionar_hud()
	_botao_fechar_painel.visible = _painel.visible
	_botao_fechar_painel.reset_size()
	_botao_fechar_painel.position = Vector2(_mundo.largura - _botao_fechar_painel.size.x - 4, 4)

func _posicionar_hud() -> void:
	var y := (Janela.ALTURA_PAINEL if _painel.visible else 0) + 4
	var largura := maxi(1,_mundo.largura-8)
	var escala := minf(1.0,largura / maxf(1.0,_botoes.size.x))
	_botoes.scale = Vector2.ONE * escala
	_botoes.position = Vector2(_mundo.largura-4-_botoes.size.x*escala,y)
	_botao_debug.scale = _botoes.scale
	_botao_debug.position = Vector2(_mundo.largura-4-_botao_debug.size.x*escala,y+ceili(_botoes.size.y*escala)+2)
	if _botoes.position.x < _hud.LARGURA + 8:
		y += ceili(_botoes.size.y*escala)+3
	_hud.position = Vector2(4,y)
	_hud.scale = Vector2.ONE * minf(1.0,float(largura)/_hud.LARGURA)
	_info.position = Vector2(4,y+33)
	_previa.position = Vector2(4,y+56)
	_instrumentos()

func _instrumentos() -> void:
	_hud.atualizar(_recrutamento.j.d.km,World.kmh(_mundo.multiplicador),_mundo.pausado,_recrutamento.encontros().size() >= Recrutamento.LIMITE)

func _alternar_painel() -> void:
	_painel.visible = not _painel.visible
	redimensionar.emit()

## Verde: sempre visível. Vermelho: pode ser coberta por outras janelas.

func cor_topo(ligado: bool) -> void:
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color("2e7d32") if ligado else Color("c62828")
	fundo.set_content_margin_all(4)
	fundo.set_corner_radius_all(3)
	for estado: String in ["normal", "hover", "pressed"]:
		_botao_fixar.add_theme_stylebox_override(estado, fundo)

func instrumentos(escala: int) -> void:
	_instrumentos()
	if _info.visible:
		_info.text = "FPS %d | escala %dx | Sempre visível: %s" % [
			Engine.get_frames_per_second(), escala, "sim" if get_window().always_on_top else "não"]

func painel_aberto() -> bool:
	return _painel.visible

func ocultar_painel() -> void:
	_painel.hide()

func fechar_painel() -> void:
	if painel_aberto():
		_alternar_painel()

func alternar_info() -> void:
	_info.visible = not _info.visible

func atualizar_quilometro() -> void:
	atualizar()
	if _colecao.is_visible_in_tree():
		_colecao.tick()

func previa_clima(nome: String) -> void:
	_previa.text = "Debug • Prévia • " + nome if nome else ""

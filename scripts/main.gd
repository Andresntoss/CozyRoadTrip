extends Node2D
## Janela, atalhos e interface.

const World := preload("res://scripts/world.gd")
const Salvamento := preload("res://scripts/salvamento.gd")
const Inventario := preload("res://scripts/inventario.gd")
## Segundos de viagem por agrado. Valor de teste.
const INTERVALO_AGRADO := 360.0
const ALTURAS: Array[int] = [135, 108] # internas: 270 e 216 px em 1080p
const ALTURA_PAINEL := 160
const VELOCIDADES: Array[float] = [2.0, 3.0, 1.0] # média, bônus, lenta

var _escala := 2
var _indice_altura := 0
var _indice_velocidade := 0
var _mundo: World
var _inventario: Inventario
var _coleta := 0.0
var _texto := Label.new()
var _secao := "criaturas"
var _botao_inventario: Button
var _interface := Control.new()
var _botoes := HBoxContainer.new()
var _painel := PanelContainer.new()
var _info := Label.new()


func _ready() -> void:
	var salvamento := Salvamento.new()
	salvamento.carregar()
	_inventario = Inventario.new(salvamento)
	_coleta = float(salvamento.dados.get("coleta", 0.0))
	_inventario.mudou.connect(_atualizar_textos)
	_mundo = World.new()
	add_child(_mundo)
	add_child(_interface)
	_montar_interface()
	get_window().always_on_top = true
	_aplicar_janela()
	_atualizar_textos()
	# O progresso parcial também é salvo ao fechar.
	tree_exiting.connect(func() -> void:
		salvamento.dados["coleta"] = _coleta
		salvamento.gravar())


func _montar_interface() -> void:
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_painel.add_child(_texto)
	_painel.visible = false
	_interface.add_child(_painel)
	_interface.add_child(_botoes)
	_botao_inventario = _botao("Inventário", _abrir.bind("inventario"))
	_botao("Criaturas", _abrir.bind("criaturas"))
	_botao("Fixar", _alternar_topo)
	_botao("_", func() -> void: get_window().mode = Window.MODE_MINIMIZED)
	_botao("X", func() -> void: get_tree().quit())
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
	_atualizar_textos()
	if mesma or not _painel.visible:
		_alternar_painel()


func _atualizar_textos() -> void:
	var total := _inventario.quantidade(Inventario.AGRADO)
	_botao_inventario.text = "Inventário (%d)" % total
	# O botão muda de largura; reposiciona só os botões, sem mexer na janela.
	_botoes.reset_size()
	_botoes.position.x = _mundo.largura - _botoes.size.x - 4
	if _secao == "criaturas":
		_texto.text = "Criaturas: nenhuma ainda."
	else:
		_texto.text = "%s: %d" % [Inventario.NOMES[Inventario.AGRADO], total]


## A base da janela fica presa no topo da barra de tarefas; o painel cresce para cima.
func _aplicar_janela() -> void:
	var janela := get_window()
	var tela := DisplayServer.get_primary_screen()
	var area := DisplayServer.screen_get_usable_rect(tela)
	_escala = maxi(1, DisplayServer.screen_get_size(tela).y / 540)
	var cena: int = ALTURAS[_indice_altura]
	var painel := ALTURA_PAINEL if _painel.visible else 0
	var tamanho := Vector2i(area.size.x, (cena + painel) * _escala)
	janela.size = tamanho
	janela.position = Vector2i(area.position.x, area.end.y - tamanho.y)

	_mundo.largura = ceili(float(area.size.x) / _escala)
	_mundo.altura_visivel = cena
	_mundo.scale = Vector2(_escala, _escala)
	_mundo.position.y = (painel + cena - World.ALTURA_CENA) * _escala
	_mundo.queue_redraw()

	_interface.scale = Vector2(_escala, _escala)
	_painel.position = Vector2.ZERO
	_painel.size = Vector2(_mundo.largura, ALTURA_PAINEL)
	_botoes.reset_size()
	_botoes.position = Vector2(_mundo.largura - _botoes.size.x - 4, painel + 4)
	_info.position = Vector2(4, painel + 4)


func _alternar_painel() -> void:
	_painel.visible = not _painel.visible
	_aplicar_janela()


func _alternar_topo() -> void:
	get_window().always_on_top = not get_window().always_on_top


func _process(delta: float) -> void:
	# Só conta com a viagem em movimento; com o jogo fechado, nada é coletado.
	if not _mundo.pausado:
		_coleta += delta
		if _coleta >= INTERVALO_AGRADO:
			_coleta -= INTERVALO_AGRADO
			_inventario.adicionar(Inventario.AGRADO)
	if _info.visible:
		_info.text = "FPS %d | escala %dx | topo %s" % [
			Engine.get_frames_per_second(), _escala, "sim" if get_window().always_on_top else "não"]


func _unhandled_key_input(event: InputEvent) -> void:
	var tecla := event as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	match tecla.keycode:
		KEY_F1: _info.visible = not _info.visible
		KEY_F2: _alternar_topo()
		KEY_F4:
			_indice_velocidade = (_indice_velocidade + 1) % VELOCIDADES.size()
			_mundo.multiplicador = VELOCIDADES[_indice_velocidade]
		KEY_F5:
			_indice_altura = (_indice_altura + 1) % ALTURAS.size()
			_aplicar_janela()
		KEY_F6: _inventario.adicionar(Inventario.AGRADO) # apenas para teste
		KEY_SPACE: _mundo.pausado = not _mundo.pausado
		KEY_ESCAPE:
			if _painel.visible:
				_alternar_painel()

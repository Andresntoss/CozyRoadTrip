extends Control
## Os botões e o teclado usam o mesmo despachante em Main.
signal executar(tecla: Key)
signal clima_escolhido(indice: int)
const Clima = preload("res://scripts/clima.gd")
const ACOES := {
	KEY_F1:"F1   •   FPS e escala",
	KEY_F2:"F2   •   Fixar janela",
	KEY_F4:"F4   •   Mudar velocidade",
	KEY_F5:"F5   •   Duelo de teste",
	KEY_F6:"F6   •   Adicionar 1 agrado",
	KEY_F7:"F7   •   Forçar encontro",
	KEY_SPACE:"Espaço   •   Pausar / retomar",
	KEY_ESCAPE:"Esc   •   Fechar painel"
}
var _conteudo := Control.new()
var climas: Array[Button] = []
var comandos := {}

func _ready() -> void:
	add_child(_conteudo)
	_conteudo.size = Vector2(920,156)
	_titulo("DEBUG    /    Atalhos da viagem",2)
	_titulo("PRÉVIA DO CLIMA    /    Selecione Natural para voltar ao ciclo da viagem",78)
	for tecla: int in ACOES:
		var b := _botao(ACOES[tecla],comandos.size(),23)
		b.pressed.connect(executar.emit.bind(tecla))
		comandos[tecla] = b
	var grupo := ButtonGroup.new()
	for i in Clima.PREVIAS.size():
		var b := _botao(Clima.PREVIAS[i],i,99)
		b.toggle_mode = true
		b.button_group = grupo
		b.add_theme_color_override("font_pressed_color",Color("77eddb"))
		b.pressed.connect(clima_escolhido.emit.bind(i))
		climas.append(b)
	climas[0].button_pressed = true
	resized.connect(_ajustar)
	_ajustar()

func _ajustar() -> void:
	_conteudo.scale = Vector2.ONE * clampf((size.x-30)/920.0,0.0,1.0)

func _titulo(txt: String,y: int) -> void:
	var l := Label.new()
	l.text = txt
	l.position = Vector2(10,y)
	l.add_theme_font_size_override("font_size",11)
	l.add_theme_color_override("font_color",Color("77eddb"))
	_conteudo.add_child(l)

func _botao(txt: String,i: int,y: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",11)
	_conteudo.add_child(b)
	b.position = Vector2(9+227*(i%4),y+27*floori(i/4.0))
	b.size = Vector2(222,24)
	return b

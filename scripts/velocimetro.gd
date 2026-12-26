extends Control
## Instrumentos da estrada em pixels internos.
signal acelerar
const Jornada = preload("res://criaturas/jornada.gd")
const LARGURA := 348
var velocidade := Button.new()
var total := Label.new()
var especial := Label.new()
var barra := ProgressBar.new()

func _ready() -> void:
	size = Vector2(LARGURA,31)
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color("17232cef")
	fundo.set_corner_radius_all(4)
	var painel := Panel.new()
	painel.size = size
	painel.add_theme_stylebox_override("panel",fundo)
	add_child(painel)
	for n: Control in [velocidade,total,especial,barra]:
		add_child(n)
		n.add_theme_font_size_override("font_size",10)
	velocidade.focus_mode = Control.FOCUS_NONE
	velocidade.position = Vector2(3,3)
	velocidade.size = Vector2(116,25)
	velocidade.pressed.connect(acelerar.emit)
	velocidade.tooltip_text = "Clique ou use F4 para alternar a velocidade. Espaço pausa ou retoma."
	total.position = Vector2(126,1)
	total.add_theme_color_override("font_color",Color("ffdc93"))
	especial.position = Vector2(215,1)
	especial.size = Vector2(125,16)
	especial.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	barra.show_percentage = false
	barra.max_value = Jornada.ESPECIAL
	barra.position = Vector2(127,19)
	barra.size = Vector2(213,6)
	for chave: String in ["background","fill"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("465560") if chave == "background" else Color("67dfbe")
		estilo.set_corner_radius_all(3)
		barra.add_theme_stylebox_override(chave,estilo)

func atualizar(km: float, kmh: int, pausa: bool, cheia: bool) -> void:
	var ritmo := "Lento" if kmh < 60 else ("Rápido" if kmh > 60 else "Normal")
	velocidade.text = ("Pausa • 0 km/h" if pausa else "%s • %d km/h" % [ritmo,kmh])
	velocidade.tooltip_text = "F4 ou clique para mudar o ritmo (%d km/h). Espaço para pausar ou retomar." % kmh
	var trecho := fposmod(km,float(Jornada.ESPECIAL))
	total.text = "%.2f km" % (floor(km*100.0)/100.0)
	especial.text = "Especial • %.1f / %d km" % [floor(trecho*10.0)/10.0,Jornada.ESPECIAL]
	especial.modulate = Color("ffb98a") if cheia else Color.WHITE
	barra.value = trecho
	barra.tooltip_text = "Próximo marco • %d km. " % (floori(km/Jornada.ESPECIAL+1)*Jornada.ESPECIAL) + ("Reserva cheia. Libere uma vaga antes do marco." if cheia else "Requer uma vaga livre.")
	especial.tooltip_text = barra.tooltip_text

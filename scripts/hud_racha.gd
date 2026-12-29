extends Node2D
const Racha = preload("res://scripts/racha.gd")
const Trafego = preload("res://scripts/trafego.gd")
const VERDE := Color("6fffc5")
const OURO := Color("ffcc73")
const FUNDO := Color("102332f5")
var r := Racha.new()
var trafego: Trafego
var largura := 960
var convite := Button.new()
var troca := Button.new()
signal aceitar

func _ready() -> void:
	for b: Button in [convite,troca]:
		add_child(b)
		b.hide()
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_size_override("font_size",11)
		b.add_theme_color_override("font_color",OURO)
		var fundo := StyleBoxFlat.new()
		fundo.bg_color = FUNDO
		fundo.set_corner_radius_all(5)
		fundo.set_border_width_all(1)
		fundo.border_color = OURO
		b.add_theme_stylebox_override("normal",fundo)
	convite.pressed.connect(aceitar.emit)
	troca.pressed.connect(r.trocar)
	troca.text = "Trocar  [Espaço]"

func atualizar(w:int,oferta:bool) -> void:
	largura = w
	convite.visible = oferta
	if oferta:
		convite.text = "Racha • 400 m   %ds" % ceili(Trafego.DURACAO-trafego.tempo)
		convite.size = Vector2(126,21)
		convite.position = Vector2(clampf(trafego.x-63,0,w-126),36)
	troca.visible = r.fase==Racha.Fase.CORRENDO and r.marcha<5
	troca.position = Vector2(w-132,8)
	troca.size = Vector2(123,27)
	queue_redraw()

func texto(txt:String,x:float,y:float,tam:int,cor:=Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,cor)

func _draw() -> void:
	if r.fase==Racha.Fase.LIVRE:
		return
	var z := minf(1,largura/710.0)
	draw_rect(Rect2(0,0,largura,42),FUNDO)
	draw_set_transform(Vector2((largura-710*z)*0.5,0),0,Vector2.ONE*z)
	if r.fase==Racha.Fase.CONTAGEM:
		texto("%d" % ceili(3-r.tempo),12,32,30,OURO)
		texto("400 m   •   "+Trafego.NOMES[r.modelo]+("   •   Treino sem prêmio" if r.teste else "   •   Prêmio %d moedas" % Racha.PREMIO),55,16,13)
		texto("Aceleração automática. Aperte Espaço na faixa verde para trocar.   Esc • Sair",55,33,12,VERDE)
	elif r.fase==Racha.Fase.RESULTADO:
		var vitoria := "VITÓRIA" if r.teste else "VITÓRIA   +%d moedas" % Racha.PREMIO
		texto(vitoria if r.venceu else "RIVAL VENCEU",10,27,17,VERDE if r.venceu else OURO)
		texto("%.2f s   •   %d/4 perfeitas   •   %s   •   %d km/h   •   Esc" % [r.tempo,r.perfeitas,"Treino" if r.teste else "Saldo %d" % r.saldo,roundi(r.velocidade)],240,26,13)
	else:
		texto("%dª   %d km/h" % [r.marcha,r.velocidade],8,26,16)
		var msg := "Última marcha" if r.marcha==5 else "Troque no verde"
		if r.efeito>0:
			msg = r.aviso
		elif r.tempo<0.6:
			msg = "JÁ!"
		texto(msg,142,15,12,OURO)
		draw_rect(Rect2(142,21,212,12),Color("455973"))
		if r.marcha<5:
			draw_rect(Rect2(142+212*Racha.VERDE,21,212*(Racha.FIM_VERDE-Racha.VERDE),12),VERDE)
			draw_rect(Rect2(142+212*Racha.FIM_VERDE,21,212*(1-Racha.FIM_VERDE),12),Color("f56457"))
		draw_rect(Rect2(140+212*r.giro(),18,4,18),Color.WHITE)
		texto("%d / 400 m   •   %.1f s" % [r.metros,r.tempo],375,15,12)
		for i in 2:
			var m := r.metros if i==0 else r.adversario
			draw_rect(Rect2(375,21+i*8,170,5),Color("455973"))
			draw_rect(Rect2(375,21+i*8,170*m/Racha.META,5),VERDE if i==0 else OURO)
	draw_set_transform(Vector2.ZERO)

extends Control
## Coordenadas da folha original. A primeira linha olha para o jogador.
const FOLHA = preload("res://arte/batalha/Battle_pose.webp")
const FUNDO = preload("res://arte/batalha/Background_fight.webp")
const REGIOES := {
	"marecula":[Rect2i(32,168,197,174),Rect2i(26,491,194,189)],
	"cinzeiro":[Rect2i(230,133,145,212),Rect2i(221,466,146,218)],
	"marco_lito":[Rect2i(378,116,198,226),Rect2i(378,458,195,226)],
	"soprino":[Rect2i(577,174,184,164),Rect2i(565,519,195,160)],
	"musgato":[Rect2i(764,115,203,226),Rect2i(740,452,219,231)],
	"ferruxo":[Rect2i(967,149,156,193),Rect2i(967,484,156,200)],
	"farolento":[Rect2i(1132,82,186,263),Rect2i(1127,418,191,250)]
}
const EVOLUCOES = preload("res://arte/batalha/Evolution_Battle.webp")
const REGIOES_EVO := {
	"marevia":[Rect2i(6,57,267,234),Rect2i(9,354,240,252)],
	"brasalha":[Rect2i(315,42,186,251),Rect2i(298,364,179,236)],
	"zo_lito":[Rect2i(523,56,174,235),Rect2i(522,364,175,237)],
	"ciclora":[Rect2i(706,87,209,205),Rect2i(721,395,188,203)],
	"micelino":[Rect2i(930,60,212,232),Rect2i(927,373,208,229)],
	"montarco":[Rect2i(1180,71,188,219),Rect2i(1176,383,189,220)],
	"fuliastro":[Rect2i(1410,49,177,241),Rect2i(1385,365,214,233)]
}
const PES := [Vector2(516,507),Vector2(258,480),Vector2(818,314),Vector2(1074,345)]
const SHINY = preload("res://arte/batalha/Battle_pose_Shiny.webp")
const EVO_SHINY = preload("res://arte/batalha/Evolution_Battle_Shiny.webp")
const REGIOES_EVO_SHINY := {
	"marevia":[Rect2i(6,54,253,222),Rect2i(9,336,228,240)],
	"brasalha":[Rect2i(300,34,179,244),Rect2i(283,338,169,232)],
	"zo_lito":[Rect2i(497,53,165,223),Rect2i(497,346,164,225)],
	"ciclora":[Rect2i(670,83,199,195),Rect2i(685,376,179,192)],
	"micelino":[Rect2i(884,57,200,220),Rect2i(881,355,197,217)],
	"montarco":[Rect2i(1121,68,178,207),Rect2i(1117,365,179,208)],
	"fuliastro":[Rect2i(1339,47,168,229),Rect2i(1316,347,203,226)]
}
static var raras := {}
static var poses := {}
var atores := {}
var luz := Color.WHITE
var tempo := 0.0

static func preparar() -> void:
	if not poses.is_empty():
		return
	_recortar(FOLHA,REGIOES,true,poses)
	_recortar(EVOLUCOES,REGIOES_EVO,false,poses)

static func _recortar(textura: Texture2D, regioes: Dictionary, separar: bool, destino: Dictionary) -> void:
	var folha := textura.get_image()
	if folha.is_compressed():
		folha.decompress()
	for id: String in regioes:
		destino[id] = []
		for r: Rect2i in regioes[id]:
			var imagem := folha.get_region(r)
			# Os blocos semitransparentes do fundo não pertencem aos personagens.
			for y in r.size.y:
				for x in r.size.x:
					var px := r.position.x+x
					var py := r.position.y+y
					var vizinho := false
					if separar and py>450:
						var corte := 563 if py<584 else 574
						var cauda := 740 if py<568 else 760
						match id:
							"marco_lito": vizinho = px>=corte
							"soprino": vizinho = px<corte or px>=cauda
							"musgato": vizinho = px<cauda
					if vizinho or imagem.get_pixel(x,y).a<0.56:
						imagem.set_pixel(x,y,Color.TRANSPARENT)
			imagem.fix_alpha_edges()
			imagem.generate_mipmaps()
			destino[id].append(ImageTexture.create_from_image(imagem))

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size = Vector2(1344,756)
	preparar()

func _draw() -> void:
	draw_rect(Rect2(0,0,1344,756),Color("243849"))
	draw_texture_rect_region(FUNDO,Rect2(0,55,1344,476),Rect2(0,0,1344,476),luz)
	draw_rect(Rect2(0,531,1344,5),Color("7693a5"))
	draw_rect(Rect2(1089,536,4,220),Color("152432"))
	for i: int in atores:
		var a: Dictionary = atores[i]
		draw_set_transform(a.sombra,0,Vector2(1,0.19 if a.flutua else 0.24))
		for k in 5:
			draw_circle(Vector2.ZERO,a.raio*(1.0-0.11*k),Color(0.045,0.06,0.11,0.12))
		if a.alvo or a.ativo:
			draw_arc(Vector2.ZERO,a.raio+3,0,TAU,60,Color("ffcc65"),4)
		draw_set_transform(Vector2.ZERO)

static func ancora(i:int, posto:int) -> Vector2:
	return PES[posto+(0 if i<3 else 2)]

func adicionar(i: int,id: String,posto: int,ativo: bool,alvo: bool,shiny := false) -> Rect2:
	var evoluiu := REGIOES_EVO.has(id)
	var costas := i<3
	if shiny and not raras.has(id):
		if evoluiu:
			_recortar(EVO_SHINY,REGIOES_EVO_SHINY,false,raras)
		else:
			_recortar(SHINY,REGIOES,true,raras)
	var conjunto: Dictionary = raras if shiny else poses
	var tex: Texture2D = conjunto[id][1 if costas else 0]
	var pe := ancora(i,posto)
	var caixa := Vector2(218,198) if costas else Vector2(165,151)
	if evoluiu:
		caixa = Vector2(236,228) if costas else Vector2(190,174)
	var escala := minf(caixa.x/tex.get_width(),caixa.y/tex.get_height())
	var tamanho := tex.get_size()*escala
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.centered = false
	sprite.offset = Vector2(-tex.get_width()*0.5,-tex.get_height())
	sprite.scale = Vector2.ONE*escala
	sprite.position = pe
	sprite.self_modulate = luz.lerp(Color.WHITE,0.65)
	add_child(sprite)
	var flutua := id in ["farolento","fuliastro"]
	var sombra := pe
	if not flutua:
		# Profundidade de contato em cada pose, em frações da altura visível.
		var apoio: Vector2 = {"marecula":Vector2(0.065,0.075),"ferruxo":Vector2(0.07,0.085),
			"montarco":Vector2(0.08,0.08),"soprino":Vector2(0.055,0.06)}.get(id,Vector2(0.05,0.05))
		sombra.y -= tamanho.y*(apoio.y if costas else apoio.x)
	atores[i] = {"pe":pe,"sombra":sombra,"sprite":sprite,"escala":escala,"raio":tamanho.x*(0.40 if flutua else 0.46),"ativo":ativo,"alvo":alvo,"flutua":flutua}
	return Rect2(pe-Vector2(tamanho.x/2,tamanho.y),tamanho)

func _process(delta: float) -> void:
	tempo += delta
	for i: int in atores:
		var a: Dictionary = atores[i]
		var s: Sprite2D = a.sprite
		var onda := sin(tempo*2.7+i)
		s.scale.y = a.escala*(1.0+onda*0.012)
		if a.flutua:
			s.position.y = a.pe.y-9+onda*5

func impacto(ator: int,eventos: Array) -> void:
	if atores.has(ator):
		var s: Sprite2D = atores[ator].sprite
		var t := s.create_tween()
		t.tween_property(s,"position:x",s.position.x+(19 if ator<3 else -19),0.09)
		t.tween_property(s,"position:x",s.position.x,0.18)
	var pilha := {}
	for e: Dictionary in eventos:
		if not e.has("variacao") or not e.variacao or not atores.has(e.individuo):
			continue
		var a: Dictionary = atores[e.individuo]
		var sprite: Sprite2D = a.sprite
		if e.variacao<0:
			sprite.modulate = Color("ff897c")
			sprite.create_tween().tween_property(sprite,"modulate",Color.WHITE,0.32)
		var l := Label.new()
		l.text = "%+d" % e.variacao
		l.add_theme_font_size_override("font_size",24)
		l.add_theme_constant_override("outline_size",6)
		l.modulate = Color("ff9984") if e.variacao<0 else Color("91ffae")
		l.position = a.pe-Vector2(18,98+pilha.get(e.individuo,0))
		pilha[e.individuo] = pilha.get(e.individuo,0)+28
		add_child(l)
		var anim := l.create_tween().set_parallel()
		anim.tween_property(l,"position:y",l.position.y-35,0.8)
		anim.tween_property(l,"modulate:a",0.0,0.4).set_delay(0.4)
		anim.chain().tween_callback(l.queue_free)

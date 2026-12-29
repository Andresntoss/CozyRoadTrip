extends Node2D
## Cena em pixels internos. Para trocar a arte, substitua os PNGs em res://arte.

const ALTURA_CENA := 135
# [arquivo, velocidade em px internos por segundo], do fundo para a frente
const Trafego = preload("res://scripts/trafego.gd")
const CAMADAS_FUNDO: Array = [["nuvens", 1.0], ["montanhas", 2.0], ["estrada", Trafego.PISTA]]
const CAMADA_FRENTE: Array = ["grama", 148.0]
const RODAS: Array[Vector2] = [Vector2(57, 58.5), Vector2(184, 58.5)]
const POS_MOTORISTA := Vector2(113, 11)
const MARGEM_CARRO := 10
const CEU: Array[Color] = [Color("aec3c1"), Color("e8d3b4"), Color("fcecc8")]

const Racha = preload("res://scripts/racha.gd")
var hud := preload("res://scripts/hud_racha.gd").new()
var racha := hud.r
signal chegada
var biomas := preload("res://scripts/biomas.gd").new()
var trafego := Trafego.new()
var clima := preload("res://scripts/clima.gd").new()
var ar := preload("res://scripts/atmosfera.gd").new(clima)
var largura := 960
var altura_visivel := ALTURA_CENA
var multiplicador := 2.0 # velocidade média do jogo
var pausado := false

var _distancia := 0.0
var _texturas: Dictionary = {}


func _ready() -> void:
	if clima.dados.is_empty():
		clima.carregar({})
	hud.trafego = trafego
	add_child(hud)
	biomas.carregar()
	for nome: String in ["carro", "roda", "motorista"]:
		_texturas[nome] = load("res://arte/%s.png" % nome)


func _process(delta: float) -> void:
	if racha.fase!=Racha.Fase.LIVRE:
		var anterior := racha.fase
		racha.avancar(delta)
		if anterior!=racha.fase and racha.fase==Racha.Fase.RESULTADO:
			chegada.emit()
		var ritmo := racha.ritmo_visual()
		_distancia += delta*ritmo
		if racha.fase==Racha.Fase.RESULTADO:
			if trafego.fase==Trafego.Fase.SAIDA:
				# Continua a partir da posição de chegada até sair por inteiro.
				var destino := -125.0 if racha.venceu else largura+125.0
				var t := minf(racha.retorno/0.92,1.0)
				var anterior_x := trafego.x
				trafego.x = lerpf(racha.x_final,destino,smoothstep(0,1,t))
				var passo := maxf(0.0,ritmo*delta*Trafego.PISTA+trafego.x-anterior_x)
				trafego.percurso += passo
				trafego.giro = fposmod(trafego.giro+passo/13.0,TAU)
				if t>=1.0:
					trafego._finalizar()
		else:
			trafego.x = _centro()+racha.deslocamento()
			trafego.percurso += delta*ritmo*racha.rival/racha.velocidade*Trafego.PISTA
			trafego.giro = fposmod(trafego.percurso/13.0,TAU)
		hud.atualizar(largura,false)
		queue_redraw()
		return
	biomas.avancar(delta)
	hud.atualizar(largura,not pausado and trafego.fase==Trafego.Fase.LADO and trafego.tipo!=Trafego.Tipo.CICLISTA)
	if pausado:
		queue_redraw()
		return
	clima.avancar(delta)
	trafego.avancar(delta,largura,multiplicador)
	_distancia += delta * multiplicador
	queue_redraw()


func _draw() -> void:
	_desenhar_ceu()
	ar.estrelas(self,largura)
	for camada: Array in CAMADAS_FUNDO:
		_desenhar_camada(camada[0], camada[1])
		if camada[0] == "montanhas":
			ar.bruma(self,largura,112,0.68)
			biomas.objetos(self,_distancia,largura,ar.luz())
			ar.bruma(self,largura,119,0.46)
			ar.gotas(self,largura,false,multiplicador,_distancia)
	if racha.fase!=Racha.Fase.LIVRE:
		_velocidade_racha()
	trafego.desenhar(self,false,ar.luz(true),clima.noite)
	_desenhar_carro()
	trafego.desenhar(self,true,ar.luz(true),clima.noite)
	_desenhar_camada(CAMADA_FRENTE[0], CAMADA_FRENTE[1])
	ar.bruma(self,largura,135,0.18)
	ar.gotas(self,largura,true,multiplicador,_distancia)
	_particulas()


func _desenhar_ceu() -> void:
	var topo := float(ALTURA_CENA - altura_visivel)
	var meio := topo + altura_visivel * 0.6
	_faixa(topo, meio, ar.ceu(CEU[0].lerp(Color("8ca7ba"),biomas.cobre),0), ar.ceu(CEU[1].lerp(Color("f2bf91"),biomas.cobre),1))
	_faixa(meio, ALTURA_CENA, ar.ceu(CEU[1].lerp(Color("f2bf91"),biomas.cobre),1), ar.ceu(CEU[2],2))


func _faixa(y0: float, y1: float, a: Color, b: Color) -> void:
	draw_polygon(
		PackedVector2Array([Vector2(0, y0), Vector2(largura, y0), Vector2(largura, y1), Vector2(0, y1)]),
		PackedColorArray([a, a, b, b]))


## Camadas ancoradas pela base e repetidas na largura da própria imagem.
func _desenhar_camada(nome: String, velocidade: float) -> void:
	var tom := ar.luz()
	if nome == "nuvens":
		tom.a = 1.0-clima.noite*0.64
	biomas.faixa(self,nome,velocidade,_distancia,largura,tom)


func _centro() -> float:
	if racha.fase==Racha.Fase.LIVRE:
		return largura*0.5
	return largura*(0.5-0.075*racha.intensidade())

func _velocidade_racha() -> void:
	var forca := racha.intensidade()
	var pista := _distancia*Trafego.PISTA
	var luz := ar.luz(true)
	var opacidade := 1.0-smoothstep(0,1,racha.retorno)
	luz.a *= opacidade
	# Balizadores na margem da pista dão escala à aceleração.
	for i in range(-1,ceili(largura/217.0)+1):
		var x := roundf(i*217-fposmod(pista*0.94,217))
		draw_rect(Rect2(x,88,4,11),Color("e1ddc8")*luz)
		draw_rect(Rect2(x,90,4,4),Color("27343e")*luz)
		draw_rect(Rect2(x,91,3,2),Color("ffae4c")*Color(1,1,1,opacidade))
		draw_rect(Rect2(x-15*forca,91,15*forca,2),Color(1,0.7,0.3,0.38*forca))
	if forca<=0:
		return
	# Reflexos horizontais em diferentes planos, atrás dos carros.
	for i in ceili(largura/26.0):
		var plano := float(i%5)/4.0
		var x := fposmod(i*317.0-pista*(0.71+0.55*plano),largura+120.0)-60
		var y := 102+i*11%26 if i%3!=0 else 51+i*7%34
		draw_rect(Rect2(roundf(x),y,roundf((24+46*plano)*forca),1),Color(1,0.94,0.79,forca*0.32)*luz)

func _desenhar_carro() -> void:
	var carro: Texture2D = _texturas["carro"]
	var roda: Texture2D = _texturas["roda"]
	var base := Vector2(roundf(_centro()-carro.get_width()*0.5), ALTURA_CENA - carro.get_height() - MARGEM_CARRO)
	# Só a carroceria balança 1 px; as rodas ficam na estrada.
	var percurso := _distancia*Trafego.PISTA
	var balanco := Vector2(0,roundf(0.51*sin(percurso*0.036)+0.34*sin(percurso*0.081)))
	draw_texture(_texturas["motorista"], base + POS_MOTORISTA + balanco,ar.luz(true))
	draw_texture(carro, base + balanco,ar.luz(true))
	# roda.png: quadros quadrados lado a lado.
	var lado := roda.get_height()
	var quadro := int(percurso/9.5) % (roda.get_width() / lado)
	for centro: Vector2 in RODAS:
		var destino := Rect2(base + centro - Vector2(lado, lado) / 2.0, Vector2(lado, lado))
		draw_texture_rect_region(roda, destino.abs(), Rect2(quadro * lado, 0, lado, lado),ar.luz(true))
		var marca := base+centro+Vector2.from_angle(percurso/15.0)*8
		draw_rect(Rect2(marca.round(),Vector2(2,1)),Color(0.93,0.90,0.85,0.75)*ar.luz(true))
	ar.farois(self,base+balanco)


static func kmh(ritmo: float) -> int:
	return roundi(ritmo * 30.0)

func _particulas() -> void:
	var percurso := _distancia*Trafego.PISTA
	var cor := ar.luz(true)
	# Folhas baixas no acostamento e poeira curta junto à roda traseira.
	for i in 5:
		var x := fposmod(i*347.0-percurso*1.19,largura+520.0)-120
		var y := 126.0+sin(percurso*0.047+i)*3.0
		draw_line(Vector2(x,y).round(),Vector2(x+4,y+sin(i+percurso*0.08)*2).round(),Color("c1a45b")*cor,2)
	if clima.chuva>0.3:
		return
	for i in 7:
		var fase := fposmod(percurso/75.0+i*0.39,1.0)
		var p := Vector2(_centro()-60-fase*68,121-fase*(3+i))
		draw_rect(Rect2(p.round(),Vector2(2+i%3,1)),Color(0.94,0.81,0.59,(1.0-fase)*0.44)*cor)

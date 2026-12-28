extends Node2D
## Cena em pixels internos. Para trocar a arte, substitua os PNGs em res://arte.

const ALTURA_CENA := 135
# [arquivo, velocidade em px internos por segundo], do fundo para a frente
const CAMADAS_FUNDO: Array = [["nuvens", 1.0], ["montanhas", 2.0], ["ruinas", 4.0], ["arvores", 10.0], ["estrada", 40.0]]
const CAMADA_FRENTE: Array = ["grama", 55.0]
const RODAS: Array[Vector2] = [Vector2(57, 58.5), Vector2(184, 58.5)]
const POS_MOTORISTA := Vector2(113, 11)
const MARGEM_CARRO := 10
const CEU: Array[Color] = [Color("aec3c1"), Color("e8d3b4"), Color("fcecc8")]

var largura := 960
var altura_visivel := ALTURA_CENA
var multiplicador := 2.0 # velocidade média do jogo
var pausado := false

var _distancia := 0.0
var _tempo := 0.0
var _texturas: Dictionary = {}


func _ready() -> void:
	for nome: String in ["nuvens", "montanhas", "ruinas", "arvores", "estrada", "grama", "carro", "roda", "motorista"]:
		_texturas[nome] = load("res://arte/%s.png" % nome)


func _process(delta: float) -> void:
	if pausado:
		return
	_tempo += delta * multiplicador
	_distancia += delta * multiplicador
	queue_redraw()


func _draw() -> void:
	_desenhar_ceu()
	for camada: Array in CAMADAS_FUNDO:
		_desenhar_camada(camada[0], camada[1])
	_desenhar_carro()
	_desenhar_camada(CAMADA_FRENTE[0], CAMADA_FRENTE[1])


func _desenhar_ceu() -> void:
	var topo := float(ALTURA_CENA - altura_visivel)
	var meio := topo + altura_visivel * 0.6
	_faixa(topo, meio, CEU[0], CEU[1])
	_faixa(meio, ALTURA_CENA, CEU[1], CEU[2])


func _faixa(y0: float, y1: float, a: Color, b: Color) -> void:
	draw_polygon(
		PackedVector2Array([Vector2(0, y0), Vector2(largura, y0), Vector2(largura, y1), Vector2(0, y1)]),
		PackedColorArray([a, a, b, b]))


## Camadas ancoradas pela base e repetidas na largura da própria imagem.
func _desenhar_camada(nome: String, velocidade: float) -> void:
	var tex: Texture2D = _texturas[nome]
	var passo := tex.get_width()
	var x := -(int(_distancia * velocidade) % passo)
	while x < largura:
		draw_texture(tex, Vector2(x, ALTURA_CENA - tex.get_height()))
		x += passo


func _desenhar_carro() -> void:
	var carro: Texture2D = _texturas["carro"]
	var roda: Texture2D = _texturas["roda"]
	var base := Vector2((largura - carro.get_width()) / 2, ALTURA_CENA - carro.get_height() - MARGEM_CARRO)
	# Só a carroceria balança 1 px; as rodas ficam na estrada.
	var balanco := Vector2(0, 1 if sin(_tempo * 7.0) > 0.6 else 0)
	draw_texture(_texturas["motorista"], base + POS_MOTORISTA + balanco)
	draw_texture(carro, base + balanco)
	# roda.png: quadros quadrados lado a lado.
	var lado := roda.get_height()
	var quadro := int(_tempo * 16.0) % (roda.get_width() / lado)
	for centro: Vector2 in RODAS:
		var destino := Rect2(base + centro - Vector2(lado, lado) / 2.0, Vector2(lado, lado))
		draw_texture_rect_region(roda, destino.abs(), Rect2(quadro * lado, 0, lado, lado))


static func kmh(ritmo: float) -> int:
	return roundi(ritmo * 30.0)

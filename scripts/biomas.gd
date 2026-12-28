extends RefCounted
## Distância visual em segundos de viagem a 1x. Cada faixa tem seu próprio passo.
const NOMES := ["Floresta dos Fungos","Vale dos Gigantes"]
const PASTAS := ["floresta_fungos","vale_gigantes"]
const TRECHO := 50
# velocidade, espaçamento mínimo, solo, escala, chance por célula, peças com pesos
const FAIXAS := [
	[
		[5,158,92,0.81,0.9,["ruina_01","ruina_02"]],
		[10,325,98,0.91,0.94,["marco_01","marco_02","marco_03","marco_01"]],
		[20,108,100,0.83,0.90,["arvore_01","arvore_02","arvore_03","arvore_03"]],
		[34,83,101,0.32,0.81,["marco_01"]]
	],[
		[6,395,95,0.91,0.98,["marco_01","marco_02"]],
		[17,215,99,0.72,0.72,["ruina_01","ruina_02"]]
	]
]
var texturas := [{},{}]
var km := 0.0
var previa := 0
var cobre := 0.0
var rng := RandomNumberGenerator.new()

static func indice(total: float) -> int:
	return floori(total/TRECHO)%2

func iniciar(total:float) -> void:
	km = total
	cobre = float(indice(km))

func carregar() -> void:
	for i in 2:
		var pasta := "res://arte/biomas/"+str(PASTAS[i])+"/"
		for faixa: Array in FAIXAS[i]:
			for nome: String in faixa[5]:
				texturas[i][nome] = load(pasta+nome+".png")
	for nome in ["estrada","montanhas","nuvens","grama"]:
		texturas[1][nome] = load("res://arte/biomas/vale_gigantes/"+nome+"_01.png")
		texturas[0][nome] = load("res://arte/"+nome+".png")

func avancar(delta:float) -> void:
	var destino := indice(km) if previa==0 else previa-1
	cobre = move_toward(cobre,float(destino),delta/(6.0 if previa==0 else 0.7))

func faixa(tela: Object, nome:String, velocidade:float, d:float, w:int, luz:Color) -> void:
	for i in 2:
		var peso := cobre if i==1 else 1.0-cobre
		if peso<=0:
			continue
		var tex: Texture2D = texturas[i][nome]
		var tom := luz
		var y := 135-tex.get_height()
		if i==1:
			match nome:
				"montanhas":
					y = 7
					tom *= Color("ffb282")
				"nuvens":
					y = -35
					tom *= Color(1,0.94,0.86,0.55)
				"grama":
					y = 123
					tom *= Color("ffbe77")
				"estrada":
					tom *= Color("ffdbb5")
		# A estrada de baixo mantém o asfalto opaco durante a transição.
		tom.a *= 1.0 if nome=="estrada" and i==0 else peso
		var deslocamento := int(d*velocidade)
		var x := -(deslocamento%tex.get_width())
		var bloco := floori(float(deslocamento)/tex.get_width())
		while x<w:
			if i==1 and bloco%2==1:
				tela.draw_texture_rect(tex,Rect2(x,y,-tex.get_width(),tex.get_height()),false,tom)
			else:
				tela.draw_texture(tex,Vector2(x,y),tom)
			bloco += 1
			x += tex.get_width()

func objetos(tela:Object,d:float,w:int,luz:Color) -> void:
	tela.draw_rect(Rect2(0,84,w,17),Color("b1ac77").lerp(Color("986140"),cobre)*luz*Color(1,1,1,1.0-cobre))
	for i in 2:
		var peso := cobre if i==1 else 1.0-cobre
		if peso<=0:
			continue
		for k in FAIXAS[i].size():
			var f: Array = FAIXAS[i][k]
			var passo := ceili(f[1]*1.35)
			var offset := int(d*f[0])
			var inicio := floori(float(offset)/passo)-1
			for n in range(inicio,inicio+ceili(float(w)/passo)+3):
				rng.seed = hash(Vector3i(i,k,n))
				if rng.randf()>f[4]:
					continue
				var opcoes: Array = f[5]
				var id: String = opcoes[rng.randi_range(0,opcoes.size()-1)]
				if i==1 and k==0:
					id = opcoes[posmod(n,2)]
				var tex: Texture2D = texturas[i][id]
				var tamanho := (tex.get_size()*float(f[3])*rng.randf_range(0.84,1.08)).round()
				var x := n*passo-offset+rng.randi_range(0,passo-int(f[1]))
				if x>w or x+tamanho.x<0:
					continue
				var cor := luz
				cor.a *= peso
				tela.draw_texture_rect(tex,Rect2(Vector2(x,f[2]-tamanho.y),tamanho),false,cor)
	for n in ceili(w/38.0):
		var p := Vector2(fposmod(n*189.1-d*24,w),68+sin(n*25.4+d)*23)
		var cor := Color("fff5aa").lerp(Color("edaa61"),cobre)
		cor.a = 0.46+0.28*sin(n+d)
		tela.draw_rect(Rect2(p.round(),Vector2.ONE*2),cor)

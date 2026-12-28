extends SceneTree
const Clima = preload("res://scripts/clima.gd")
const Main = preload("res://scripts/main.gd")
var falhas := 0

func _initialize() -> void:
	testar.call_deferred()

func conferir(ok: bool, nome: String) -> void:
	if not ok:
		falhas += 1
		push_error(nome)

func testar() -> void:
	var c := Clima.new()
	c.carregar({"clima":{"segundos":0.0,"semente":123}})
	var fases := {0:1.0,5:1.0,6:0.5,7:0.0,12:0.0,17:0.0,18:0.5,19:1.0,24:1.0}
	for h: int in fases:
		c.dados.segundos = h*Clima.HORA
		c.avancar(0)
		conferir(is_equal_approx(c.noite,fases[h]),"Hora %d" % h)
	conferir(c.hora==0.0,"Ciclo de 60 minutos")
	var choveu := false
	var nevoa := false
	var meteoros := false
	for i in range(2000):
		c.avancar(180.0 if i else 65.0)
		choveu = choveu or c.chuva==1.0
		nevoa = nevoa or c.neblina==1.0
		if c.tempestade:
			meteoros = true
			conferir(c.noite==1.0 and c.chuva+c.neblina==0.0,"Meteoros em noite limpa")
	conferir(choveu and nevoa and meteoros,"Sorteios naturais")
	var copia := Clima.new()
	copia.carregar(JSON.parse_string(JSON.stringify({"clima":c.dados})))
	conferir(c.hora==copia.hora and c.chuva==copia.chuva and c.neblina==copia.neblina and c.tempestade==copia.tempestade,"Reabertura")
	var jogo := Main.new()
	jogo.salvamento = Main.Salvamento.new()
	jogo.salvamento.pode_gravar = false
	root.add_child(jogo)
	var mundo := jogo._mundo
	var antes := mundo.clima.tempo
	mundo.multiplicador = 3.0
	mundo._process(150.0)
	conferir(mundo.clima.tempo==antes+150.0 and mundo.clima.hora==9.0,"Independência da velocidade")
	mundo.pausado = true
	for i in Clima.PREVIAS.size():
		var ev := InputEventKey.new()
		ev.keycode = KEY_F8
		ev.pressed = true
		root.push_input(ev)
		await process_frame
		conferir(mundo.clima.previa==(i+1)%Clima.PREVIAS.size(),"F8")
	conferir(mundo.clima.tempo==antes+150.0 and mundo.clima.hora==9.0,"Pausa e retorno da prévia")
	print("Clima • %d falhas" % falhas)
	quit(int(falhas>0))

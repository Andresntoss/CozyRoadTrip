extends SceneTree
const Main = preload("res://scripts/main.gd")
const Racha = Main.Racha
var erros := 0
func verificar(ok:bool,caso:String) -> void:
	if not ok:
		push_error(caso)
		erros += 1
func _initialize() -> void:
	testar.call_deferred()
func medir_janelas(fps:int) -> void:
	var prova := Racha.new()
	prova.iniciar(0,0)
	prova.avancar(3)
	var dt := 1.0/fps
	var anterior := 1.0
	for marcha in range(1,5):
		prova.marcha = marcha
		prova.velocidade = 30 if marcha==1 else Racha.LIMITES[marcha-2]*0.85
		var quadros := 0
		var ultimo := 0.0
		while prova.velocidade<Racha.LIMITES[marcha-1]:
			var rpm := prova.giro()
			verificar(rpm>=ultimo,"Ponteiro crescente")
			if rpm>=Racha.VERDE and rpm<=Racha.FIM_VERDE:
				quadros += 1
			ultimo = rpm
			prova.velocidade += (14.0-marcha)*dt
		var duracao := quadros*dt
		print(fps," FPS • ",marcha,"ª • ",quadros," quadros verdes")
		verificar(quadros>=3 and duracao<anterior and absf(duracao-0.5*pow(0.6,marcha-1))<=dt,"Janela progressiva")
		anterior = duracao

func testar() -> void:
	for fps in [30,60,120]:
		medir_janelas(fps)
	var jogo := Main.new()
	jogo.salvamento = Main.Salvamento.new()
	jogo.salvamento.pode_gravar = false
	root.add_child(jogo)
	var m := jogo._mundo
	var r := m.racha
	var t := m.trafego
	m.largura = 960
	var saldo := 0
	for tipo in 2:
		for alvo:float in [0.8,0.2,1.1,1.0]:
			t.iniciar(tipo,960)
			t.avancar(10,960,2)
			m._process(0.01)
			m.hud.convite.pressed.emit()
			jogo._executar(KEY_SPACE)
			verificar(r.fase==Racha.Fase.CONTAGEM and r.marcha==1 and not m.pausado,"Contagem")
			m._process(3)
			for i in 1200:
				if r.giro()>=alvo:
					jogo._executar(KEY_SPACE)
				jogo._process(1.0/30)
				m._process(1.0/30)
				if r.fase==Racha.Fase.RESULTADO:
					break
			print(tipo," alvo ",alvo," distância ",r.metros," x ",r.adversario," tempo ",r.tempo)
			verificar(r.fase==Racha.Fase.RESULTADO and r.venceu==(alvo==0.8),"Resultado")
			if alvo==0.8:
				verificar(r.perfeitas==4,"Quatro trocas alcançáveis")
				saldo += Racha.PREMIO
			m._process(0.1)
			verificar(r.saldo==saldo and jogo._j.d.km==0 and t.recuar==r.venceu,"Prêmio e viagem")
			var tempo_final := r.tempo
			var ritmo := r.ritmo_visual()
			var x := t.x
			for quadro in 120:
				jogo._process(1.0/30)
				m._process(1.0/30)
				if r.fase==Racha.Fase.RESULTADO:
					verificar(r.ritmo_visual()<=ritmo+0.001 and absf(ritmo-r.ritmo_visual())<0.4,"Retorno gradual")
					ritmo = r.ritmo_visual()
					verificar(t.x<=x if r.venceu else t.x>=x,"Sentido da saída")
					x = t.x
			verificar(t.fase==t.Fase.ESPERA and r.tempo==tempo_final,"Rival fora da tela e tempo preservado")
			verificar(is_equal_approx(r.velocidade,60.0) and is_equal_approx(r.ritmo_visual(),2.0) and m._centro()==480.0,"Cruzeiro")
			verificar(r.fase==Racha.Fase.LIVRE and jogo._interface.visible,"Retorno")
	for alvo in [30,60,90]:
		var prova := Racha.new()
		prova.iniciar(0,0)
		prova.avancar(30)
		prova.desacelerar(2,alvo)
		verificar(is_equal_approx(prova.velocidade,(61.0+alvo)/2.0),"Meio do retorno")
		prova.desacelerar(2,alvo)
		verificar(is_equal_approx(prova.ritmo_visual(),alvo/30.0) and prova.intensidade()==0,"Fim do retorno")
	t.iniciar(2,960)
	jogo._correr()
	verificar(r.fase==Racha.Fase.LIVRE,"Ciclista")
	t.iniciar(0,960)
	t.avancar(10,960,2)
	jogo._correr()
	jogo._executar(KEY_ESCAPE)
	verificar(r.fase==Racha.Fase.LIVRE and jogo._inventario.quantidade("moeda")==saldo,"Cancelamento")
	m.pausado = true
	jogo._interface.debug.comandos[KEY_F3].pressed.emit()
	m._process(3)
	for i in 600:
		if r.giro()>=0.8:
			m.hud.troca.pressed.emit()
		m._process(1.0/30)
		if r.fase==Racha.Fase.RESULTADO:
			break
	verificar(r.venceu and jogo._inventario.quantidade("moeda")==saldo,"Treino sem prêmio")
	jogo._executar(KEY_ESCAPE)
	verificar(m.pausado,"Restaura pausa")
	print("Rachas • %d falhas" % erros)
	quit(int(erros>0))

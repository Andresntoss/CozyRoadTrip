# Monster Taming 0.0.3

Módulo isolado em GDScript. Na raiz que contém project.godot, execute com o binário da Godot disponível no PATH.

```sh
godot --headless --path . --script res://batalha/testes.gd
```

O teste imprime a contagem de verificações e retorna 1 se houver falhas. A cena da viagem permanece intacta.

## Uso

```gdscript
const Calculo = preload("res://batalha/calculo.gd")

func exemplo() -> Dictionary:
    var motor := Calculo.new(123)
    var atacante := motor.ficha("marecula")
    var alvo := motor.ficha("cinzeiro", {"spd": 20}, {"atk": 10})
    return motor.golpe("01", atacante, alvo, {}, true)
```

O exemplo prevê 55 de dano. Passe false no último argumento para sortear crítico e variação pela semente. A prévia não consome sorteios. O retorno distingue dano calculado, dano real limitado pelo HP, recuo e cura bruta. Quem aplica a cura escolhe o receptor pela posição e limita o HP. As fichas são cópias de combate. Os atributos conservam as casas decimais, exceto HP arredondado.

## Balanceamento

- Abra batalha/balanceamento.tres no Inspector. K regula o dano global e o expoente regula o peso relativo de ataque e defesa. A variação vem desligada. Duplique o perfil para ensaios independentes.
- criaturas/catalogo.tres centraliza IDs, atributos, poder, categoria, alvo, descrições, matriz elemental e passivas. Para mudar números, mantenha as descrições correspondentes sincronizadas.
- Treino segue a revisão posterior ao bestiário. Mesma linhagem rende 5 EVs, mesmo tipo em outra linhagem rende 3 e outro tipo rende 2. pontos calcula a oferta sem consumir criaturas. ficha valida os limites e retorna um dicionário vazio para distribuição inválida.
- A imunidade de Soprino na frente suspende a perda de velocidade da paralisia sem remover o status. O teste de 3 EVs usa uma cópia sintética do catálogo.

## Duelo 2+1

```gdscript
const Motor = preload("res://batalha/motor.gd")

func iniciar_duelo() -> Motor:
    var duelo := Motor.new(Calculo.new(123))
    var a := ["soprino", "musgato", "marecula"]
    var b := ["cinzeiro", "ferruxo", "farolento"]
    if not duelo.iniciar(a, b):
        return null
    duelo.agir(["13", 3]) # Soprino usa Rajada contra Cinzeiro
    return duelo
```

Cada partida usa um núcleo novo. Em vez de uma string, cada integrante pode receber um dicionário com id, iv e ev. A posição inicial segue a ordem do array. Cada equipe exige três linhagens distintas.

- Os índices 0–2 identificam os indivíduos de A e 3–5 os de B durante toda a partida. Cada time em times lista os índices na ordem frente, atrás e reserva. HP zero marca uma vaga vazia até a reposição.
- Consulte visao(0) para A ou visao(1) para B. A visão contém cópias, oculta integrantes ainda desconhecidos e mostra comandos somente ao lado da vez. Eventos completos são para diagnóstico interno.
- Passe a agir um comando de acoes(). Golpes usam [ID, indivíduo]. Inverter usa o índice do aliado. Trocar e entrar usam a posição de destino (0 frente ou 1 atrás). Uma entrada obrigatória aguarda a escolha sem gastar ação. Comandos inválidos retornam false.
- Resultado vazio indica duelo ativo. Valores finais são a, b ou empate. O empate conta como derrota para ambos. A interface pode controlar o intervalo entre comandos sem mudar a resolução.
- Se não restar oponente em campo, o motor encerra as ações da rodada e aplica os efeitos finais antes das reposições. O custo de Seiva Partilhada é considerado perda de HP para despertar. Provocar aceita golpes ofensivos e permite troca. O catálogo atual contém somente golpes de alvo único sem carregamento.
- Os testes de controle aleatório usam 300 sementes e repetem cada partida. O teto de segurança só denuncia impasses. O motor permanece independente da interface e da IA.

```sh
godot --headless --path . --script res://batalha/testes_motor.gd
```

## F5 • teste manual na cena principal

Com a janela do jogo em foco, F5 abre um duelo local. Você controla as duas equipes. Se houver dois alvos, selecione um golpe e clique na carta dourada. Repita o clique no golpe para cancelar. Com alvo único, a ação é imediata. Trocar permite escolher a posição de entrada. Inverter gasta a ação do integrante atual.

Sortear equipes reinicia o duelo com seis das sete formas básicas. Revanche repete a composição inicial e a semente. Fugir, Esc ou F5 voltam ao carro e restauram a pausa anterior. O teste não concede recompensas nem consome itens.

Para verificar a interface após a importação do projeto, rode `godot --headless --path . --script res://batalha/testes_duelo.gd`.

## 0.0.3 • Controles do duelo

Na barra inferior, Dois jogadores mantém o teste manual. Contra IA deixa A com você e B com o computador. Automático entrega as duas equipes à IA. É possível alternar durante a partida. Nos dois modos com IA, a tela usa a perspectiva de A. Voltar a Dois jogadores permite ver a reserva de B na vez dela.

O botão 1x alterna entre 1x, 2x e 4x. A IA aguarda 1,2 s, 0,6 s ou 0,3 s por ação. Não há limite de tempo para o jogador.

A IA ofensiva estima dano com atributos básicos dos oponentes revelados, considera recuo e prioriza nocautes. Não prevê proteção do parceiro, não planeja trocas nem usa suporte de forma estratégica. Na reposição escolhe a primeira opção legal.

Para comparar os eventos nas três velocidades, execute `godot --headless --script res://batalha/testes_ia.gd`.

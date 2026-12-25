# Cozy Roadtrip • Decisões

**Revisão 02 · 25/12/2026** · [Contrato](CONTRATO.md) · [Bestiário](BESTIARIO.md)

André define a direção do projeto. Esta revisão registra o escopo do protótipo. Os números de balanceamento são referências configuráveis para execução dos testes.

## Como trabalhar
- Português brasileiro, direto, discordando quando houver motivo. Por quê: o objetivo é o melhor jogo, não concordância.
- Claude: janela, carro, viagem. GPT: coleção, criaturas, motor de batalha e simulação. Por quê: dono claro por assunto.
- Não herdar código, regras ou roadmap de A Canção dos Sete. Por quê: é outro jogo.

## Aprovado

O formato principal é Desktop Companion. Reavaliar um jogo tradicional somente após testar o protótipo. A viagem deve funcionar por horas sem exigir atenção.

| Decisão | Por quê |
|---|---|
| Godot 4.7.2, GDScript tipado, Compatibility, 30 FPS | Jogo 2D leve, que fica aberto durante o trabalho; tipagem facilita refatorar |
| Janela sem bordas acima da barra de tarefas, 270 px em 1080p (216 como alternativa) | André testou e preferiu 270: mais espaço para cenário e carro |
| Pixel art em 960 x 135 internos, ampliação inteira 2x | Pixels regulares e arte legível |
| Carro de 224 x 78 | O 48 px inicial de altura era arbitrário; o maior dá espaço ao motorista |
| Ostra Burocrata: sedã inspirado em um tipo de carro dos anos 80, sem marca original | Evocar a época sem usar nome ou marca |
| Estética pixel art, com Nausicaä e Hora de Aventura só como inspiração | Arte própria |
| Velocidade média = multiplicador 2,0; bônus a aumentam | Foi a mais interessante no teste |
| Arte substituível sem refazer o código | As imagens atuais (geradas no Gemini) são provisórias |
| Criaturas, por enquanto, só numa janela de coleção com características | Validar a coleção antes de desenhar passageiros |

## Estado da 0.0.1
Janela testada por André no Windows, sem incômodos. Escalas de 125% e 150% e consumo de CPU/GPU: sem resultado registrado.

## Direções das discussões anteriores
- Exploração automática e coleção, com duelos 2x2 opcionais contra IA. Por quê: servir a quem só olha às vezes e a quem quer jogar.
- A ausência nunca inutiliza o veículo nem pressiona o jogador. Por quê: é um jogo para acompanhar o trabalho.
- Cronômetro de foco opcional e sem bônus. Por quê: não punir quem não usa.
- Venda manual; favoritos e shinies protegidos. Por quê: evitar perdas acidentais.

## Limites do protótipo

A viagem mantém seu desenvolvimento separado. Recompensas por distância, bônus de velocidade, agrados de recrutamento, montagem do cenário por peças, economia, durabilidade, ciclo de luz e progresso com o aplicativo fechado pertencem à frente de Viagem. O teste isolado do combate usa equipes locais.

## Monster Taming

Sete linhas evolutivas, com as formas básicas no primeiro teste. Ver [fichas, golpes e parâmetros](BESTIARIO.md). Os arquétipos ajudam a distribuir atributos e são independentes do elemento.

### Coleção e equipe

- Começar com sete espécies monotipo, uma por tipo. A estrutura admite um segundo tipo futuramente. A essência da criatura determina o tipo, independentemente da anatomia.
- Sem níveis. Atributos base de HP, ATK, DEF, SP.ATK, SP.DEF e SPD. IVs representam potencial individual e EVs representam treinamento.
- Cada criatura equipa quatro golpes de efeito fixo e uma passiva com efeitos distintos na vanguarda e na retaguarda. Apenas o efeito da posição atual fica ativo.
- Cada equipe leva três indivíduos de espécies diferentes. Dois entram em campo e o terceiro começa oculto na reserva. A restrição de espécie vale para a equipe. A coleção aceita repetidos.
- Duelo opcional contra IA, com controle manual ou automático. As velocidades 1x, 2x e 4x afetam apenas a apresentação.

### Passageiros e treinamento

- Passageiros são apenas visuais e escolhidos no menu de criaturas, independentemente da equipe de batalha. Por quê: o jogador organiza a tática sem abrir mão das criaturas que acha mais bonitas. A exibição no carro fica para uma versão futura.
- A ordem da equipe é definida no menu de criaturas.
- Evoluir custa uma duplicata da mesma espécie. Cada +1 EV no atributo escolhido custa outra duplicata. Nunca somar pontos diretamente ao atributo base. O perfil inicial limita cada atributo a 20 EVs e o total a 40. Evoluir e maximizar o treino a partir de zero custa 41 duplicatas.
- Os quatro golpes são fixos no protótipo. A ideia do treinador pago nas cidades pertence a uma expansão futura. A herança shiny também fica fora desta entrega.

### Rodada e formação

1. Ordenar por SPD efetiva, com sorteio entre empatados a cada rodada. Cada criatura em campo decide e executa uma ação na sua vez. Sem prioridade de golpe, ações extras por SPD ou relógio de decisão.
2. Os dois adversários são alvos válidos. A vanguarda só protege o aliado quando uma habilidade ou passiva concede proteção.
3. Substituir voluntariamente ou inverter posições consome a ação de quem inicia. A escolha da posição de entrada não custa ação adicional. Quem entra só age na próxima rodada. Em qualquer entrada com aliado em campo, o jogador escolhe a posição de chegada. O aliado ocupa a outra posição e conserva seu direito de agir se ainda não agiu.
4. Quem sai mantém o HP, perde os estágios de buffs e debuffs e fica com os status individuais congelados. A passiva fica inativa. A fadiga continua atingindo a reserva.
5. Uma derrota deixa a vaga vazia até o fim da rodada. O sobrevivente mantém sua posição nesse intervalo. A reposição é gratuita, antes da iniciativa seguinte. Uma criatura sozinha assume a vanguarda na reorganização.
6. Se as duas criaturas em campo caírem, uma reserva saudável mantém a equipe na disputa. Perder as três encerra o duelo. Se ambas as equipes perderem a última criatura simultaneamente, registrar empate com derrota para ambas.

A fadiga existe para impedir duelos infinitos. A meta de duração é de até 16 rodadas, sem encerrar o combate nesse ponto. Um eventual empate com derrota para ambas é aceito.

### Tipos e efetividade

Grade de referência para o primeiro teste. Cada linha representa o atacante. As três relações restantes são neutras, inclusive contra o próprio tipo.

| Tipo | Abrangência | Forte contra | Fraco contra |
|---|---|---|---|
| Água | Líquidos, gelo, névoa | Fogo, Terra | Natureza, Espírito |
| Fogo | Calor, combustão, cinzas | Natureza, Artificial | Água, Terra |
| Terra | Rocha, areia, cristais, ruína | Fogo, Espírito | Água, Ar |
| Ar | Correntes de ar, clima | Terra, Natureza | Artificial, Espírito |
| Natureza | Flora, veneno, insetos | Água, Artificial | Fogo, Ar |
| Artificial | Metal, máquinas, sucata | Ar, Espírito | Fogo, Natureza |
| Espírito | Fantasmas, seres feéricos | Água, Ar | Terra, Artificial |

### Golpes e condições

- Sem precisão ou esquiva. Testar sem recurso universal de energia, PP ou recarga. A descrição de cada golpe informa custos como preparação, recuo, exaustão ou perda de atributos.
- Estágios de −3 a +3. Cada estágio altera ATK, DEF, SP.ATK ou SP.DEF em 10% e SPD em 5%. Críticos têm escala própria.
- Um único status individual por vez. Queimadura, paralisia e envenenamento são persistentes. Sonolência é temporária.

| Status | Efeito |
|---|---|
| Queimadura | Dano ao fim da rodada e redução de ATK físico |
| Paralisia | Reduz SPD efetiva sem impedir a ação |
| Envenenamento | Dano ao fim da rodada |
| Sonolência | Perde um estágio de DEF por rodada. Ao sofrer dano, acorda e recupera somente a DEF perdida pelo sono |

**Provocar** não ocupa o espaço de status. A criatura pode atacar o provocador ou sair por substituição voluntária. Qualquer golpe que cause dano é válido, inclusive em área e com carregamento, desde que inclua o provocador. Cura, suporte e inversão de posições isolados ficam bloqueados. Sem ataque válido, usar Desespero se permanecer em campo. É um golpe físico fraco, sem tipo, com recuo igual ao HP efetivamente retirado.

**Penalidades.** O golpe continua disponível mesmo que sua penalidade de atributo já tenha atingido o mínimo. Aplicar a redução até −3. Os demais custos descritos no golpe continuam valendo.

**Fim da rodada**

1. Encerrar as ações individuais.
2. Calcular regeneração e dano residual sobre o mesmo estado das criaturas vivas.
3. Aplicar o saldo simultaneamente. Com 4 HP, cura de 5 e veneno de 5, a criatura continua com 4 HP.
4. Atualizar efeitos temporários.
5. Aplicar fadiga simultânea a todos os sobreviventes, incluindo reservas.
6. Verificar derrotas e resultado do duelo.
7. Se o duelo continuar, preencher vagas com as reservas.
8. Atualizar passivas e ordenar a iniciativa da próxima rodada.

**Fadiga** atinge simultaneamente todas as criaturas vivas, inclusive as reservas. O dano cresce a cada rodada de prolongamento. A vitória depende das derrotas em campo, sem decisão por relógio ou pontuação.

### Parâmetros experimentais

| Sistema | Ponto de partida para os testes |
|---|---|
| IV e EV | 0 a 20 por atributo, até 40 EVs totais. Cada IV acrescenta 0,5% da base e cada EV acrescenta 1% |
| SPD | Ordenar antes de arredondar para exibição. Testar atualização da fila na rodada seguinte |
| Crítico | Estágios 0 a +4 com 5%, 15%, 30%, 50% e 100% de chance. Dano ×1,25 |
| STAB e tipo | STAB ×1,20 uma vez se o golpe coincidir com um tipo do usuário. Fraqueza ×1,50, resistência ×0,75 e neutro ×1 |
| Variação de dano | Começar desativada. Comparar com 90% a 100% pelo controle de debug |
| Fadiga | Começar na rodada 11 com 5% do HP máximo e somar 5 pontos percentuais por rodada até 100% |

### Referência de implementação

- Método D com K = 0,75 e n = 1,5. A seção Balanceamento no Inspector reúne os parâmetros globais. Poder e efeitos ficam nos dados de cada golpe e passiva.
- Soprino na vanguarda fica imune a reduções de SPD. Na retaguarda, aumenta em 10% a SPD do parceiro. Cinzeiro na retaguarda recebe +2 estágios de crítico, equivalentes a 30% de chance no perfil inicial.
- O motor executa os duelos isoladamente. A IA usa somente informações reveladas. Uma semente, um perfil e uma sequência de ações idênticos devem produzir o mesmo resultado em 1x, 2x e 4x.

# Cozy Roadtrip • Decisões

**Revisão 14 · 29/12/2026 · 0.0.19** · [Contrato](CONTRATO.md) · [Bestiário](BESTIARIO.md)

André define a direção do projeto. Esta revisão registra o escopo do protótipo. A chance de captura de **20% por criatura está aprovada**. Os intervalos de **6 minutos por agrado** e **10 minutos por encontro comum** são provisórios e servem apenas para testes. Só devem ser tratados como definitivos após aprovação explícita de André.

## Como trabalhar
- Português brasileiro, direto, discordando quando houver motivo. Por quê: o objetivo é o melhor jogo, não concordância.
- André dirige o projeto. GPT responde pelo desenvolvimento integrado durante o recesso do Claude. A divisão de pastas descreve responsabilidades técnicas.
- Conferir a versão mais recente da `main` antes de editar. Publicar diretamente nela e reservar branches para caminhos divergentes. Trabalhar sem agentes adicionais até nova orientação.
- Não herdar código, regras ou roadmap de A Canção dos Sete. Por quê: é outro jogo.

## Aprovado

O formato principal é Desktop Companion. Reavaliar um jogo tradicional somente após testar o protótipo. A viagem deve funcionar por horas sem exigir atenção.

| Decisão | Por quê |
|---|---|
| Godot 4.7.2, GDScript tipado, Compatibility, 30 FPS | Jogo 2D leve, que fica aberto durante o trabalho; tipagem facilita refatorar |
| Janela sem bordas acima da barra de tarefas, faixa de 270 px em 1080p, expansível para painéis | André testou e preferiu 270: mais espaço para cenário e carro |
| Pixel art em 960 × 135 de referência, escala 2× em 1080p | Pixels regulares e arte legível |
| Carro de 224 x 78 | O 48 px inicial de altura era arbitrário; o maior dá espaço ao motorista |
| Ostra Burocrata: sedã inspirado em um tipo de carro dos anos 80, sem marca original | Evocar a época sem usar nome ou marca |
| Estética pixel art, com Nausicaä e Hora de Aventura só como inspiração | Arte própria |
| Velocidade inicial de 60 km/h, alternável entre 30, 60 e 90 km/h | Foi a mais interessante no teste |
| Arte substituível sem refazer o código | As imagens atuais (geradas no Gemini) são provisórias |
| Passageiros visuais adiados | Validar a coleção antes de desenhar passageiros |

## Estado da versão 0.0.19

A estrada continua em movimento com os painéis abertos. O duelo pausa a viagem e restaura a pausa anterior ao sair. O jogador pode deixar encontros reservados sem prazo. Não há progresso com o aplicativo fechado.

### Duelo na estrada

A interface segue a referência de 1344 × 756 com quatro golpes em duas colunas e ações à direita. A equipe A aparece de costas, a B de frente. Cada criatura tem sombra e pode ser selecionada pelo desenho ou pelo cartão. As sete evoluções têm poses próprias de frente e de costas em `Evolution_Battle.webp`. Farolento e Fuliastro flutuam sobre sombras fixas. As sete formas básicas Shiny usam `Battle_pose_Shiny.webp`. As sete evoluções Shiny usam as poses de frente e de costas de `Evolution_Battle_Shiny.webp`. Todas as variantes raras mantêm a estrela ✦.

### Tráfego ambiental

O Chevalet Chameleon 69 e o Chevalet Cassete GTi se aproximam pela esquerda, alternam a dianteira por 12 segundos e seguem pela direita. O ciclista usa duas poses e é ultrapassado pelo jogador. Para teste, o primeiro evento ocorre após 15 segundos de movimento. Depois de cada passagem, o próximo intervalo varia entre 35 e 75 segundos. Debug permite substituir o evento atual por qualquer uma das três opções. Durante os 12 segundos lado a lado, clique no rival ou em Racha. O sprint de teste tem 400 m, largada lançada após três segundos, aceleração automática e cinco marchas. Espaço ou o botão troca a marcha. A janela verde de teste dura aproximadamente 500, 300, 180 e 108 ms nas quatro trocas. O efeito visual de aceleração não altera a física do sprint. Esc sai. O vencedor segue à frente. Durante os quatro segundos do resultado, a velocidade retorna gradualmente ao cruzeiro anterior, a câmera recentraliza e o rival sai de quadro. Esc pula a transição. Vitória rende provisoriamente 100 moedas no inventário e derrota não desconta nada. O Diário registra a corrida. F3 alterna rivais em treino sem prêmio nem registro. A viagem e seus temporizadores ficam suspensos durante a prova.

### Luz e clima

Um dia dura 60 minutos de viagem em movimento, independentemente da velocidade. A jornada começa às 08h. Amanhecer das 05h às 07h, dia até 17h, entardecer até 19h e noite até 05h. Os faróis acompanham a luz. Chuva, neblina, estrelas e meteoros são apenas visuais.

Parâmetros provisórios de teste por trecho de três minutos de relógio real em movimento: 65% de céu limpo, 20% de chuva e 15% de neblina. A transição dura 15 segundos. A chuva de meteoros tem sorteio de 5% por trecho, com uma janela de 30 segundos restrita à noite limpa. O botão Debug abaixo do X reúne atalhos e prévias clicáveis. Natural restaura o ciclo. F8 fica livre para o editor.

### Ritmo de viagem

| Gatilho | Efeito |
|---|---|
| 6 minutos em movimento (provisório) | +1 agrado |
| 10 minutos em movimento (provisório) | Encontro comum |
| A cada 5 km | +1 de afinidade para cada integrante da equipe ativa, até 100 |
| 10 km após enviar uma criatura em expedição | Retorno com dois agrados |
| A cada 25 km | A vanguarda traz um agrado ou dois se tiver pelo menos 50 de afinidade |
| A cada 50 km | Encontro especial, se houver vaga |

A barra acompanha o ciclo de 50 km. A 60 km/h, são 50 minutos em movimento. Acelerar altera o tempo até os marcos por distância. A velocidade do carro não altera os dois intervalos provisórios. Quando os encontros coincidem, o especial é processado primeiro. Com três grupos reservados, novos encontros são ignorados.

### Encontros e recrutamento

Cada grupo tem três formas básicas distintas. Os IVs e o brilho são sorteados na geração. A chance shiny por indivíduo é 1/512 no comum e 1/32 no especial. A vitória libera uma tentativa independente por criatura, ao custo de um agrado. **Chance de captura aprovada em 20% por tentativa.** Guardar mantém as tentativas restantes e ocupa a vaga. Dispensar exige confirmação. Derrota, empate ou fuga confirmada encerram o encontro. [Manual de recrutamento](BESTIARIO.md#encontros-e-captura).

### Navegação e progresso

- **Criaturas** reúne Ficha, Organizar, Equipe, Treino, Bestiário e Tipos. A ficha permite comparar indivíduos. O bestiário mantém descobertas após libertação e mostra as passivas e os quatro golpes. Tipos exibe as 49 relações do combate.
- **Viagem** reúne expedições e afinidade. Floresta dos Fungos e Vale dos Gigantes alternam a cada 50 km. O campo `origem` registra a rota do encontro. Grupos antigos sem esse campo pertencem à floresta. A prévia do Debug só muda o cenário. **Diário** reúne notas, marcos, capturas relevantes, recordes, evoluções e conquistas. Ambos abrem diretamente na estrada.
- A coleção aceita duplicatas sem limite artificial. Há busca, filtros, ordenação, favoritos, apelidos e libertação individual ou em lote com confirmação. Favoritos, integrantes da equipe ativa ou de formações salvas e criaturas em expedição ficam protegidos. **Shiny por si só não bloqueia libertação nem consumo.**
- A equipe ativa e até três formações salvas usam IDs individuais. Vitórias, derrotas e nocautes diretos são registrados com a equipe personalizada, inclusive em F5. Sortear equipes desativa esse registro.

### Propostas e pontos em aberto

Passageiros visuais, cronômetro de foco opcional sem bônus, venda manual, proteção automática de shinies, novas rotas, comércio e durabilidade continuam fora da versão atual. Personalidades, tamanhos e ovos estão adiados. A faixa inicial foi testada por André no Windows. Permanecem em aberto a avaliação em escalas de 125% e 150% e o perfil de CPU/GPU.

## Monster Taming

Sete linhas evolutivas, com sete formas básicas e sete evoluções disponíveis. Ver [fichas, golpes e parâmetros](BESTIARIO.md). Os arquétipos ajudam a distribuir atributos e são independentes do elemento.

### Coleção e equipe

- Começar com sete espécies monotipo, uma por tipo. A estrutura admite um segundo tipo futuramente. A essência da criatura determina o tipo, independentemente da anatomia.
- Sem níveis. Atributos base de HP, ATK, DEF, SP.ATK, SP.DEF e SPD. IVs representam potencial individual e EVs representam treinamento.
- Cada criatura equipa quatro golpes de efeito fixo e uma passiva com efeitos distintos na vanguarda e na retaguarda. Apenas o efeito da posição atual fica ativo.
- Cada equipe leva três indivíduos de linhagens diferentes. Dois entram em campo e o terceiro começa oculto na reserva. A restrição de linhagem vale para a equipe. A coleção aceita repetidos.
- Duelo opcional contra IA, com controle manual ou automático. As velocidades 1x, 2x e 4x afetam apenas a apresentação.

### Passageiros e treinamento

- Na proposta futura, passageiros serão apenas visuais e escolhidos no menu de criaturas, independentemente da equipe de batalha. Por quê: o jogador organiza a tática sem abrir mão das criaturas que acha mais bonitas. A exibição no carro fica para uma versão futura.
- A ordem da equipe é definida no menu de criaturas.
- Evoluir consome uma duplicata da mesma espécie. Treinar consome um doador marcado e oferece 5 EVs da mesma linhagem, 3 do mesmo tipo em outra linhagem ou 2 de outro tipo. Limites de 20 por atributo e 40 no total. O excedente é descartado. Se nenhum ponto couber, o doador permanece.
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

Matriz da versão 0.0.17. Cada linha representa o atacante. As três relações restantes são neutras, inclusive contra o próprio tipo.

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
| Variação de dano | Começar desativada. Comparar com 90% a 100% pelo perfil de balanceamento |
| Fadiga | Começar na rodada 11 com 5% do HP máximo e somar 5 pontos percentuais por rodada até 100% |

### Referência de implementação

- Método D com K = 0,75 e n = 1,5. A seção Balanceamento no Inspector reúne os parâmetros globais. Poder e efeitos ficam nos dados de cada golpe e passiva.
- Soprino na vanguarda fica imune a reduções de SPD. Na retaguarda, aumenta em 10% a SPD do parceiro. Cinzeiro na retaguarda recebe +2 estágios de crítico, equivalentes a 30% de chance no perfil inicial.
- O motor executa os duelos isoladamente. A IA usa somente informações reveladas. Uma semente, um perfil e uma sequência de ações idênticos devem produzir o mesmo resultado em 1x, 2x e 4x.

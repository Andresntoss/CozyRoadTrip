# Cozy Roadtrip • Bestiário e manual de combate

**Revisão 04 · 28/12/2026 · 0.0.11**

[Bestiário](#bestiário) · [Golpes](#golpes) · [Atributos](#atributos) · [Arquétipos](#arquétipos) · [Combate](#combate) · [Balanceamento](#balanceamento) · [Testes](#testes)

O [catálogo](criaturas/catalogo.tres) contém sete linhagens jogáveis, cada uma com forma básica e evolução. A evolução conserva os quatro golpes e a passiva da linhagem. As descrições de aparência e de comportamento na estrada orientam a arte futura.

Em **Criaturas → Bestiário**, selecione uma forma conhecida para consultar os atributos base, os efeitos da passiva na vanguarda e na retaguarda e os quatro golpes com descrição, elemento, categoria, alvo e poder quando aplicável. O registro continua disponível após libertar a criatura.

Em **Criaturas → Tipos**, leia o golpe na linha e o alvo na coluna. A matriz usa a mesma função do motor para as 49 combinações. Água contra Fogo causa 1,5× e Fogo contra Água causa 0,75×. Golpes sem tipo têm multiplicador neutro.

[Encontros e captura](#encontros-e-captura) · [Treinamento](#progressão-sem-níveis) · [Decisões gerais](DECISOES.md) · [Integração](CONTRATO.md)

## Bestiário


| Nº | Base | Evolução | Tipo | Arquétipo | Passiva |
|---|---|---|---|---|---|
| 001 | Marécula | Marévia | Água | Bruiser especial | Reservatório Vivo |
| 002 | Cinzeiro | Brasalha | Fogo | Atacante físico | Brasa Viva |
| 003 | Marco-Lito | Zō-Lito | Terra | Tank físico | Guardião da Estrada |
| 004 | Soprino | Ciclora | Ar | Controlador | Corrente Favorável |
| 005 | Musgato | Micelino | Natureza | Suporte | Rede Micelial |
| 006 | Ferruxo | Montarço | Artificial | Tank especial | Blindagem Isolante |
| 007 | Farolento | Fuliastro | Espírito | Atacante misto | Chama Errante |

### 001 · Marécula → Marévia

**Água · Bruiser especial**

**Marécula.** Pequena lesma do mar de corpo translúcido e gelatinoso, com reflexos azul-esverdeados que deixam ver o movimento sutil de fluidos internos. No dorso, carrega uma bacia rasa e levemente calcificada que guarda água morna e cintilante. Quando se desloca, deixa um rastro úmido e silencioso no asfalto; em combate, a energia drenada dos alvos parece escorrer pelas bordas da concha e retornar em gotas mornas para ela e para o parceiro.

**Gancho de estrada.** Deixa um rastro úmido e calmo perto de poças de asfalto após a chuva.

**Marévia.** Evolução mais ampla, alta e serena, mantendo a essência de lesma do mar translúcida mas agora atravessada por veias bioluminescentes que pulsam em tons de água e âmbar. O casco cresce em camadas sobrepostas, funcionando como um reservatório vivo de maré e névoa que transborda fios luminosos quando a dupla mantém o ritmo. Em vez de apenas absorver o entorno, ela passa a irradiar uma presença de oásis contido.

**Gancho de estrada.** Parece carregar um oásis particular, transbordando fios de luz.

**Reservatório Vivo**

| Vanguarda | Retaguarda |
|---|---|
| Recupera 20% do dano direto que causa. | Cura o aliado em 15% do dano direto que causa. |

**Golpes** — 01 Jato de Maré · 02 Ressaca · 03 Névoa Morna · 04 Brisa Fria

**Leitura tática.** Na frente, sustenta a própria pressão. Atrás, ataque o alvo mais vulnerável para curar melhor o parceiro. A cura usa o dano real, sem excedente.

### 002 · Cinzeiro → Brasalha

**Fogo · Atacante físico**

**Cinzeiro.** Coruja compacta de plumagem escura, fosca e impregnada de fuligem, com contornos que lembram carvão recém-apagado. Os olhos âmbar ardem como brasas sob as sobrancelhas, e cada respiração solta estalos secos e faíscas curtas que mal iluminam o entorno. Tem postura vigilante e discreta, perfeita para observar acostamentos e guard-rails frios ao entardecer.

**Gancho de estrada.** Costuma pousar em guard-rails frios ou postes de acostamento ao entardecer.

**Brasalha.** Ave bípede de porte mais imponente e agressivo, com garras incandescentes que marcam o chão com calor residual e plumas rasgadas nas pernas como tiras chamuscadas. As asas curtas se projetam como ombreiras de brasa, enquanto a crista dupla no alto da cabeça arrasta uma faixa contínua de fumaça escura pelas costas. Carrega a energia de quem já atravessou incêndios de serra e não recua diante do vento.

**Gancho de estrada.** Marca trechos de serra com um rastro de cinza quente que demora a dissipar.

**Brasa Viva**

| Vanguarda | Retaguarda |
|---|---|
| Com até 50% do HP, causa 30% mais dano direto. | Recebe +2 estágios de crítico (30% no perfil inicial). |

**Golpes** — 05 Bicada em Brasa · 06 Mergulho Ardente · 07 Impacto · 08 Pó de Carvão

**Leitura tática.** O recuo pode ativar Brasa Viva para o próximo golpe. Ficar ferido também facilita um nocaute antes da próxima ação.

### 003 · Marco-Lito → Zō-Lito

**Terra · Tank físico**

**Marco-Lito.** Golem compacto e maciço, esculpido em blocos de pedra cinza com fissuras discretas e runas douradas apagadas que acendem de leve quando pressionado. Pequenos tufos de musgo se acomodam nas juntas, reforçando a impressão de um marco quilométrico antigo esquecido à beira da rota. Sua presença é pesada, teimosa e quase imóvel diante de empurrões.

**Gancho de estrada.** Surge em curvas fechadas e encostas onde o asfalto já cedeu.

**Zō-Lito.** Guardião monumental de rocha vulcânica, inspirado na iconografia de Dōsojin e Jizō, com textura porosa e veios escuros de basalto. Usa uma faixa gasta amarrada ao corpo e um chapéu cônico de pedra rachado, salpicado por minérios de cobre oxidado, remetendo a um *kasa* ancestral. Pequenas pilhas de pedras flutuam em órbita curta junto aos ombros, dando a ele a gravidade de um santuário de montanha.

**Gancho de estrada.** Funciona como um altar de passagem em estradas de montanha e mirantes esquecidos.

**Guardião da Estrada**

| Vanguarda | Retaguarda |
|---|---|
| Recebe 20% menos dano físico direto. | O aliado recebe 15% menos dano físico direto. |

**Golpes** — 09 Pedra de Marco · 10 Abalo · 11 Provocar · 12 Assentar

**Leitura tática.** Use Provocar para atrair golpes físicos. Contra atacantes especiais, a defesa alta pode dar uma falsa sensação de segurança.

### 004 · Soprino → Ciclora

**Ar · Controlador**

**Soprino.** Esquilo-voador esguio e leve, de pelagem clara e membranas curtas esticadas entre os membros anteriores e posteriores. Tem expressão curiosa e inquieta, feita para farejar mudanças bruscas de pressão antes mesmo da chuva chegar. Na estrada, parece aproveitar qualquer corrente lateral ou vácuo de passagem para planar com naturalidade.

**Gancho de estrada.** Acompanha o vácuo de veículos em trechos abertos e campos altos.

**Ciclora.** Acrobata de silhueta alongada e elegante, semelhante a uma marta, com mechas e fitas de pelo nos braços que dançam ao menor movimento. A cauda bifurcada atua como leme em curvas fechadas, enquanto o corpo inteiro parece cortar o ar com facilidade, erguendo poeira fina e brisa cortante por onde passa.

**Gancho de estrada.** Transforma estradas empoeiradas em corredores de vento cruzado.

**Corrente Favorável**

| Vanguarda | Retaguarda |
|---|---|
| Imune a reduções de SPD. | Aumenta a SPD do aliado em 10%. |

**Golpes** — 13 Rajada · 14 Ar Estático · 15 Vento de Cauda · 04 Brisa Fria

**Leitura tática.** Na frente, preserva a iniciativa mesmo sob paralisia. Atrás, acelera o parceiro. Para o teste, a imunidade suspende a redução de SPD sem remover o status.

### 005 · Musgato → Micelino

**Natureza · Suporte**

**Musgato.** Felino de porte recolhido, recoberto por camadas espessas de musgo, manchas de líquen e pequenos cogumelos roxos brotando ao longo do dorso. Duas hastes fúngicas finas se erguem sobre a cabeça como antenas sensoriais, captando a umidade do ar. Tem ar afável e silencioso, mas carrega o cheiro denso de mata fechada e solo fértil.

**Gancho de estrada.** Costuma aparecer onde trepadeiras invadem o acostamento.

**Micelino.** Felino maduro e imponente de mata densa, com raízes finas e fibrosas entrelaçadas à pelagem como uma rede viva. Uma gola de cogumelos roxos emoldura o pescoço e o dorso em contraste com o verde escuro, enquanto a cauda longa — reforçada por cipós — se estende com precisão para enlaçar e conter alvos.

**Gancho de estrada.** Domina rotas sombreadas e pontes antigas tomadas por vegetação.

**Rede Micelial**

| Vanguarda | Retaguarda |
|---|---|
| Ao sofrer dano direto, tem 20% de chance de paralisar o atacante, uma vez por ação. | Ao fim da rodada, cura 5% do HP máximo do aliado. |

**Golpes** — 16 Semente Pulsante · 17 Esporos Roxos · 18 Seiva Partilhada · 03 Névoa Morna

**Leitura tática.** Escolha entre manter a regeneração na retaguarda e expor-se para tentar paralisar. Guarde um ataque especial para responder a Provocar.

### 006 · Ferruxo → Montarço

**Artificial · Tank especial**

**Ferruxo.** Cãozinho mecânico montado com chapas reaproveitadas, rebites aparentes e manchas irregulares de ferrugem que contam histórias de oficina. As articulações expostas e o rabo em mola entregam um andar irregular e cheio de teimosia, como um protótipo de garagem que insiste em funcionar.

**Gancho de estrada.** Fareja oficinas abandonadas, borracharias e ferro-velho de beira de pista.

**Montarço.** Evolução encorpada e robusta, inspirada nos cães de resgate São Bernardo, com placas de isolamento térmico, luzes de emergência embutidas e um barril metálico preso ao pescoço. A silhueta troca o improviso de sucata por uma blindagem confiável, feita para abrir caminho em neblina espessa, lama e rotas de altitude.

**Gancho de estrada.** Abre passagem em neblina densa, lama ou trechos bloqueados.

**Blindagem Isolante**

| Vanguarda | Retaguarda |
|---|---|
| Recebe 20% menos dano especial direto. | O aliado recebe 15% menos dano especial direto. |

**Golpes** — 19 Mordida de Chapa · 20 Placa Isolante · 11 Provocar · 21 Cabo de Resgate

**Leitura tática.** Atrai ataques especiais ou protege o parceiro sem gastar ação. Cuidado com o fogo físico do Cinzeiro.

### 007 · Farolento → Fuliastro

**Espírito · Atacante misto**

**Farolento.** Massa densa de fuligem e fumaça escura que flutua sem pressa, com olhos âmbar de traço contido e garras esfumaçadas sustentando um lampião metálico antigo. O vidro levemente trincado deixa escapar um brilho quente e instável, cercado por fiapos de cinza que se desfazem no ar frio.

**Gancho de estrada.** Paira junto a postes apagados ou trechos de serra com vidro trincado.

**Fuliastro.** Figura espectral encapuzada, envolta por um manto de fuligem rasgada e bordas em constante desmanche, com o rosto afundado em sombra e o olhar âmbar mais penetrante. Ergue o lampião como um relicário aceso entre garras de fumaça, rodeado por brasas soltas e redemoinhos lentos que transformam qualquer trecho noturno em presságio.

**Gancho de estrada.** Assume a presença de um guia noturno em rotas desertas após a meia-noite.

**Chama Errante**

| Vanguarda | Retaguarda |
|---|---|
| Causa 20% mais dano físico direto. | Causa 20% mais dano especial direto. |

**Golpes** — 22 Corrente de Ferro · 23 Fogo-Fátuo · 07 Impacto · 24 Luz de Vigília

**Leitura tática.** Compare DEF e SP.DEF do alvo. A posição fortalece uma categoria, mas a outra continua disponível sem precisar trocar.

## Golpes

**Catálogo do protótipo.** Os quatro espaços de cada espécie formam uma seleção inicial. Os golpes compartilhados mantêm o mesmo efeito em todas as espécies. Aliado significa o outro integrante em campo. Uma habilidade de status sem poder não faz cálculo de dano. O tipo do golpe pode diferir do tipo da criatura.

O golpe 25 aparece apenas na emergência e não consome um dos quatro espaços. Todos os golpes equipáveis deste primeiro conjunto têm alvo único.

| ID | Golpe | Tipo | Categoria | Poder | Alvo | Efeito |
|---|---|---|---|---|---|---|
| 01 | Jato de Maré | Água | Especial | 60 | Inimigo | Dano direto. |
| 02 | Ressaca | Água | Especial | 90 | Inimigo | Após atacar, perde 1 estágio de SP.DEF. |
| 03 | Névoa Morna | Água | Status | — | Aliado | Remove o status individual do parceiro. |
| 04 | Brisa Fria | Ar | Especial | 40 | Inimigo | Reduz SPD em 1 estágio. |
| 05 | Bicada em Brasa | Fogo | Físico | 60 | Inimigo | Dano direto. |
| 06 | Mergulho Ardente | Fogo | Físico | 100 | Inimigo | Sofre recuo de 25% do dano real. |
| 07 | Impacto | Sem tipo | Físico | 50 | Inimigo | Dano neutro, sem STAB. |
| 08 | Pó de Carvão | Fogo | Status | — | Inimigo | Aplica queimadura. |
| 09 | Pedra de Marco | Terra | Físico | 60 | Inimigo | Dano direto. |
| 10 | Abalo | Terra | Físico | 40 | Inimigo | Reduz ATK em 1 estágio. |
| 11 | Provocar | Sem tipo | Status | — | Inimigo | Força o alvo a atacar o usuário ou sair. Ver regras de combate. |
| 12 | Assentar | Terra | Status | — | Usuário | Aumenta DEF em 2 estágios e reduz SPD em 1. |
| 13 | Rajada | Ar | Especial | 60 | Inimigo | Dano direto. |
| 14 | Ar Estático | Ar | Status | — | Inimigo | Aplica paralisia. |
| 15 | Vento de Cauda | Ar | Status | — | Aliado | Aumenta SPD em 2 estágios. |
| 16 | Semente Pulsante | Natureza | Especial | 60 | Inimigo | Dano direto. |
| 17 | Esporos Roxos | Natureza | Status | — | Inimigo | Aplica envenenamento. |
| 18 | Seiva Partilhada | Natureza | Status | — | Aliado | Transfere até 20% do HP máximo do usuário. Limite pela vida que falta ao alvo e deixe ao menos 1 HP no usuário. |
| 19 | Mordida de Chapa | Artificial | Físico | 60 | Inimigo | Dano direto. |
| 20 | Placa Isolante | Artificial | Status | — | Aliado | Aumenta SP.DEF em 2 estágios. |
| 21 | Cabo de Resgate | Artificial | Físico | 40 | Inimigo | Reduz SP.ATK em 1 estágio. |
| 22 | Corrente de Ferro | Espírito | Físico | 60 | Inimigo | Dano direto. |
| 23 | Fogo-Fátuo | Espírito | Especial | 60 | Inimigo | Dano direto espectral. |
| 24 | Luz de Vigília | Espírito | Status | — | Inimigo | Aplica sonolência. |
| 25 | Desespero | Sem tipo | Físico | 30 | Provocador | Emergencial. Sofre recuo igual ao HP que retirou do alvo. |

## Atributos

**Distribuição experimental.** BST é a soma dos seis atributos base antes de IVs e EVs. As linhagens com uma evolução passam de 450 para 500. Marévia usa a revisão para o casco em camadas, com SPD mantida em 60. O orçamento final pode mudar após testes.

| Nome | HP | ATK | DEF | SP.ATK | SP.DEF | SPD | BST |
|---|---|---|---|---|---|---|---|
| Marécula | 95 | 35 | 70 | 100 | 90 | 60 | 450 |
| Marévia | 110 | 35 | 80 | 110 | 105 | 60 | 500 |
| Cinzeiro | 70 | 115 | 65 | 40 | 60 | 100 | 450 |
| Brasalha | 80 | 130 | 70 | 40 | 65 | 115 | 500 |
| Marco-Lito | 115 | 75 | 125 | 30 | 75 | 30 | 450 |
| Zō-Lito | 130 | 85 | 140 | 30 | 85 | 30 | 500 |
| Soprino | 70 | 40 | 65 | 80 | 70 | 125 | 450 |
| Ciclora | 80 | 40 | 70 | 95 | 75 | 140 | 500 |
| Musgato | 100 | 30 | 80 | 75 | 90 | 75 | 450 |
| Micelino | 110 | 35 | 85 | 85 | 100 | 85 | 500 |
| Ferruxo | 110 | 65 | 80 | 35 | 120 | 40 | 450 |
| Montarço | 125 | 75 | 90 | 35 | 135 | 40 | 500 |
| Farolento | 75 | 95 | 60 | 95 | 60 | 65 | 450 |
| Fuliastro | 85 | 105 | 65 | 105 | 65 | 75 | 500 |

## Encontros e captura

| Grupo | Quando aparece | Chance shiny por indivíduo |
|---|---|---|
| Comum | 10 minutos em movimento durante os testes | 1/512 |
| Especial | Múltiplos de 50 km | 1/32 |

1. Abra **Encontro** e escolha um dos três grupos reservados. Cada grupo traz três formas básicas de linhagens distintas. O símbolo ✦ indica shiny. As espécies entram no bestiário ao gerar o grupo.
2. Escolha **Batalhar**. Controle a equipe A contra a IA ou use Automático. A equipe B usa os IVs sorteados na geração do grupo. As velocidades 1×, 2× e 4× alteram a apresentação.
3. Após vencer, escolha **Recrutar**. Cada criatura permite uma tentativa de 20% por um agrado. Sucesso e falha esgotam a tentativa. Sem agrados, a tentativa permanece disponível. A captura preserva IVs e brilho.
4. **Guardar** mantém o grupo e suas tentativas. **Dispensar** pede confirmação e libera a vaga. Usar as três tentativas libera a vaga automaticamente. Derrota, empate ou fuga confirmada encerram o grupo sem recrutamento.

Com três tentativas independentes, a chance de pelo menos uma captura é 48,8%. A média é 0,6 captura por grupo com todas as tentativas utilizadas.

### Progressão sem níveis

Os oito indivíduos iniciais têm IV zero. Os demais recebem seis IVs de 0 a 20. O potencial exibido é a soma dos IVs dividida por 120, em porcentagem. O treino altera os EVs. A evolução altera a forma e conserva a identidade, os IVs, os EVs e o brilho.

Na **Ficha**, marque o doador para treino. Selecione somente esse doador na primeira coluna e clique no nome do receptor. Na aba **Treino**, escolha um atributo ou Evoluir e confirme o consumo permanente.

| Operação | Doador | Resultado |
|---|---|---|
| Evolução | Mesma espécie do receptor | Próxima forma, se disponível |
| Treino | Mesma linhagem, inclusive outra forma | +5 EVs |
| Treino | Outra linhagem do mesmo tipo | +3 EVs. Regra prevista pelo motor, sem par no catálogo atual |
| Treino | Outro tipo | +2 EVs |

O limite é 20 EVs por atributo e 40 por indivíduo. Com 18 EVs em ATK e espaço no total, uma oferta de 5 acrescenta apenas 2 e consome o doador. Se nenhum ponto couber, a operação preserva o doador. O receptor não pode estar em expedição.

Favoritos, integrantes da equipe ativa ou de uma formação salva e criaturas em expedição ficam protegidos contra consumo e libertação. **Favorite os shinies que desejar proteger.**

**Fora do protótipo.** A transferência shiny preserva aparência, apelido, afinidade e EVs. Os seis IVs do doador da mesma espécie substituem os do receptor em bloco. Mostrar a comparação antes de consumir o doador. Proteger favoritos e shinies contra perda acidental.

## Arquétipos

Referências internas independentes do tipo. O mesmo papel admite distribuições próprias por espécie. Um futuro Tank físico de Natureza pode usar a mesma referência do Marco-Lito. As fichas das espécies prevalecem sobre a tabela genérica.

| Nome | HP | ATK | DEF | SP.ATK | SP.DEF | SPD | BST |
|---|---|---|---|---|---|---|---|
| Tank físico | 115 | 70 | 125 | 30 | 75 | 35 | 450 |
| Tank especial | 115 | 30 | 75 | 70 | 125 | 35 | 450 |
| Atacante físico | 70 | 115 | 65 | 35 | 65 | 100 | 450 |
| Atacante especial | 70 | 35 | 65 | 115 | 65 | 100 | 450 |
| Glass Cannon físico | 55 | 130 | 50 | 35 | 50 | 130 | 450 |
| Glass Cannon especial | 55 | 35 | 50 | 130 | 50 | 130 | 450 |
| Bruiser físico | 100 | 105 | 95 | 35 | 65 | 50 | 450 |
| Bruiser especial | 100 | 35 | 65 | 105 | 95 | 50 | 450 |
| Suporte | 100 | 35 | 80 | 60 | 95 | 80 | 450 |
| Controlador | 75 | 35 | 65 | 75 | 75 | 125 | 450 |
| Generalista | 75 | 75 | 75 | 75 | 75 | 75 | 450 |
| Atacante misto | 70 | 100 | 55 | 100 | 55 | 70 | 450 |

Tanks absorvem dano da categoria correspondente. Atacantes priorizam dano e iniciativa. Glass Cannons levam essa especialização ao extremo. Bruisers mantêm pressão por várias rodadas. Suportes sustentam o aliado e controladores alteram as opções do adversário. O generalista distribui seus pontos igualmente. O misto procura a defesa mais baixa do alvo.

## Combate

### Formação e sequência

1. Escolher três indivíduos de linhagens distintas. Vanguarda e retaguarda iniciam em campo. A reserva permanece oculta até aparecer. A IA só pode consultar informações reveladas.
2. Ordenar os participantes pela SPD efetiva, sem arredondar. Sortear empates a cada rodada. Cada criatura escolhe e executa sua ação na própria vez. Sem prioridade ou ações extras por velocidade.
3. Qualquer adversário pode ser alvo. A posição seleciona a passiva. Só há proteção quando prevista por golpe ou passiva. A passiva fica inativa na reserva.
4. Substituição voluntária gasta a ação. Quem sai mantém HP, perde estágios convencionais e congela seus status. Quem entra escolhe a posição e só age na próxima rodada. O aliado deslocado conserva sua ação se ainda não agiu.
5. Uma derrota cancela a ação ainda não executada e deixa o espaço vazio até o fim da rodada. O parceiro conserva a posição. Depois dos efeitos finais, a reserva entra gratuitamente na posição escolhida. Se restar apenas uma criatura, ela assume a vanguarda.
6. Sem criaturas vivas, a equipe perde. Se ambos os lados ficarem sem sobreviventes ao mesmo tempo, há empate com derrota para ambos. Não há vitória por relógio. O objetivo de até 16 rodadas orienta testes.
7. No modo manual, a decisão pode esperar. O automático delega decisões à IA. Acelerar a apresentação para 2x ou 4x preserva os cálculos e a velocidade da viagem.

### Tipos

O tipo do golpe determina a linha e o tipo do alvo determina a coluna. As sete espécies iniciais são monotipo. Um segundo tipo ficará para depois. Sem tipo usa ×1 e não recebe STAB.


| Tipo | Abrangência |
|---|---|
| Água | Líquidos, gelo, névoa |
| Fogo | Calor, combustão, cinzas |
| Terra | Rocha, areia, cristais, ruína |
| Ar | Correntes de ar, clima |
| Natureza | Flora, veneno, insetos |
| Artificial | Metal, máquinas, sucata |
| Espírito | Fantasmas, seres feéricos |


| Golpe / alvo | Água | Fogo | Terra | Ar | Natureza | Artificial | Espírito |
|---|---|---|---|---|---|---|---|
| Água | 1 | 1,50 | 1,50 | 1 | 0,75 | 1 | 0,75 |
| Fogo | 0,75 | 1 | 0,75 | 1 | 1,50 | 1,50 | 1 |
| Terra | 0,75 | 1,50 | 1 | 0,75 | 1 | 1 | 1,50 |
| Ar | 1 | 1 | 1,50 | 1 | 1,50 | 0,75 | 0,75 |
| Natureza | 1,50 | 0,75 | 1 | 0,75 | 1 | 1,50 | 1 |
| Artificial | 1 | 0,75 | 1 | 1,50 | 0,75 | 1 | 1,50 |
| Espírito | 1,50 | 1 | 0,75 | 1,50 | 1 | 0,75 | 1 |

### Status e controle

Um status individual por vez. Os efeitos abaixo descrevem as regras escolhidas. As intensidades usam o perfil inicial.

| Status | Comportamento | Teste inicial |
|---|---|---|
| Queimadura | Dano persistente no fim da rodada e redução de ATK | 5% do HP máximo e −20% ATK |
| Paralisia | Reduz SPD sem impedir a ação | −25% SPD |
| Envenenamento | Dano persistente no fim da rodada | 10% do HP máximo |
| Sonolência | Perde um estágio de DEF a cada rodada. Ao receber dano, recupera só a DEF perdida pelo sono | Calcular o golpe antes de acordar. Respeitar o limite de −3 |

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

**Fadiga** causa dano simultâneo a todas as criaturas vivas, inclusive as reservas. Não pode ser evitada por substituição. A progressão experimental acumula 105% do HP máximo entre as rodadas 11 e 16 antes de curas e arredondamentos. A batalha continua enquanto ambos os lados tiverem sobreviventes.

### Convenções de combate

- Reposicionar custa a ação do iniciador. Trocar de posição atualiza as passivas imediatamente. Recalcular a iniciativa só na abertura da próxima rodada.
- Provocar dura até a próxima ação do afetado e termina se o provocador sair. Um segundo status individual falha sem apagar o anterior. O dano direto do golpe continua válido.
- Ao fim da rodada, resolver dano residual e cura passiva, depois sonolência e fadiga. Verificar derrotas antes de repor vagas. Nenhuma cura passiva revive criaturas.
- Tratar a penalidade do sono como parte do status congelado na reserva. Debuffs convencionais são zerados. Usar apenas dano direto para as reduções dos Tanks e para a recuperação de Marécula.

## Balanceamento

**Método D aprovado.** A escala abaixo é experimental. Manter os parâmetros globais na seção Balanceamento do Inspector, com um Resource compartilhado. Poder e efeitos próprios ficam nos dados dos golpes e das passivas. Cada teste deve registrar o perfil usado.

```text
Atributo treinado = base × (1 + IV × 0,005 + EV × 0,01)
Dano base = Poder × K × Aⁿ / (Aⁿ + Dⁿ)
Dano final = dano base × STAB × efetividade × crítico × variação × demais efeitos
```

Para golpes físicos, usar ATK e DEF efetivos. Para especiais, usar SP.ATK e SP.DEF. Aplicar os estágios e demais efeitos de atributo antes da fórmula. Arredondar o dano uma vez no fim, com mínimo de 1 para golpes ofensivos válidos e não bloqueados.

| Grupo | Parâmetros iniciais |
|---|---|
| Fórmula | K = 0,75 e n = 1,5. K regula o dano geral. n regula a influência da diferença entre ataque e defesa |
| Genética e treino | 0–20 IVs e 0–20 EVs por atributo. Até 40 EVs por indivíduo |
| Estágios definidos | −3 a +3. Cada estágio vale 10% da base treinada para ATK, DEF, SP.ATK e SP.DEF. Para SPD vale 5% |
| Críticos | Estágios 0 a +4 com 5%, 15%, 30%, 50% e 100% de chance. Multiplicador ×1,25 |
| STAB | ×1,20 uma vez quando o golpe corresponde ao tipo do usuário |
| Variação | Desativada por padrão. Variação configurável entre 90% e 100% |
| Fadiga | Começa na rodada 11 em 5% do HP máximo. Cresce 5 pontos percentuais por rodada até 100% |

**Exemplo reproduzível.** Com ataque e defesa iguais, a fração é 0,5. Um golpe de poder 60 com STAB contra alvo neutro, sem crítico ou outros efeitos, causa 60 × 0,75 × 0,5 × 1,20 = **27 de dano**.

## Testes

| Questão | Cenário de teste |
|---|---|
| O generalista precisa de ajuste? | Comparar o perfil de 75 em tudo com especialistas usando o mesmo conjunto de golpes e os mesmos parceiros. Medir vitórias e ações úteis antes de mudar o BST |
| O misto compensa o investimento? | Alternar a posição de Farolento contra os dois Tanks e comparar ações gastas e dano |
| Há vantagem excessiva da iniciativa? | Incluir os dois Glass Cannons como adversários de teste. Contar derrotas antes da primeira ação e mudanças reais de ordem provocadas por Soprino |
| A proteção funciona? | Comparar Marco-Lito e Ferruxo contra Cinzeiro e Marécula. Repetir com golpes neutros para separar resistência elemental de defesa |
| A cura prolonga demais os duelos? | Testar Marécula com Musgato. Registrar rodadas, cura efetiva, mortes por fadiga e empates |
| A troca preserva o estado correto? | Retirar um alvo sonolento com debuff independente, verificar a reserva e acordá-lo após o retorno |
| A execução é reproduzível? | Repetir a mesma semente, ações e perfil em 1x, 2x e 4x. Conferir o mesmo resultado. Um teto técnico no simulador marca impasse, sem declarar vencedor |

### Casos de regressão

- Cinzeiro na retaguarda sem outros bônus parte do estágio +2. Soprino na vanguarda conserva a SPD sob paralisia.
- Provocar aceita dano em área e preparação ofensiva. Se o golpe não incluir o provocador, bloquear a escolha.
- Marécula com SP.DEF em −3 ainda pode usar Ressaca. O estágio permanece em −3.
- Conferir a ação do parceiro após troca e inversão. O parceiro que ainda não agiu mantém sua vez. A reserva que entrou não age antes da próxima rodada.
- Com 40 EVs, tentar novo treino deve preservar a duplicata. O treinamento nunca altera IVs.

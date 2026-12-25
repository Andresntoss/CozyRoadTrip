# Cozy Roadtrip — documento de continuidade

Nome provisório. Projeto independente em pré-produção. Até aqui discutimos design. Ainda não há uma versão jogável deste jogo.

## Como trabalhar juntos

Converse em português brasileiro, diretamente com André, sem agentes, tribunal ou personas até nova instrução. Explique discordâncias com exemplos de gameplay. Diferencie decisões do autor de propostas experimentais. Não herde código, regras ou roadmap de A Canção dos Sete. Godot 4.x e GDScript são a preferência de trabalho, a validar para a janela desktop.

## A experiência

Uma perua compacta dos anos 80 cruza um mundo pacífico onde a natureza retomou as ruínas de uma catástrofe antiga. O jogo ocupa uma faixa discreta acima da barra de tarefas, em uma janela sem bordas. O carro segue para a direita em vista lateral com parallax. Quem trabalha ou estuda pode passar horas sem responder a um evento.

A intimidade de uma viagem em Keep Driving, a ecologia fantástica de Nausicaä do Vale do Vento e o humor de Adventure Time são referências para arte original. Verde-musgo, cobre, lona, vidro, faróis âmbar, fungos gigantes e esporos dourados. O motorista aparece pela janela. Um companheiro viaja no banco do carona e outro no bagageiro do teto. Melhorias e lembranças mudam a aparência do próprio carro.

## Direções estabelecidas nas discussões

- O jogo combina exploração automática com uma camada ativa de coleção, preparação de equipes e duelos amistosos. O veículo nunca fica inutilizado por ausência.
- O próximo bioma é aleatório. Um mapa consumível relativamente raro permite programar uma região específica para a próxima transição. Evitar exploração indefinida de uma região favorita e sequências fixas obrigatórias.
- Todos os biomas oferecem materiais, encontros e criaturas raras. Mudar a incidência de espécies e os eventos temáticos. No Vale de Cobre predominam criaturas minerais. Na Floresta de Fungos pode haver chuva de esporos. Uma opção de implementação é sortear primeiro a raridade, depois a espécie com pesos regionais.
- O cronômetro de foco é opcional. Ao terminar, o motorista estaciona no acostamento. Sem bônus por ativá-lo. O ciclo de luz deve permitir que quem trabalha sempre no mesmo horário veja dia e noite.
- Venda manual. O jogador decide quando negociar. Preservar os agrados necessários ao recrutamento.
- Os encontros reservados precisam de um limite para evitar centenas de capturas após uma semana. A oportunidade já reservada deve aguardar sem pressionar o jogador.
- Criaturas têm variação individual de atributos, habilidade passiva, habilidades compartilhadas entre espécies e variação visual rara shiny. Afinidade pode liberar comportamentos. Os dois passageiros formam a dupla de batalha.
- Repetidos podem ser mantidos ou consumidos para uma de duas finalidades, evolução ou +1 em um atributo escolhido. Não há herança automática dos melhores IVs. A despedida pode ser representada por uma troca de experiências e retorno à natureza. Proteger favoritos e shinies contra perda acidental.
- Duelos 2x2 opcionais, sem vitória por relógio ou limite fixo de turnos. As caravanas se encontram, estacionam e se cumprimentam ao final. Inicialmente contra IA. Ghost Teams de amigos ficam para depois.

## Propostas pendentes de decisão

1. Economia e veículo. Comparar peças encontradas com atributos aleatórios, melhorias permanentes de oficina e um híbrido. Explorar venda gratuita nas cidades ou mercadores e drone sob demanda com taxa. Simular porta-malas cheio, possibilidade de substituir itens de menor valor e utilidade das fichas no longo prazo.
2. Durabilidade. A última conversa avaliou desgaste individual recuperável, integridade geral e manutenção opcional que concede bônus. A escolha continua aberta. Se houver desgaste, evitar destruição, interrupção da viagem e perda de vagas de inventário ou reservas.
3. Frequência de encontros, custo dos agrados, pesos regionais, duração dos trechos, limites de treinamento e evolução. Verificar quanto tempo uma duplicata rara realmente exige. Nenhuma taxa ou probabilidade foi validada.
4. Combate. Escolher entre autobattler e turnos clássicos com quatro habilidades equipadas, uma passiva e um item por criatura. Uma opção é delegar decisões à IA no mesmo motor de turnos. Resolver impasses de cura sem decidir a vitória por tempo.
5. Relógio e ausência. Quatro ciclos por dia repetem a mesma fase a cada 24 horas. Um ciclo de 5h30 é uma alternativa experimental. Definir o que acontece ao fechar o aplicativo. Acampamento com a viagem pausada foi sugerido.
6. Rádio e diário fotográfico como interface para reencontrar visitantes. Um mapa programado poderia ser poupado se o próximo sorteio já coincidisse com o destino desejado.

## Primeiro teste sugerido

Construir uma faixa lateral com perua, dois passageiros e três camadas de cenário. Testar por uma sessão de trabalho se a janela permanece discreta, se os passageiros são legíveis e se vale a pena olhar de volta. Depois testar coleta, venda e um encontro reservado. Adiar infraestrutura online.

## Mensagem para retomar a conversa

Vamos continuar o Cozy Roadtrip só nós dois. Comece pela decisão sobre peças encontradas, melhorias permanentes ou sistema híbrido. Compare as três alternativas com um exemplo de quatro horas de viagem sem interação e mostre em qual delas a durabilidade criaria uma escolha interessante. Ainda estamos discutindo o design.

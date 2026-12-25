# Game Design Document (GDD) — Ilha Zero

## 1. Resumo
**Gênero:** Battle Royale de tiro e sobrevivência.
**Plataforma inicial de desenvolvimento:** PC Windows. O jogo será projetado com visual leve e mobile-first, e Android será avaliado depois.
**Motor atual do protótipo:** Stride 4.4+, gratuito e de código aberto. O alvo inicial é Windows; Android será avaliado após validar o protótipo local.
**Câmera:** terceira pessoa como padrão de protótipo; avaliar primeira pessoa como opção futura.
**Partida-alvo:**  solo, com duração inicial de teste entre 10 e 20 minutos.

## 2. Fantasia do jogador
Entrar em uma ilha isolada, improvisar equipamento com o que encontrar, escolher quando lutar ou evitar confrontos e sobreviver enquanto uma zona perigosa reduz a área jogável.

## 3. Ciclo principal
1. Entrar na sala e iniciar a partida.
2. Saltar de uma aeronave sobre a ilha.
3. Vasculhar edifícios e pontos de interesse em busca de armas, munição, cura e proteção.
4. Decidir rotas e confrontos conforme a zona segura diminui.
5. Sobreviver até ser o último jogador ou equipe.

## 4. Sistemas do jogo
- Movimento: caminhar, correr, agachar, pular e mirar.
- Combate: disparo, recarga, troca de arma, dano e eliminação.
- Inventário: armas, munição, itens de cura e equipamentos defensivos.
- Loot: itens distribuídos em pontos de interesse com níveis de raridade.
- Zona: círculo seguro que diminui em fases, com aviso visual e sonoro.
- Partida: entrada, início, acompanhamento de sobreviventes e condição de vitória.

## 5. Categorias de itens
- Armas: curta, média e longa distância.
- Munição: tipos associados às armas implementadas.
- Cura: itens de recuperação gradual ou imediata.
- Proteção: capacete e colete com níveis simples no MVP.
- Utilidade: granadas de fumaça e ferramentas de mobilidade, para fases posteriores.

## 6. Modos planejados
- Solo: prioridade do primeiro protótipo.
- Duplas: após validar o fluxo de partida.
- Esquadrões: etapa posterior, com comunicação e balanceamento.

## 7. Progressão e monetização
Priorizar progressão cosmética: roupas, mochilas, gestos e visuais de armas. Não vender vantagens competitivas. Monetização não faz parte do MVP.

## 8. Direção de arte e desempenho
Direção escolhida: 3D leve e mobile-first. O visual deve ser atraente, com boa leitura de personagens e ambientes, mas leve o bastante para celulares de diferentes categorias. Usar materiais econômicos, texturas dimensionadas por plataforma, LODs, malhas simples, iluminação e sombras escaláveis, efeitos moderados, vegetação com densidade controlada e opções gráficas. Priorizar taxa de quadros estável, aquecimento e consumo de bateria. Evitar depender de recursos gráficos caros como requisito mínimo.

## 9. Escopo do MVP
- Uma área de mapa cinza (blockout) com 3 pontos de interesse, dimensionada para testes em celular.
- Um personagem jogável.
- Movimento básico e câmera.
- Uma arma funcional com tiro, recarga e dano.
- Itens de loot simples.
- Zona segura funcional.
- HUD mínimo adaptado a telas sensíveis ao toque, com botões configuráveis.
- Teste local com bots ou alvos antes de multiplayer.

## 10. Fora do MVP
Veículos, ranqueadas, clãs, passe de batalha, loja, grande variedade de armas, destruição avançada, voz e partidas com dezenas de jogadores. Esses recursos só entram após validar o núcleo do jogo.


## 11. Limites técnicos da primeira versão
O primeiro protótipo será offline e pequeno. Não usar assets pesados nem prometer multiplayer nesta etapa. O desempenho da GT 730 precisa ser medido na prática; manter resolução e efeitos modestos e ajustar a qualidade conforme os testes.
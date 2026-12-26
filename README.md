# Ilha Zero: Battle Royale

Projeto independente de Battle Royale de sobrevivência em uma ilha tropical isolada.

## Motor atual
- **Stride 4.4+**: motor escolhido para a nova etapa, gratuito e de código aberto.
- A pasta `Godot/` contém um protótipo antigo e separado, não é o projeto ativo.
- A migração para Stride começou pela documentação e por um script de preparação. O projeto ainda não foi criado nem testado no PC do usuário.

## Direção do jogo
- Plataforma de desenvolvimento inicial: PC Windows.
- Hardware de referência informado: Intel Core i5-3470, NVIDIA GT 730 4 GB DDR3, 16 GB RAM e SSD.
- Direção visual: 3D leve, com prioridade para leitura clara e desempenho. Android será avaliado depois que o protótipo estiver estável.
- Gênero: Battle Royale de sobrevivência em ilha tropical/pós-apocalíptica.

## Regiões do mapa
1. Porto Abandonado
2. Cidade Fantasma
3. Base Militar
4. Floresta Tropical
5. Vila dos Pescadores
6. Laboratório Secreto
7. Montanha Central
8. Aeroporto

## Personagem
**Soldado Zero**: personagem adulto com uniforme tático, colete, mochila, capacete com proteção facial, luvas e botas.

## Primeiro protótipo
- Cena 3D pequena e leve.
- Terreno simples, luz e câmera.
- Um trecho de floresta e construções de teste.
- Soldado Zero com movimentação básica.
- Depois: tiro, alvo, loot, HUD e zona segura.
- Multiplayer só depois de validar a experiência offline.

## Como começar
Consulte [docs/STRIDE_SETUP.md](docs/STRIDE_SETUP.md). O script `scripts/Setup-IlhaZero.ps1` prepara um projeto-base usando a Stride CLI, mas deve ser executado no computador do usuário. O assistente não tem acesso remoto ao Windows.

## Estado de validação
Nenhum projeto Stride foi compilado ou executado ainda. Não considerar recursos como implementados até serem abertos e testados no Game Studio.

## Documentação
- `docs/GDD.md`: visão e sistemas do jogo.
- `docs/MAPA.md`: regiões da ilha.
- `docs/PERSONAGEM.md`: Soldado Zero.
- `docs/ROADMAP.md`: etapas.
- `docs/STRIDE_SETUP.md`: instalação e criação do projeto Stride.
- `scripts/Setup-IlhaZero.ps1`: script opcional para preparar o projeto-base.
- `.claude/skills/otimizar-pc/`: skill do Claude Code para analisar e limpar o PC sem afetar os projetos.

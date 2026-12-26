---
name: otimizar-pc
description: Use quando o usuário pedir para analisar, limpar, otimizar ou acelerar o PC Windows, ou reclamar de PC lento, travando, RAM cheia, disco/SSD cheio, lixo eletrônico, arquivos temporários ou programas que não usa. Também quando o motor do jogo, a compilação ou o editor (Stride, Unreal, Godot, .NET) falhar por falta de espaço ou memória. Use when a Windows PC is slow, low on disk or RAM, or needs cleanup.
---

# Otimizar o PC

Analisa o PC, remove lixo e aponta o que não é usado, **sem atrapalhar projetos**. Regra central: analisar é livre; apagar, fechar, desativar ou desinstalar só depois que o usuário escolher os itens.

## Onde roda

Só no Windows do usuário. Em sessão na nuvem ou no Linux, o script mediria a máquina errada: diga isso e peça para o usuário abrir o Claude Code no PC, ou passe o comando para ele colar no PowerShell.

## Passo a passo

O script está em `scripts/Otimizar-PC.ps1`, na pasta desta skill. Rode a partir da pasta do projeto (ela fica protegida).

1. **Analisar** (não altera nada):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File <skill>\scripts\Otimizar-PC.ps1
   ```
   Outros projetos: `-Projetos "D:\Jogo2,E:\Site"`.
2. **Relatar** em português simples, nesta ordem: o que está deixando o PC lento; o que limpar e quanto libera; o que parece sem uso; o que fica como está e por quê.
3. **Simular** as categorias que fazem sentido: `-Categorias temp-usuario,relatorios-erro`.
4. **Perguntar** quais categorias apagar, citando nome e tamanho. Avise que não vai para a Lixeira.
5. **Apagar** só as aprovadas: o mesmo comando com `-Executar`.
6. **Conferir**: rode a análise de novo e mostre antes e depois, com o caminho do log.

Se o usuário já nomeou as categorias a apagar, a pergunta do passo 4 está respondida.

## Categorias

| Tipo | Categorias | Recomendação |
|---|---|---|
| seguro | `temp-usuario`, `temp-windows`, `relatorios-erro` | Sugira sempre. Só itens com mais de 7 dias |
| opcional | `cache-chrome`, `cache-edge`, `cache-firefox`, `cache-nuget`, `cache-npm`, `cache-pip` | Sugira só com pouco espaço: tudo será baixado de novo |
| definitivo | `lixeira` | Peça para o usuário olhar a Lixeira antes |

O script mantém o que é recente, está aberto, parece projeto ou contém atalho para outra pasta. Categoria `BLOQUEADA`: peça para o usuário fechar o programa, ou deixe para depois.

## O que melhora o desempenho

Apagar arquivos quase não acelera o PC, exceto com menos de 15% do SSD livre. Seja honesto sobre isso e priorize pelo que a análise mostrar:

| Sintoma | Ação |
|---|---|
| RAM ≥ 85% | Sugerir quais programas fechar (navegador, launchers). O usuário fecha, para não perder trabalho |
| Muita coisa iniciando com o Windows | Abrir `start ms-settings:startupapps` e dizer o que desligar |
| SSD < 15% livre | Categorias acima, depois `start ms-settings:storagesense` para restos do Windows Update |
| Ligado há 7 dias ou mais | Reiniciar quando o projeto estiver salvo |
| Plano de energia econômico | Oferecer o plano Equilibrado ou Alto desempenho |

## Programas sem uso

A lista é de **candidatos**: o Windows não registra todo uso, então "sem registro" não quer dizer "não usado". Pergunte programa por programa. Para cada um aprovado, use `winget uninstall --name "<nome exato>" --exact` ou `start ms-settings:appsfeatures`. Downloads antigos são arquivos pessoais: mostre a lista e deixe o usuário decidir.

## Durante um projeto

Com compilação, editor ou jogo rodando, faça só a análise e deixe a limpeza para uma pausa. Nunca encerre processos marcados `PROJETO`.

## Nunca faça

- Apagar por conta própria algo que o script manteve ou recusou, ou montar um `Remove-Item` para contornar isso.
- Limpar `bin`, `obj`, `.godot`, `Intermediate` ou `DerivedDataCache` de projetos, `%USERPROFILE%\.nuget\packages` ou a pasta do Stride: obriga a recompilar ou baixar tudo de novo. Se o usuário pedir, explique esse custo antes.
- Limpar cache de shaders (`D3DSCache`, `NVIDIA\DXCache`) ou `Prefetch`: deixa jogos e programas mais lentos até ser refeito.
- Usar limpador de registro, "liberador de RAM" ou script de debloat; desativar Defender, Windows Update ou arquivo de paginação.

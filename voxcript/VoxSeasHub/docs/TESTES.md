# Relatório de testes · 2.0.0

Execução local em 2 de dezembro de 2026, Windows, Python 3.14.7 e CLI oficial Luau 0.748. O arquivo de ferramentas utilizado foi conferido por SHA-256 na instalação.

```text
luau-windows.zip
072b06454fb0fa5c355a6aaae361a01c4d35d120a37d0fe4fd1a880a9ffebeab
```

## Compilação e distribuição

Os **36 arquivos Lua/Luau** passaram pelo compilador oficial. O teste reconstrói os produtos em memória, compara seus bytes, confere o manifesto e compara os scripts do XML com as fontes. A versão remota foi executada no simulador com `script=nil`. Os pontos de entrada modular e de LocalScript também foram executados. [Release das ferramentas](https://github.com/luau-lang/luau/releases/tag/0.748)

## Regressão do projeto anterior

Os 19 cenários existentes passaram após a evolução do projeto. Eles cobrem validação numérica, estado do diário, orçamentos, faixas de nível, perfil opcional, navegação, entradas de texto, filtros, inventário, treino, registros, teclado, toque, escala, minimização, tarefas, início duplicado, falhas de módulo, encerramento e reinício.

A navegação agora percorre as 19 abas. O caso ainda preserva a cobertura das dez abas originais. Em 60 ciclos entre três páginas, o simulador retornou ao mesmo número de instâncias e conexões. O valor de heap antes e depois da coleta aparece na saída anexada.

## Companion e banco de dados

Dez cenários adicionais passaram.

1. Verificação de IDs únicos, fontes e contagem das listas publicadas.
2. Busca com acentos, pesquisa literal, filtros combinados e ordenação.
3. Renderização das páginas de categoria e de todas as **195 fichas** pelos renderizadores reais, dentro do simulador.
4. Busca global com digitações sucessivas, cancelamento da espera anterior e preservação do campo de edição.
5. Favoritos, checklist, comparação e recuperação das preferências em nova instância.
6. Recuperação pelo slot anterior após gravação interrompida e rejeição de esquema incompatível.
7. Falha de gravação e tentativa reentrante de salvar.
8. Ausência de armazenamento e TweenService, seguida de fechamento pelo cabeçalho.
9. Preferências de acessibilidade e paginação.
10. Serviço de animação que lança erro, com continuidade da inicialização e da navegação.

## Responsividade

A função de layout foi verificada em **320×568, 390×844, 568×270, 1024×768 e 1920×1080**, com escalas de 80%, 100% e 125%. Os testes também acionam menu estreito, arraste por toque e sliders.

O motor gráfico do Roblox ainda precisa validar quebra de texto, fonte, teclado virtual, áreas seguras e aspecto visual. O simulador fornece dimensões e eventos controlados. As verificações de geometria estabelecem o comportamento matemático do layout.

## Persistência

Os testes usam cópias profundas de um adaptador de codec para que a recuperação não dependa de referências compartilhadas. A biblioteca de produção usa JSONEncode e JSONDecode do HttpService. Sua integração com o motor e as funções reais de arquivo do executor permanece pendente.

O teste confirma alternância de slots, conferência da gravação, recuperação de geração anterior, limites de conteúdo e falha controlada. Os arquivos persistentes não são executados como código.

## Escopo ainda pendente

Execução real no Roblox Studio, Roblox Player, Android, iOS, Xeno, Delta e Arceus X. Transformação pelo Luarmor, abertura do loader publicado e medição de FPS/memória em dispositivo real.

O projeto não declara compatibilidade certificada com esses ambientes. [Matriz detalhada](COMPATIBILIDADE.md)

## Reproduzir

```powershell
$env:PYTHONUTF8 = "1"
python tools/build.py
python tests/run.py --bin "C:\caminho\para\luau"
python tools/build.py --check --zip
```

O diagnóstico **controlled fault** na saída pertence ao teste intencional de recuperação da aba Combate. [Saída de execução](execucao.txt)

## Ensaio no Studio

Importe o modelo, desative temporariamente **Start** e coloque **tests/StudioSmoke.client.luau** em outro LocalScript de **StarterPlayerScripts**. Em Play, ele visita as abas, espera quadros, confere limites da janela, testa o perfil autorizado e encerra/reinicia. A aprovação aparece no Output como **Studio smoke PASS**.

Para a inspeção visual, desative esse teste e reative **Start**. Verifique todas as abas, pesquise **Mirror**, abra a fruta pelo nome, marque favorito e concluído, troque a orientação no emulador, altere escala e contraste, e role os detalhes até as fontes. Confirme que o teclado virtual deixa o campo acessível e que minimizar e fechar liberam o trabalho ativo.

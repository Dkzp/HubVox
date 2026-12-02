# Publicar o Vox Seas Ultimate Companion Hub

O arquivo para upload é **dist/VoxSeasHub.lua**. Ele contém o programa e o banco de dados consolidados. Seus imports são resolvidos pelo construtor, e a inicialização remota funciona sem um objeto `script`. O ambiente precisa fornecer Roblox Luau no cliente, PlayerGui, entrada e agendamento de tarefas.

## Publicação

1. Entre na sua conta pelo domínio **luarmor.net** e abra a área **Projects**.
2. Crie um projeto para o companion e envie **dist/VoxSeasHub.lua** como fonte do script.
3. Defina o acesso no painel. O modo FFA dispensa chave individual. Se optar por whitelist, a configuração de chaves pertence ao Luarmor.
4. Após processar o arquivo, use a ação **Loader** do projeto e copie o carregador fornecido.
5. Verifique se a URL copiada pertence ao seu script. Use o carregador gerado pelo serviço nas atualizações seguintes. [Manual oficial do Luarmor](https://docs.luarmor.net/luarmor-user-manual-and-f.a.q)

O endereço real depende do projeto publicado na sua conta. Esta entrega está preparada para upload e permanece sem um identificador de publicação. O endereço mencionado como exemplo na conversa pertence a um script que não foi associado a este projeto.

Se o painel fornecer uma URL v4, seu formato será o seguinte. **SEU_LOADER_ID** precisa ser substituído pelo identificador real fornecido pelo painel.

```lua
loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/SEU_LOADER_ID.lua"))()
```

Para gerar **dist/Loader.lua** usando a URL completa já obtida, execute o construtor auxiliar. Ele valida o domínio e o formato do endereço, mas a associação do ID à sua conta depende do painel.

```powershell
python tools/loader.py --url "COLE_A_URL_V4_DO_SEU_PROJETO"
```

## Atualizações

Edite **src**, atualize a versão em **Main.luau**, a data do banco em **Database.luau**, as fontes e o histórico. Reconstrua, execute os testes e envie o novo **VoxSeasHub.lua** para o mesmo script do projeto Luarmor. O manual informa que o loader permanece estável entre atualizações. [Manual oficial](https://docs.luarmor.net/luarmor-user-manual-and-f.a.q)

A linguagem da distribuição continua sendo **Luau**, apesar da extensão `.lua` usada no upload. A compilação real no Luarmor e sua matriz de ambientes dependem do serviço e ainda precisam ser verificadas. O payload local não contém credenciais, coletores de dados ou verificadores de licença. Os controles de acesso e a eventual associação de dispositivos descritos pelo Luarmor pertencem ao serviço de distribuição. [API e chaves do serviço](https://docs.luarmor.net/docs/luarmor-api-documentation)

## Inicialização e diagnóstico

Quando o payload inicia, a interface monta em PlayerGui e detecta funções opcionais de arquivo. Em dispositivos exclusivamente táteis, o botão flutuante abre o painel. Em execução repetida, a raiz existente evita duplicação. Ao fechar pelo **×**, pressione **?** para confirmar.

O cabeçalho mostra a versão **2.0.0**. A página **Ajustes** mostra armazenamento e capacidades de entrada. Uma função de arquivo presente pode falhar por permissão ou indisponibilidade. Nesse caso, o diário continua na memória e informa a falha.

A versão remota não depende de carregar outra biblioteca de interface ou de buscar dados do jogo pela rede.

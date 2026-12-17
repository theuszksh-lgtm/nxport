# NXPort

## O que é

Projeto experimental de desenvolvimento individual para estudar a execução e adaptação de software de Nintendo Switch no iOS, com prioridade para iPhone 15 (A16). A versão Alpha 0.1 é um overlay para iBuilderNX v0.2.1, não um conversor nativo de jogos funcional.

## Objetivo

Investigar a viabilidade técnica de ports para iOS e simplificar o fluxo de gerenciamento e instalação de IPAs autorizados.

## Escopo da Alpha 0.1

- Central de IPAs na aba Ajustes, importação local e compartilhamento com assinadores externos.
- Abertura de links HTTPS no SideStore.
- Exibição de GPU, RAM e versão do iOS.
- Motor e bundle ID upstream preservados; faça backup antes de instalar sobre iBuilderNX.

## Build experimental

No GitHub Actions, selecione **Build NXPort experimental IPA** e execute o workflow. O runner macOS usa dependências upstream. Caso a compilação seja bem-sucedida, baixe o artefato NXPort-0.1-experimental e assine e instale via SideStore.

## Limitações

O IPA ainda não foi comprovadamente compilado ou testado em aparelho. Não há assinador próprio, conversão nativa comprovada ou compatibilidade demonstrada com Mortal Kombat 1 ou Switch 2. Nenhuma credencial é coletada pelo painel.

## Base e uso responsável

- Base e licença upstream: https://github.com/Absenti/iBuilder/tree/v0.2.1
- Documentação SideStore: https://docs.sidestore.io/

Utilize exclusivamente arquivos autorizados. Nenhum jogo, firmware, certificado ou chave é incluído.

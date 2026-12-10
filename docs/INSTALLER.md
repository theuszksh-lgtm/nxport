# NXPort — instalador integrado (proposta 0.2)

Status: arquitetura aprovada; integração não implementada. O workflow 0.1 permanece intacto.

## Fluxo
1. Instalação inicial do NXPort por método de sideload existente.
2. Importação local de registro de pareamento gerado pelo iDevice Pair para o próprio aparelho. Em iOS 26.4–26.x, usar Remote Pairing em vez de Lockdown. Confirmar a versão real no aparelho.
3. Conexão local autorizada, com transporte e permissões exigidos pelo iOS; testar com IPA de demonstração de código próprio.
4. Autenticação Apple e 2FA pelo componente de assinatura revisado, seleção de equipe e provisionamento; exibir ao usuário quaisquer mudanças de certificados.
5. Exportar IPA com o motor iBuilderNX e assinar cada executável/framework com identidade e perfil válidos para o bundle ID e entitlements.
6. Instalar via serviço de instalação do aparelho, mostrar resultado real e estado de validade; permitir renovação enquanto as condições Apple forem satisfeitas.

## Componentes
- iBuilderNX: exportação e conversão de jogos existentes, licença MIT.
- SideInstaller by FrizzleM: referência para conexão de dispositivo, assinatura e instalação. https://github.com/FrizzleM/SideInstaller
- SideInstaller tem licença específica de uso pessoal/não comercial, exige atribuição e restringe redistribuição de releases oficiais. Manter aviso e licença ao incorporar código. Não reempacotar IPAs oficiais.
- Não misturar os dois projetos automaticamente: avaliar dependências Rust e conflitos de símbolos, frameworks, entitlements, transporte local e gerenciamento de memória. Fixar commits e dependências auditados.
- Interface em português com estados: pareamento ausente, conexão validada, autenticação, perfil, assinatura, instalação, falha.

## Segurança
Registro de pareamento é segredo do dispositivo. Não solicitar via chat, não incluir em Git, logs, telemetria ou IPA. Guardar localmente com proteção de dados e exclusão de backup ou Keychain; permitir remoção. Não registrar senha Apple, tokens, códigos 2FA ou chaves privadas. Não revogar certificado sem confirmação explícita. Não usar servidores de assinatura desconhecidos. Sem contornar restrições de assinatura ou de quantidade de apps do iOS.

## Critérios de aceitação
- Testes do parser de registros com fixtures sintéticas (sem segredos).
- Conexão confirmada em iPhone 15 com versão iOS real.
- Instalação de IPA de teste assinado com conta do próprio usuário.
- Erros claros para pareamento inválido, perfil expirado, falta de espaço e assinatura incompatível.
- Teste de renovação e cancelamento.
- Só então testar jogo autorizado, começando por um título simples e depois MK1.

Referências:
https://github.com/FrizzleM/SideInstaller/blob/main/LICENSE.md
https://github.com/FrizzleM/SideInstaller/blob/main/ios-app/PairingView.swift
https://github.com/Absenti/iBuilder/blob/v0.2.1/docs/EXPORT-LIVECONTAINER.md

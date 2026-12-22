# Controle de Rotas e abastecimento

App Android para motoristas controlarem rotas, abastecimentos e o saldo de adiantamento, com login obrigatório e sincronização em nuvem: o mesmo login funciona em vários dispositivos e os registros aparecem em todos eles.

## O que o app faz

- **Login obrigatório** — sem entrar com e-mail e senha, nada do app fica acessível. Com a sessão salva, entra direto; o botão Sair volta para a tela de login.
- **Rotas** — origem, destino, odômetro inicial e final com km calculado automaticamente e motivo da rota: Suporte Técnico, Manutenção, Entrega, Vistoria ou Outro. Foto do odômetro como comprovante.
- **Abastecimentos** — litros, preço por litro e total calculado, com foto do cupom.
- **Dashboard** — km rodados, combustível, gasto, consumo médio e saldo do adiantamento, com alerta quando o gasto passa do adiantamento.
- **Fechamento mensal** — totais do mês por motivo, pronto para conferir e compartilhar.
- **WhatsApp** — mensagem do dia montada automaticamente (completa, só rotas ou resumo) para enviar ao destino salvo.
- **Exportar e importar** — backup em CSV e JSON, sem duplicar registros na importação.
- **Sincronização** — os dados ficam na nuvem, protegidos por usuário: cada conta só enxerga os próprios registros.

## Tecnologias

- HTML, CSS e JavaScript em um único arquivo (`index.html`), com visual roxo inspirado em apps financeiros modernos.
- [Supabase](https://supabase.com): Auth para login, Postgres para os dados, Row Level Security (RLS) para isolar cada usuário e Storage privado para as fotos.
- Android nativo mínimo em Java com WebView em tela cheia (`android/`), com JavaScript e armazenamento local ligados para a sessão persistir, seletor de arquivos para as fotos e links externos (WhatsApp, telefone, e-mail) abrindo fora do app. Android 7.0 ou superior.

## Como rodar com o seu próprio projeto

Este repositório **não** contém nenhuma chave real: os campos de configuração são placeholders que você preenche com o seu projeto.

1. Crie um projeto gratuito no [Supabase](https://supabase.com).
2. No painel do projeto, abra o **SQL Editor**, cole o conteúdo de [`supabase/schema.sql`](supabase/schema.sql) e clique em **Run**. Isso cria as tabelas `rotas`, `abastecimentos` e `configuracoes`, as travas de segurança por usuário (RLS) e o bucket privado `fotos`.
3. Em **Settings > API**, copie a **Project URL** e a chave **publicável** (anon/publishable) do seu projeto. Nunca use a chave secreta (`service_role`) no app.
4. No `index.html`, substitua os placeholders no início do script:
   - `https://SEU-PROJETO.supabase.co` pela sua Project URL;
   - `SUA_CHAVE_PUBLICAVEL` pela sua chave publicável.
5. Abra o `index.html` no navegador ou hospede o arquivo em qualquer hospedagem estática gratuita. Crie sua conta na tela de login, confirme o e-mail e comece a lançar rotas.

### Gerando o APK Android

A pasta `android/` traz o código-fonte do app WebView. Para compilar:

1. Copie o `index.html` já configurado para `android/assets/index.html`.
2. Gere o ícone do app com o script [`tools/gerar-icone.py`](tools/gerar-icone.py) (requer Python com Pillow): ele desenha uma rota branca sobre fundo roxo nas cinco densidades em `android/res/mipmap-*/ic_launcher.png`. Se preferir, substitua os PNGs gerados pela sua própria arte mantendo os mesmos nomes e tamanhos (48, 72, 96, 144 e 192 px).
3. Compile com o Android SDK (aapt2, javac, d8, zipalign e apksigner) ou importe a estrutura em um projeto Android Studio, assinando com a **sua** chave. Guarde a chave de assinatura fora do repositório: ela nunca deve ser commitada (o `.gitignore` já bloqueia `*.keystore` e `*.apk`).

## Segurança

- A chave publicável do Supabase é pública por desenho; quem protege os dados é o login somado às políticas de RLS, que restringem cada usuário aos próprios registros.
- O bucket de fotos é privado e cada usuário só acessa a própria pasta.
- A confirmação de e-mail para contas novas deve ficar ativada nas configurações de autenticação do Supabase.
- Nunca publique a chave secreta (`service_role`), senhas ou a chave de assinatura do APK.

## Estrutura do repositório

```text
index.html                  App completo em um arquivo (configure os placeholders)
supabase/schema.sql         Tabelas, RLS e bucket de fotos
android/AndroidManifest.xml Manifesto do app Android
android/src/.../MainActivity.java  WebView em tela cheia
tools/gerar-icone.py        Gera o ícone do app nas cinco densidades
```

---

Desenvolvido por [@pedrohenrique739](https://www.instagram.com/pedrohenrique739/)

# CAMEL Limpeza Solar · como publicar

App de orçamento de limpeza de placas solares da CAMEL Engenharia. Funciona no navegador e pode ser instalado na tela inicial do celular. Os dados ficam no Supabase da CAMEL, com login por e-mail e senha.

## 1 e 2. Base de dados — já feito
As tabelas `limpeza_orcamentos`, `limpeza_config` e `limpeza_gestores` já foram criadas no Supabase da CAMEL, com as regras de segurança, e o `config.js` já está preenchido. Ewerton está cadastrado como gestor.

## 3. Publicar no GitHub Pages
1. No repositório `camel-erp`, envie esta pasta inteira como `limpeza-solar/` (Add file > Upload files).
2. O app fica em `https://ewertonsilvaizidoro.github.io/camel-erp/limpeza-solar/` (o endereço exato aparece em Settings > Pages).
3. No Supabase: **Authentication > URL Configuration**, adicione esse endereço em **Redirect URLs** (necessário para "Esqueci minha senha").

## 4. Cadastrar vendedores
1. Supabase: **Authentication > Users > Add user > Create new user** (e-mail e senha, marque "Auto confirm").
2. Envie ao vendedor o link do app, o e-mail e a senha. No primeiro acesso ele pode trocar a senha por "Esqueci minha senha".
3. Para mais gestores (podem alterar preços): `insert into public.limpeza_gestores (user_id) select id from auth.users where email = 'email@camel...';`

## 5. Instalar no celular
- **Android (Chrome):** abrir o link > menu ⋮ > **Instalar app** / Adicionar à tela inicial.
- **iPhone (Safari):** abrir o link > botão Compartilhar > **Adicionar à Tela de Início**.

## Arquivos
| Arquivo | Para quê |
| --- | --- |
| index.html | O aplicativo |
| config.js | Endereço e chave pública do Supabase |
| supabase-schema.sql | Tabelas e regras de segurança |
| manifest.webmanifest, sw.js, icons/ | Instalação no celular e abertura rápida |
| manual-camel-limpeza-solar.pdf | Manual da campanha (aba Manual do app) |

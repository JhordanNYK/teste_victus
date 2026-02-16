# Victus App - Plataforma Clínica 🏆

Aplicação mobile desenvolvida em **Flutter** para o Frontend e **PHP (MVC) + MySQL** para o Backend REST API. O projeto cumpre rigorosamente os estilos definidos no Figma e garante funcionalidades dinâmicas e persistência de dados em tempo real.

## 📱 Funcionalidades Principais
* **Autenticação:** Login (com JWT simulado), Registo de novas contas e Recuperação de Senha.
* **Dashboard Dinâmica:** Listagem de eventos futuros com integração de links de reunião (ex: Zoom/Teams).
* **Biblioteca de Vídeos:** Organizada por Playlists de forma dinâmica.
* **Player Inteligente (Regra de Ouro):** Guarda o progresso exato do vídeo a cada 5 segundos na Base de Dados. Permite retomar de onde parou.
* **Interações:** Marcação de Favoritos e Concluídos com reflexo visual e sincronização via API.
* **Perfil de Utilizador:** Edição de dados pessoais e fotografia de perfil.

## 📂 Estrutura do Repositório
* `/app` - Código fonte da aplicação mobile (Flutter).
* `/api` - Backend (PHP) com arquitetura MVC simulada nas rotas.
* `/api/db/schema.sql` - Script completo para gerar a base de dados e dados iniciais (Seeds).
* `/api/.htaccess` - Regras de reescrita para endpoints REST limpos.

## 🛠️ Instruções de Setup

### 1. Backend (PHP & MySQL)
1. Certifique-se de ter um servidor local a correr (ex: XAMPP, MAMP ou Docker).
2. Clone o repositório e coloque a pasta `/api` no seu diretório público (ex: `htdocs` ou `www`).
3. Abra o seu Gestor de Base de Dados (ex: phpMyAdmin) e execute o ficheiro `/api/db/schema.sql`.
4. Edite o ficheiro `/api/config/Database.php` com as suas credenciais locais (User e Password do MySQL).

### 2. Frontend (Flutter)
1. Navegue até à pasta `/app` no terminal.
2. Execute `flutter pub get` para instalar as dependências.
3. No ficheiro `lib/core/api_constants.dart`, altere a variável `baseUrl` para o endereço do seu servidor local (ex: `http://127.0.0.1/api` ou `http://10.0.2.2/api` se usar Emulador Android).
4. Execute o projeto com `flutter run`. (Para Flutter Web local, usar: `flutter run -d chrome --web-browser-flag "--disable-web-security"`).

## 🔑 Credenciais de Teste (Pre-configuradas no Seed)
* **E-mail:** teste@victus.com
* **Password:** 123456
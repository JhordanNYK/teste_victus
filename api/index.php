<?php
/**
 * VICTUS APP - BACK-END MASTER DEFINITIVO
 * Contém: Login, Registo, Perfil, Dashboard, Biblioteca Completa e Interações de Vídeo.
 */

// Esconde erros HTML que quebram a leitura do JSON no Flutter
error_reporting(0);
ob_start();

// Cabeçalhos de Segurança (Bypass de CORS absoluto)
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");

// Resposta 200 OK imediata para pre-flights do Flutter Web
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Ligação à Base de Dados
require_once 'config/Database.php';
try {
    $db = (new Database())->getConnection();
} catch (Exception $e) {
    echo json_encode(["status" => "error", "message" => "Erro na base de dados."]);
    exit;
}

// Roteamento Simples (Lê a palavra a seguir a /api/)
$url = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$route = str_replace('/teste_victus/api/', '', $url);
$parts = explode('/', trim($route, '/'));
$resource = $parts[0] ?? '';
$input_data = json_decode(file_get_contents("php://input"));

switch ($resource) {

    // --- AUTENTICAÇÃO: LOGIN ---
    case 'login':
        $email = $input_data->email ?? '';
        $password = $input_data->password ?? '';

        $stmt = $db->prepare("SELECT * FROM users WHERE email = ? AND password = ?");
        $stmt->execute([$email, $password]);
        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($user) {
            echo json_encode(["status" => "success", "token" => "victus_master_token", "user" => $user]);
        } else {
            http_response_code(401);
            echo json_encode(["status" => "error", "message" => "Credenciais incorretas."]);
        }
        break;

    // --- AUTENTICAÇÃO: REGISTO ---
    case 'register':
        $nome = $input_data->nome ?? '';
        $email = $input_data->email ?? '';
        $password = $input_data->password ?? '';

        // 1. Verifica se o E-mail já existe na Base de Dados
        $check = $db->prepare("SELECT id FROM users WHERE email = ?");
        $check->execute([$email]);
        if ($check->fetch()) {
            http_response_code(400);
            echo json_encode(["status" => "error", "message" => "Este e-mail já está registado!"]);
            exit;
        }

        // 2. Insere o novo utilizador
        $stmt = $db->prepare("INSERT INTO users (nome, email, password) VALUES (?, ?, ?)");
        if ($stmt->execute([$nome, $email, $password])) {
            echo json_encode(["status" => "success"]);
        } else {
            http_response_code(500);
            echo json_encode(["status" => "error", "message" => "Erro ao guardar na base de dados."]);
        }
        break;

    // --- GESTÃO DE PERFIL (NOVO) ---
    case 'perfil':
        $user_id = 1; // Usamos o ID 1 como o teu utilizador mestre de testes

        if ($_SERVER['REQUEST_METHOD'] == 'PUT') {
            // Guardar os dados novos
            $nome = $input_data->nome ?? '';
            $telefone = $input_data->telefone ?? '';
            $data_nascimento = $input_data->data_nascimento ?? '';
            $foto_url = $input_data->foto_url ?? '';

            $stmt = $db->prepare("UPDATE users SET nome = ?, telefone = ?, data_nascimento = ?, foto_url = ? WHERE id = ?");
            $stmt->execute([$nome, $telefone, $data_nascimento, $foto_url, $user_id]);
            echo json_encode(["status" => "success"]);
        } else {
            // Ler os dados para mostrar no ecrã
            $stmt = $db->prepare("SELECT nome, email, telefone, data_nascimento, foto_url FROM users WHERE id = ?");
            $stmt->execute([$user_id]);
            echo json_encode(["status" => "success", "user" => $stmt->fetch(PDO::FETCH_ASSOC)]);
        }
        break;

    // --- DASHBOARD (EVENTOS) ---
    case 'dashboard':
        if ($_SERVER['REQUEST_METHOD'] == 'PUT') {
            // Atualizar o Link da Meeting
            $stmt = $db->prepare("UPDATE eventos SET titulo = ?, link_meeting = ? WHERE id = ?");
            $stmt->execute([$input_data->titulo, $input_data->link_meeting, $input_data->id]);
            echo json_encode(["status" => "success"]);
        } else {
            // Buscar os eventos
            $res = $db->query("SELECT *, DATE_FORMAT(data_hora, '%H:%i') as hora, DATE_FORMAT(data_hora, '%Y-%m-%d %H:%i:%s') as data_iso FROM eventos ORDER BY data_hora ASC");
            echo json_encode(["status" => "success", "eventos" => $res->fetchAll(PDO::FETCH_ASSOC)]);
        }
        break;

    // --- BIBLIOTECA (PLAYLISTS E VÍDEOS) ---
    case 'biblioteca':
        $filtro = $_GET['filtro'] ?? 'todos';
        $user_id = 1; // ID Fixo de teste

        if ($filtro == 'favoritos') {
            // Rota especial para alimentar o carrossel de Favoritos da Dashboard
            $query = "SELECT v.*, COALESCE(i.favorito, 0) as favorito FROM videos v LEFT JOIN interacoes_video i ON v.id = i.video_id WHERE i.user_id = $user_id AND i.favorito = 1";
            echo json_encode(["status" => "success", "favoritos" => $db->query($query)->fetchAll(PDO::FETCH_ASSOC)]);
        } else {
            // Busca Playlists e encaixa os vídeos e o progresso lá dentro
            $playlists = $db->query("SELECT * FROM playlists ORDER BY ordem ASC")->fetchAll(PDO::FETCH_ASSOC);
            foreach ($playlists as &$pl) {
                $pid = $pl['id'];
                $sql = "SELECT v.*, 
                        COALESCE(i.favorito, 0) as favorito, 
                        COALESCE(i.concluido, 0) as concluido, 
                        COALESCE(i.progresso_segundos, 0) as progresso_segundos 
                        FROM videos v 
                        LEFT JOIN interacoes_video i ON v.id = i.video_id AND i.user_id = $user_id 
                        WHERE v.playlist_id = $pid";
                $pl['videos'] = $db->query($sql)->fetchAll(PDO::FETCH_ASSOC);
            }
            echo json_encode(["status" => "success", "playlists" => $playlists]);
        }
        break;

    // --- INTERAÇÕES DO VÍDEO (PROGRESSO, FAVORITOS E CONCLUÍDOS) ---
    case 'interacao':
        $video_id = $input_data->video_id;
        $tipo = $input_data->tipo; // Pode ser 'favorito', 'concluido' ou 'progresso_segundos'
        $valor = $input_data->valor;
        $user_id = 1; // ID Fixo de teste

        // Verifica se o utilizador já interagiu com este vídeo antes
        $check = $db->query("SELECT id FROM interacoes_video WHERE user_id = $user_id AND video_id = $video_id")->fetch();

        if ($check) {
            // Já existe interação, apenas atualiza a coluna específica
            $db->query("UPDATE interacoes_video SET $tipo = $valor WHERE user_id = $user_id AND video_id = $video_id");
        } else {
            // Primeira vez a interagir (ver vídeo ou favoritar), cria a linha na BD
            $db->query("INSERT INTO interacoes_video (user_id, video_id, $tipo) VALUES ($user_id, $video_id, $valor)");
        }
        echo json_encode(["status" => "success"]);
        break;

    default:
        http_response_code(404);
        echo json_encode(["status" => "error", "message" => "Rota não encontrada. Verifica o endereço no Flutter."]);
        break;
}
?>
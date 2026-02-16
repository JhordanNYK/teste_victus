<?php
// Configurações de erro para diagnóstico
ini_set('display_errors', 1);
error_reporting(E_ALL);

// Cabeçalhos para permissão do Flutter (CORS)
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

// Responde ao navegador em caso de teste de conexão (OPTIONS)
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit;
}

$host = "localhost";
$db_name = "app_teste_php";
$username = "root";
$password = "";

try {
    // Conexão com o banco
    $conn = new PDO("mysql:host=$host;dbname=$db_name;charset=utf8", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // Lê o JSON enviado pelo Flutter
    $json = file_get_contents("php://input");
    $data = json_decode($json);

    // Verifica se os campos obrigatórios chegaram
    if (!empty($data->titulo) && !empty($data->url_thumbnail) && !empty($data->url_video)) {

        // Prepara o SQL com a nova coluna url_video
        $stmt = $conn->prepare("INSERT INTO videos (titulo, descricao, url_thumbnail, url_video) VALUES (?, ?, ?, ?)");

        // Executa passando os 4 valores
        $stmt->execute([
            $data->titulo,
            $data->descricao,
            $data->url_thumbnail,
            $data->url_video
        ]);

        echo json_encode(["status" => "success", "message" => "Vídeo cadastrado com sucesso!"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Título, Capa e Link do Vídeo são obrigatórios."]);
    }

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => "Erro no banco: " . $e->getMessage()]);
}
?>
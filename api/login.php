<?php
ob_start();
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit;
}

// 1. Conexão (Ajustado para utf8mb4 para matar o "bug das letras")
$host = "localhost";
$db_name = "app_teste_php";
$username = "root";
$password = "";

try {
    $conn = new PDO("mysql:host=$host;dbname=$db_name;charset=utf8mb4", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => "Erro na conexão: " . $e->getMessage()]);
    exit;
}

$data = json_decode(file_get_contents("php://input"));
$emailInput = isset($data->email) ? trim($data->email) : '';
$passInput = isset($data->password) ? $data->password : '';

if (!empty($emailInput) && !empty($passInput)) {
    $stmt = $conn->prepare("SELECT nome, email, password FROM users WHERE email = :email LIMIT 1");
    $stmt->bindParam(':email', $emailInput);
    $stmt->execute();
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    ob_clean();

    if (!$user) {
        echo json_encode(["status" => "error", "message" => "Utilizador não encontrado no banco: " . $emailInput]);
    } else {
        // 3. Verifica a senha (Ajustado para aceitar texto simples em teste)
        if ($passInput === $user['password'] || password_verify($passInput, $user['password'])) {
            echo json_encode([
                "status" => "success",
                "message" => "Sucesso",
                "user" => ["nome" => $user['nome']]
            ]);
        } else {
            echo json_encode(["status" => "error", "message" => "Senha incorreta para " . $emailInput]);
        }
    }
} else {
    ob_clean();
    echo json_encode(["status" => "error", "message" => "Campos vazios recebidos pelo PHP"]);
}
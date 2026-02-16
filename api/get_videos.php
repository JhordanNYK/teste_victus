<?php
// Configurações para permitir que o Flutter leia os dados
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

$host = "localhost";
$db_name = "app_teste_php";
$username = "root";
$password = "";

try {
    $conn = new PDO("mysql:host=$host;dbname=$db_name;charset=utf8", $username, $password);

    // Busca todos os vídeos, ordenados do mais recente para o mais antigo
    $stmt = $conn->prepare("SELECT id, titulo, descricao, url_thumbnail FROM videos ORDER BY id ASC");
    $stmt->execute();

    // Pega todos os resultados e transforma em um array
    $videos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Envia para o Flutter em formato JSON (a língua que ele entende)
    echo json_encode([
        "status" => "success",
        "dados" => $videos
    ]);

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => "Erro no banco de dados"]);
}
?>
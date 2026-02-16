<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit;
}

$conn = new PDO("mysql:host=localhost;dbname=app_teste_php;charset=utf8", "root", "");

$json = file_get_contents("php://input");
$data = json_decode($json);

if (isset($data->id)) {
    $stmt = $conn->prepare("DELETE FROM videos WHERE id = ?");
    $stmt->execute([$data->id]);
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error", "message" => "ID faltando"]);
}
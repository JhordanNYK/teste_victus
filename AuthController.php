<?php
// Caminho sugerido: api/controllers/AuthController.php

class AuthController
{
    private $db;
    // Em um projeto real, essa chave deve vir de um arquivo .env
    private $secret_key = "CHAVE_SECRETA_DESAFIO_PHP_FLUTTER";

    public function __construct($dbConnection)
    {
        $this->db = $dbConnection;
    }

    public function login()
    {
        // Recebe os dados enviados pelo Flutter no corpo da requisiзгo (JSON)
        $data = json_decode(file_get_contents("php://input"));

        // Validaзгo bбsica de entrada
        if (empty($data->email) || empty($data->password)) {
            http_response_code(400); // Bad Request
            echo json_encode(["message" => "E-mail e senha sгo obrigatуrios."]);
            return;
        }

        // Busca o usuбrio no banco de dados usando PDO para evitar SQL Injection
        $query = "SELECT id, nome, email, password, foto_perfil FROM users WHERE email = :email LIMIT 1";
        $stmt = $this->db->prepare($query);
        $stmt->bindParam(':email', $data->email);
        $stmt->execute();

        if ($stmt->rowCount() > 0) {
            $user = $stmt->fetch(PDO::FETCH_ASSOC);

            // Verifica a senha (a senha no banco DEVE ter sido salva com password_hash())
            if (password_verify($data->password, $user['password'])) {

                // Gera o Token JWT
                $token = $this->generateJWT($user['id'], $user['email']);

                http_response_code(200); // OK
                echo json_encode([
                    "message" => "Login realizado com sucesso.",
                    "token" => $token,
                    "user" => [
                        "id" => $user['id'],
                        "nome" => $user['nome'],
                        "email" => $user['email'],
                        "foto_perfil" => $user['foto_perfil']
                    ]
                ]);
            } else {
                http_response_code(401); // Unauthorized
                echo json_encode(["message" => "Credenciais invбlidas."]);
            }
        } else {
            http_response_code(401);
            echo json_encode(["message" => "Credenciais invбlidas."]);
        }
    }

    /**
     * Funзгo nativa para gerar o JWT sem precisar do Composer (Firebase/PHP-JWT)
     * Уtimo para demonstrar conhecimento avanзado no teste.
     */
    private function generateJWT($id, $email)
    {
        // 1. Header
        $header = json_encode(['typ' => 'JWT', 'alg' => 'HS256']);

        // 2. Payload (Dados do usuбrio e expiraзгo)
        $payload = json_encode([
            'user_id' => $id,
            'email' => $email,
            'iat' => time(), // Data de criaзгo (Issued At)
            'exp' => time() + (60 * 60 * 24) // Expira em 24 horas
        ]);

        // Codifica para Base64Url
        $base64UrlHeader = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($header));
        $base64UrlPayload = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($payload));

        // 3. Signature (Assinatura)
        $signature = hash_hmac('sha256', $base64UrlHeader . "." . $base64UrlPayload, $this->secret_key, true);
        $base64UrlSignature = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($signature));

        // Retorna o token completo
        return $base64UrlHeader . "." . $base64UrlPayload . "." . $base64UrlSignature;
    }
}
?>
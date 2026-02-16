<?php
class AuthController
{
    private $db;

    public function __construct($db)
    {
        $this->db = $db;
    }

    public function login($data)
    {
        $email = $data->email ?? '';
        $password = $data->password ?? '';

        // Procura o utilizador na Base de Dados
        $stmt = $this->db->prepare("SELECT id, nome, email, foto_url FROM users WHERE email = ? AND password = ?");
        $stmt->execute([$email, $password]);
        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($user) {
            // LOGIN COM SUCESSO: Retorna o Token e os Dados
            echo json_encode([
                "status" => "success",
                "token" => "victus_token_master_123", // Token simulado para JWT
                "user" => $user
            ]);
        } else {
            // ERRO DE LOGIN
            http_response_code(401);
            echo json_encode([
                "status" => "error",
                "message" => "E-mail ou Palavra-passe incorretos."
            ]);
        }
    }

    // Estrutura preparada para os próximos passos do teu Checklist
    public function register($data)
    {
        // Lógica de criar conta aqui
    }

    public function recover($data)
    {
        // Lógica de recuperar senha aqui
    }
}
?>
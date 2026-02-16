<?php
class ProfileController
{
    private $db;

    public function __construct($db)
    {
        $this->db = $db;
    }

    public function updateProfile($user_id)
    {
        // 1. Atualizar Dados de Texto
        $nome = $_POST['nome'] ?? '';
        if (!empty($nome)) {
            $stmt = $this->db->prepare("UPDATE users SET nome = ? WHERE id = ?");
            $stmt->execute([$nome, $user_id]);
        }

        // 2. Processar Upload de Foto (Multipart/Form-Data)
        if (isset($_FILES['foto'])) {
            $extensao = pathinfo($_FILES['foto']['name'], PATHINFO_EXTENSION);
            $novo_nome = "user_" . $user_id . "_" . time() . "." . $extensao;
            $destino = "../uploads/" . $novo_nome;

            if (move_uploaded_file($_FILES['foto']['tmp_name'], $destino)) {
                $url_foto = "http://localhost/teste_victus/api/uploads/" . $novo_nome;
                $stmt = $this->db->prepare("UPDATE users SET foto_url = ? WHERE id = ?");
                $stmt->execute([$url_foto, $user_id]);
            }
        }

        echo json_encode(["status" => "success", "message" => "Perfil atualizado!"]);
    }
}
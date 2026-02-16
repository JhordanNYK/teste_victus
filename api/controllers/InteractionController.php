<?php
class InteractionController {
    private $db;

    public function __construct($db) {
        $this->db = $db;
    }

    // Garante que a linha existe na base de dados antes de atualizar
    private function initInteraction($user_id, $video_id) {
        $stmt = $this->db->prepare("SELECT id FROM interacoes_video WHERE user_id = ? AND video_id = ?");
        $stmt->execute([$user_id, $video_id]);
        if ($stmt->rowCount() == 0) {
            $insert = $this->db->prepare("INSERT INTO interacoes_video (user_id, video_id, favorito, concluido, progresso_segundos) VALUES (?, ?, 0, 0, 0)");
            $insert->execute([$user_id, $video_id]);
        }
    }

    public function toggleFavorite($data) {
        $user_id = $data->user_id ?? 1; // Usando 1 (Victus Teste) por defeito
        $video_id = $data->video_id ?? 0;
        
        $this->initInteraction($user_id, $video_id);
        $stmt = $this->db->prepare("UPDATE interacoes_video SET favorito = NOT favorito WHERE user_id = ? AND video_id = ?");
        if ($stmt->execute([$user_id, $video_id])) {
            echo json_encode(["status" => "success", "message" => "Favorito atualizado."]);
        }
    }

    public function toggleCompleted($data) {
        $user_id = $data->user_id ?? 1;
        $video_id = $data->video_id ?? 0;
        
        $this->initInteraction($user_id, $video_id);
        $stmt = $this->db->prepare("UPDATE interacoes_video SET concluido = NOT concluido WHERE user_id = ? AND video_id = ?");
        if ($stmt->execute([$user_id, $video_id])) {
            echo json_encode(["status" => "success", "message" => "Estado de conclusão atualizado."]);
        }
    }

    public function syncProgress($data) {
        $user_id = $data->user_id ?? 1;
        $video_id = $data->video_id ?? 0;
        $progresso = $data->progresso ?? 0;
        
        $this->initInteraction($user_id, $video_id);
        $stmt = $this->db->prepare("UPDATE interacoes_video SET progresso_segundos = ? WHERE user_id = ? AND video_id = ?");
        $stmt->execute([$progresso, $user_id, $video_id]);
        echo json_encode(["status" => "success"]); // Retorno silencioso para não travar a app
    }
}
?>

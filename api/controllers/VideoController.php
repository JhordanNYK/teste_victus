<?php
// api/controllers/VideoController.php

class VideoController
{
    private $db;

    public function __construct($dbConnection)
    {
        $this->db = $dbConnection;
    }

    // ==========================================================
    // 1. CARREGAR BIBLIOTECA (Agrupada por Playlists)
    // ==========================================================
    public function getLibrary($userId)
    {
        try {
            // O LEFT JOIN garante que traga TODOS os vídeos, mesmo que o 
            // usuário ainda não tenha nenhum registro de progresso neles.
            $query = "
                SELECT 
                    p.id as playlist_id, p.nome as playlist_nome,
                    v.id as video_id, v.titulo, v.descricao, v.url_video, v.duracao_segundos, v.imagem_thumb,
                    IFNULL(uvp.tempo_atual_segundos, 0) as tempo_atual_segundos,
                    IFNULL(uvp.is_favorito, 0) as is_favorito,
                    IFNULL(uvp.is_concluido, 0) as is_concluido
                FROM playlists p
                JOIN videos v ON p.id = v.playlist_id
                LEFT JOIN user_video_progress uvp 
                       ON v.id = uvp.video_id AND uvp.user_id = :user_id
                ORDER BY p.id, v.id
            ";

            $stmt = $this->db->prepare($query);
            $stmt->bindParam(':user_id', $userId);
            $stmt->execute();

            $resultados = $stmt->fetchAll(PDO::FETCH_ASSOC);

            // Formata os dados para o Flutter entender facilmente
            $biblioteca = [];
            foreach ($resultados as $row) {
                $playlistId = $row['playlist_id'];

                if (!isset($biblioteca[$playlistId])) {
                    $biblioteca[$playlistId] = [
                        "id" => $playlistId,
                        "nome" => $row['playlist_nome'],
                        "videos" => []
                    ];
                }

                $biblioteca[$playlistId]["videos"][] = [
                    "id" => $row['video_id'],
                    "titulo" => $row['titulo'],
                    "descricao" => $row['descricao'],
                    "url_video" => $row['url_video'],
                    "duracao_segundos" => $row['duracao_segundos'],
                    "imagem_thumb" => $row['imagem_thumb'],
                    "estado_usuario" => [
                        "tempo_atual_segundos" => (int) $row['tempo_atual_segundos'],
                        "is_favorito" => (bool) $row['is_favorito'],
                        "is_concluido" => (bool) $row['is_concluido']
                    ]
                ];
            }

            http_response_code(200);
            echo json_encode(array_values($biblioteca));

        } catch (PDOException $e) {
            http_response_code(500);
            echo json_encode(["message" => "Erro na biblioteca: " . $e->getMessage()]);
        }
    }

    // ==========================================================
    // 2. ATUALIZAR PROGRESSO (Sincronização em tempo real)
    // ==========================================================
    public function updateProgress($userId)
    {
        $data = json_decode(file_get_contents("php://input"));

        if (!isset($data->video_id) || !isset($data->tempo_atual_segundos)) {
            http_response_code(400);
            echo json_encode(["message" => "Dados incompletos."]);
            return;
        }

        // INSERT ... ON DUPLICATE KEY UPDATE (Upsert)
        // Se o registro não existe, ele cria. Se já existe, apenas atualiza o tempo.
        $query = "
            INSERT INTO user_video_progress (user_id, video_id, tempo_atual_segundos) 
            VALUES (:user_id, :video_id, :tempo)
            ON DUPLICATE KEY UPDATE tempo_atual_segundos = :tempo_update
        ";

        $stmt = $this->db->prepare($query);
        $stmt->bindParam(':user_id', $userId);
        $stmt->bindParam(':video_id', $data->video_id);
        $stmt->bindParam(':tempo', $data->tempo_atual_segundos);
        $stmt->bindParam(':tempo_update', $data->tempo_atual_segundos);

        if ($stmt->execute()) {
            http_response_code(200);
            echo json_encode(["message" => "Progresso salvo."]);
        }
    }

    // ==========================================================
    // 3. ALTERNAR FAVORITO (Marcar/Desmarcar)
    // ==========================================================
    public function toggleFavorite($userId)
    {
        $data = json_decode(file_get_contents("php://input"));
        $this->updateBooleanState($userId, $data->video_id, 'is_favorito', $data->is_favorito);
    }

    // ==========================================================
    // 4. ALTERNAR CONCLUÍDO (Marcar/Desmarcar)
    // ==========================================================
    public function toggleCompleted($userId)
    {
        $data = json_decode(file_get_contents("php://input"));
        $this->updateBooleanState($userId, $data->video_id, 'is_concluido', $data->is_concluido);
    }

    // Função auxiliar privada para não repetir código nas funções acima
    private function updateBooleanState($userId, $videoId, $column, $value)
    {
        if (!$videoId || !isset($value)) {
            http_response_code(400);
            echo json_encode(["message" => "Dados incompletos."]);
            return;
        }

        $valInt = $value ? 1 : 0;

        $query = "
            INSERT INTO user_video_progress (user_id, video_id, $column) 
            VALUES (:user_id, :video_id, :val)
            ON DUPLICATE KEY UPDATE $column = :val_update
        ";

        $stmt = $this->db->prepare($query);
        $stmt->bindParam(':user_id', $userId);
        $stmt->bindParam(':video_id', $videoId);
        $stmt->bindParam(':val', $valInt);
        $stmt->bindParam(':val_update', $valInt);
        $stmt->execute();

        http_response_code(200);
        echo json_encode(["message" => "Estado atualizado."]);
    }
}
?>


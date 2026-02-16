<?php
class Library
{
    private $conn;

    public function __construct($db)
    {
        $this->conn = $db;
    }

    public function getPlaylistsWithUserStats($user_id)
    {
        $query = "SELECT p.id as playlist_id, p.nome as playlist_nome, 
                         v.id, v.titulo, v.url_thumbnail, v.url_video,
                         COALESCE(i.favorito, 0) as favorito, 
                         COALESCE(i.concluido, 0) as concluido,
                         COALESCE(i.progresso_segundos, 0) as progresso
                  FROM playlists p
                  JOIN videos v ON v.playlist_id = p.id
                  LEFT JOIN interacoes_video i ON i.video_id = v.id AND i.user_id = :user_id
                  ORDER BY p.ordem ASC, v.id ASC";

        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(':user_id', $user_id);
        $stmt->execute();
        return $stmt->fetchAll(PDO::FETCH_ASSOC);
    }

    public function toggleInteraction($user_id, $video_id, $campo)
    {
        // Verifica se já existe interação
        $check = $this->conn->prepare("SELECT 1 FROM interacoes_video WHERE user_id = ? AND video_id = ?");
        $check->execute([$user_id, $video_id]);

        if ($check->fetch()) {
            $query = "UPDATE interacoes_video SET $campo = NOT $campo WHERE user_id = ? AND video_id = ?";
            $stmt = $this->conn->prepare($query);
            return $stmt->execute([$user_id, $video_id]);
        } else {
            $query = "INSERT INTO interacoes_video (user_id, video_id, $campo) VALUES (?, ?, 1)";
            $stmt = $this->conn->prepare($query);
            return $stmt->execute([$user_id, $video_id]);
        }
    }
}
<?php
class LibraryController
{
    private $db;

    public function __construct($db)
    {
        $this->db = $db;
    }

    public function getLibrary($user_id)
    {
        // Busca playlists e seus respectivos vídeos com o estado do usuário
        $query = "SELECT p.nome as playlist_nome, v.*, 
                  COALESCE(i.favorito, 0) as favorito, 
                  COALESCE(i.concluido, 0) as concluido,
                  COALESCE(i.progresso_segundos, 0) as progresso
                  FROM playlists p
                  JOIN videos v ON v.playlist_id = p.id
                  LEFT JOIN interacoes_video i ON i.video_id = v.id AND i.user_id = :user_id
                  ORDER BY p.id, v.id";

        $stmt = $this->db->prepare($query);
        $stmt->bindParam(':user_id', $user_id);
        $stmt->execute();

        $results = $stmt->fetchAll(PDO::FETCH_ASSOC);
        $playlists = [];

        foreach ($results as $row) {
            $playlists[$row['playlist_nome']][] = $row;
        }

        $formated = [];
        foreach ($playlists as $nome => $videos) {
            $formated[] = ["nome" => $nome, "videos" => $videos];
        }

        echo json_encode(["status" => "success", "playlists" => $formated]);
    }
}
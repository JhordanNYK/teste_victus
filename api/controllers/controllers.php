<?php
// api/controllers/EventController.php

class EventController
{
    private $db;

    public function __construct($dbConnection)
    {
        $this->db = $dbConnection;
    }

    // Busca os eventos e os separa em "hoje" e "futuros"
    public function getDashboardEvents()
    {
        try {
            // Busca apenas eventos de hoje em diante, ordenados pela data mais próxima
            $query = "SELECT id, titulo, descricao, data_hora, link_meeting, imagem_capa 
                      FROM events 
                      WHERE DATE(data_hora) >= CURDATE() 
                      ORDER BY data_hora ASC";

            $stmt = $this->db->prepare($query);
            $stmt->execute();

            $eventos = $stmt->fetchAll(PDO::FETCH_ASSOC);

            // Organiza os dados para o Front-end
            $dashboardData = [
                "hoje" => [],
                "futuros" => []
            ];

            $hojeStr = date('Y-m-d'); // Pega a data de hoje no formato do banco

            foreach ($eventos as $evento) {
                // Extrai apenas a parte da data (YYYY-MM-DD) da data_hora do banco
                $dataEvento = date('Y-m-d', strtotime($evento['data_hora']));

                if ($dataEvento === $hojeStr) {
                    $dashboardData["hoje"][] = $evento;
                } else {
                    $dashboardData["futuros"][] = $evento;
                }
            }

            http_response_code(200);
            echo json_encode([
                "message" => "Eventos carregados com sucesso.",
                "data" => $dashboardData
            ]);

        } catch (PDOException $e) {
            http_response_code(500);
            echo json_encode(["message" => "Erro ao buscar eventos: " . $e->getMessage()]);
        }
    }
}
?>


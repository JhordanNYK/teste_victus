<?php
require_once 'models/Event.php';

class EventController
{
    private $db;
    private $event;

    public function __construct($db)
    {
        $this->db = $db;
        $this->event = new Event($db);
    }

    public function getDashboardData()
    {
        // Busca eventos de hoje
        $stmt_hoje = $this->event->getEvents('hoje');
        $eventos_hoje = $stmt_hoje->fetchAll(PDO::FETCH_ASSOC);

        // Busca eventos futuros
        $stmt_futuros = $this->event->getEvents('futuro');
        $eventos_futuros = $stmt_futuros->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode([
            "status" => "success",
            "nome_usuario" => "Victus Teste", // Nome fixo conforme solicitado
            "eventos_hoje" => $eventos_hoje,
            "eventos_futuros" => $eventos_futuros
        ]);
    }
}
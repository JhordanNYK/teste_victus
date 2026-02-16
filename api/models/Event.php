<?php
class Event
{
    private $conn;
    private $table = "eventos";

    public function __construct($db)
    {
        $this->conn = $db;
    }

    // Busca eventos baseados no tipo (hoje ou futuro)
    public function getEvents($tipo)
    {
        $query = "SELECT id, titulo, descricao, DATE_FORMAT(data_hora, '%H:%i') as hora, 
                  DATE_FORMAT(data_hora, '%d/%m') as data, link_meeting 
                  FROM " . $this->table . " 
                  WHERE tipo = :tipo 
                  ORDER BY data_hora ASC";

        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(':tipo', $tipo);
        $stmt->execute();

        return $stmt;
    }
}
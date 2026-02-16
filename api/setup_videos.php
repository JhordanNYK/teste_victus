<?php
$host = "localhost";
$db_name = "app_teste_php";
$username = "root";
$password = "";

try {
    $conn = new PDO("mysql:host=$host;dbname=$db_name;charset=utf8", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // 1. Cria a tabela de vídeos se ela não existir
    $sql_tabela = "CREATE TABLE IF NOT EXISTS videos (
        id INT AUTO_INCREMENT PRIMARY KEY,
        titulo VARCHAR(255) NOT NULL,
        descricao TEXT,
        url_thumbnail VARCHAR(255) NOT NULL,
        data_publicacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )";
    $conn->exec($sql_tabela);

    // 2. Limpa a tabela para não duplicar se você rodar de novo
    $conn->exec("TRUNCATE TABLE videos");

    // 3. Insere 3 vídeos fictícios com imagens de teste
    $sql_insert = "INSERT INTO videos (titulo, descricao, url_thumbnail) VALUES 
    ('Como criar um App do Zero', 'Nesta aula, vamos dar os primeiros passos no Flutter e criar a interface.', 'https://via.placeholder.com/600x300.png?text=Aula+1+-+Flutter&color=000000&background=2196F3'),
    ('Criando uma API em PHP', 'Aprenda a conectar o seu aplicativo a um banco de dados MySQL de forma segura.', 'https://via.placeholder.com/600x300.png?text=Aula+2+-+PHP+e+MySQL&color=000000&background=FF9800'),
    ('Publicando nas Lojas', 'O passo a passo definitivo para colocar seu app na Play Store e App Store.', 'https://via.placeholder.com/600x300.png?text=Aula+3+-+Publicacao&color=ffffff&background=4CAF50')";

    $conn->exec($sql_insert);

    echo "<div style='font-family: Arial; text-align: center; margin-top: 50px;'>";
    echo "<h1 style='color: green;'>✅ Tabela de Vídeos Criada e Povoada!</h1>";
    echo "<p>Sua plataforma agora tem 3 vídeos cadastrados no banco de dados.</p>";
    echo "</div>";

} catch (PDOException $e) {
    echo "<h1 style='color: red;'>Erro Técnico:</h1> " . $e->getMessage();
}
?>
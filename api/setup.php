<?php
$host = "localhost";
$db_name = "app_teste_php";
$username = "root";
$password = "";

try {
    $conn = new PDO("mysql:host=$host;dbname=$db_name;charset=utf8", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // 1. Garante que a gaveta tem espaço suficiente
    $conn->exec("ALTER TABLE users MODIFY COLUMN password VARCHAR(255) NOT NULL");

    // 2. Apaga qualquer rastro do usuário com erro
    $conn->exec("DELETE FROM users WHERE email = 'teste@email.com'");

    // 3. O SEGREDO: O próprio servidor cria a criptografia perfeita agora
    $senha_plana = "123456";
    $senha_criptografada = password_hash($senha_plana, PASSWORD_DEFAULT);

    // 4. Salva no banco de dados
    $stmt = $conn->prepare("INSERT INTO users (nome, email, password) VALUES ('Jhordan Teste', 'teste@email.com', :password)");
    $stmt->bindParam(':password', $senha_criptografada);
    $stmt->execute();

    echo "<div style='font-family: Arial; text-align: center; margin-top: 50px;'>";
    echo "<h1 style='color: green;'>✅ Banco de Dados Configurado com Sucesso!</h1>";
    echo "<p>O usuário foi recriado. Sem espaços invisíveis, sem erros de cópia.</p>";
    echo "<p><b>E-mail:</b> teste@email.com</p>";
    echo "<p><b>Senha:</b> 123456</p>";
    echo "<hr><p><i>Hash gerado nativamente: " . $senha_criptografada . "</i></p>";
    echo "<h3>Pode abrir o seu aplicativo Flutter e fazer o login agora!</h3>";
    echo "</div>";

} catch (PDOException $e) {
    echo "<h1 style='color: red;'>Erro Técnico:</h1> " . $e->getMessage();
}
?>
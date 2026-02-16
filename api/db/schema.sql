-- 1. LIMPEZA DE DADOS (Opcional, para evitar duplicados em testes)
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE interacoes_video;
TRUNCATE TABLE videos;
TRUNCATE TABLE playlists;
TRUNCATE TABLE eventos;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS = 1;

-- 2. UTILIZADOR DE TESTE (Conforme as tuas credenciais)
-- Password '123456' (Nota: Se usares hash no PHP, este valor deve ser o hash)
INSERT INTO users (id, nome, email, password, telemovel, data_aniversario) 
VALUES (1, 'Victus Teste', 'teste@victus.com', '123456', '+351 912 345 678', '1995-05-20');

-- 3. PLAYLISTS (Categorias da Biblioteca)
INSERT INTO playlists (id, nome, ordem) VALUES 
(1, 'BEM-ESTAR MENTAL', 1),
(2, 'NUTRIÇÃO PREMIUM', 2),
(3, 'TREINO E MOBILIDADE', 3);

-- 4. VÍDEOS (2 por secção como exige o checklist)
-- URLs de exemplo (substituir pelos teus .mp4 e .jpg reais)
INSERT INTO videos (playlist_id, titulo, url_video, url_thumbnail, duracao_total) VALUES 
(1, 'MEDITAÇÃO MATINAL', 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=500', 600),
(1, 'CONTROLO DE ANSIEDADE', 'https://www.w3schools.com/html/movie.mp4', 'https://images.unsplash.com/photo-1528319725582-ddc096101511?w=500', 900),

(2, 'DIETA MEDITERRÂNICA', 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=500', 1200),
(2, 'SUPLEMENTAÇÃO ESSENCIAL', 'https://www.w3schools.com/html/movie.mp4', 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=500', 850),

(3, 'ALONGAMENTO COMPLETO', 'https://www.w3schools.com/html/mov_bbb.mp4', 'https://images.unsplash.com/photo-1552674605-db6ffd4facb5?w=500', 1500),
(3, 'POSTURA NO TRABALHO', 'https://www.w3schools.com/html/movie.mp4', 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=500', 700);

-- 5. EVENTOS (Hoje e Futuros para a Dashboard)
-- Ajustado para a data atual do teu projeto (Fevereiro 2026)
INSERT INTO eventos (titulo, descricao, data_hora, link_meeting, tipo) VALUES 
('CONSULTA DE BOAS-VINDAS', 'Apresentação da equipa Victus.', '2026-02-16 10:30:00', 'https://teams.microsoft.com/l/meetup-join/exemplo1', 'hoje'),
('WORKSHOP NUTRIÇÃO', 'Aprenda a ler rótulos.', '2026-02-16 15:00:00', 'https://teams.microsoft.com/l/meetup-join/exemplo2', 'hoje'),
('AVALIAÇÃO FÍSICA', 'Sessão individual com instrutor.', '2026-02-17 09:00:00', '', 'futuro'),
('MENTORIA DE GRUPO', 'Foco em alta performance.', '2026-02-20 18:30:00', 'https://zoom.us/j/exemplo3', 'futuro');

-- 6. INTERAÇÕES INICIAIS (Para o carrossel de Favoritos aparecer logo)
INSERT INTO interacoes_video (user_id, video_id, favorito, progresso_segundos) VALUES 
(1, 1, 1, 120), -- Meditação favoritada e com progresso
(1, 3, 1, 0);   -- Dieta favoritada
-- ============================================================================
-- PROJETO ENADE ANALYTICS — GTI / IFPR (ESTUDO DE CASO: BEETECH)
-- Arquitetura: OLTP (enade_analytics_oltp) -> ETL -> Data Warehouse (enade_analytics_dw)
-- Escopo: 15 Questões | 15 Estudantes Anônimos | 1 Turma (6º Período Concluintes) | 3 Rodadas
-- ============================================================================

DROP DATABASE IF EXISTS enade_analytics_dw;
DROP DATABASE IF EXISTS enade_analytics_oltp;

-- ============================================================================
-- 1. BANCO TRANSACIONAL (OLTP)
-- ============================================================================
CREATE DATABASE enade_analytics_oltp CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE enade_analytics_oltp;

CREATE TABLE turmas (
    id_turma INT AUTO_INCREMENT PRIMARY KEY,
    codigo_turma VARCHAR(20) NOT NULL,
    nome_turma VARCHAR(100) NOT NULL,
    periodo_letivo VARCHAR(20) NOT NULL
);

CREATE TABLE estudantes (
    id_estudante INT AUTO_INCREMENT PRIMARY KEY,
    codigo_anonimo VARCHAR(15) NOT NULL UNIQUE,
    id_turma INT NOT NULL,
    consentimento_lgpd TINYINT(1) NOT NULL DEFAULT 1,
    FOREIGN KEY (id_turma) REFERENCES turmas(id_turma)
);

CREATE TABLE questoes (
    id_questao INT PRIMARY KEY,
    eixo_tematico VARCHAR(100) NOT NULL,
    nivel_dificuldade ENUM('Fácil', 'Médio', 'Difícil') NOT NULL,
    enunciado_resumo VARCHAR(255) NOT NULL,
    gabarito CHAR(1) NOT NULL
);

CREATE TABLE simulados (
    id_simulado INT PRIMARY KEY,
    titulo_simulado VARCHAR(100) NOT NULL,
    rodada INT NOT NULL,
    data_aplicacao DATE NOT NULL
);

CREATE TABLE respostas_alunos (
    id_resposta INT AUTO_INCREMENT PRIMARY KEY,
    id_simulado INT NOT NULL,
    id_estudante INT NOT NULL,
    id_questao INT NOT NULL,
    alternativa_marcada CHAR(1) NOT NULL,
    acertou TINYINT(1) NOT NULL,
    tempo_segundos INT NOT NULL,
    FOREIGN KEY (id_simulado) REFERENCES simulados(id_simulado),
    FOREIGN KEY (id_estudante) REFERENCES estudantes(id_estudante),
    FOREIGN KEY (id_questao) REFERENCES questoes(id_questao)
);

-- ============================================================================
-- 2. POPULAÇÃO DE DADOS MESTRES (1 TURMA, 15 ALUNOS ANÔNIMOS, 3 SIMULADOS, 15 QUESTÕES)
-- ============================================================================
INSERT INTO turmas (id_turma, codigo_turma, nome_turma, periodo_letivo) VALUES
(1, 'GTI6-C', 'GTI - 6º Período (Concluintes)', '2026/2');

INSERT INTO estudantes (id_estudante, codigo_anonimo, id_turma, consentimento_lgpd) VALUES
(1,  'EST_001', 1, 1),
(2,  'EST_002', 1, 1),
(3,  'EST_003', 1, 1),
(4,  'EST_004', 1, 1),
(5,  'EST_005', 1, 1),
(6,  'EST_006', 1, 1),
(7,  'EST_007', 1, 1),
(8,  'EST_008', 1, 1),
(9,  'EST_009', 1, 1),
(10, 'EST_010', 1, 1),
(11, 'EST_011', 1, 1),
(12, 'EST_012', 1, 1),
(13, 'EST_013', 1, 1),
(14, 'EST_014', 1, 1),
(15, 'EST_015', 1, 1);

INSERT INTO simulados (id_simulado, titulo_simulado, rodada, data_aplicacao) VALUES
(1, 'Simulado Piloto 1 — Diagnóstico BeeTech', 1, '2026-09-15'),
(2, 'Simulado Piloto 2 — Consolidado GTI',     2, '2026-10-20'),
(3, 'Simulado Piloto 3 — Pré-ENADE Final',     3, '2026-11-24');

INSERT INTO questoes (id_questao, eixo_tematico, nivel_dificuldade, enunciado_resumo, gabarito) VALUES
(1,  'Banco de dados',                          'Médio',   'Modelagem dimensional de Kimball e definição do grão no DW BeeTech', 'D'),
(2,  'Tecnologias para inteligência de negócio','Fácil',   'Operação OLAP Drill-down por Região, Estado e Município', 'A'),
(3,  'Tecnologias para inteligência de negócio','Médio',   'Data Storytelling e necessidade de contexto comparativo', 'E'),
(4,  'Governança de tecnologia da informação',  'Médio',   'Alinhamento estratégico e gestão de riscos na BeeTech', 'B'),
(5,  'Gestão dos serviços de TI',               'Fácil',   'Framework ITIL para suporte e gestão de serviços', 'C'),
(6,  'Gerência de projetos',                    'Fácil',   'Ciclo Sprint em metodologias ágeis (Scrum)', 'D'),
(7,  'Segurança da informação',                 'Médio',   'LGPD, consentimento e anonimização de meliponicultores', 'A'),
(8,  'Processos organizacionais',               'Médio',   'Mapeamento as-is antes da automação to-be da marcenaria', 'E'),
(9,  'Sistemas de informações gerenciais',      'Fácil',   'Papel do SIG no apoio à tomada de decisão gerencial', 'B'),
(10, 'Redes de computadores',                   'Fácil',   'Protocolo DNS na resolução de nomes do portal BeeTech', 'D'),
(11, 'Engenharia de software',                  'Médio',   'Entregas incrementais e iterativas no app React Native', 'C'),
(12, 'Algoritmos',                              'Difícil', 'Complexidade assintótica O(n) em busca sequencial de flora', 'A'),
(13, 'Arquitetura de computadores',             'Difícil', 'Função da memória cache na redução de latência da CPU', 'E'),
(14, 'Ética, tecnologia e sociedade',           'Fácil',   'Revisão humana crítica de conteúdos gerados por IA', 'B'),
(15, 'Gestão estratégica organizacional',       'Difícil', 'Perspectivas clássicas do Balanced Scorecard (BSC)', 'C');

-- ============================================================================
-- 3. GERAÇÃO REALISTA DAS 675 RESPOSTAS (15 ALUNOS x 15 QUESTÕES x 3 RODADAS)
-- ============================================================================
INSERT INTO respostas_alunos (id_simulado, id_estudante, id_questao, alternativa_marcada, acertou, tempo_segundos)
SELECT 
    s.id_simulado,
    e.id_estudante,
    q.id_questao,
    CASE 
        WHEN (
            ((e.id_estudante * 17 + q.id_questao * 31 + s.rodada * 13) % 100)
            < (
                CASE q.nivel_dificuldade
                    WHEN 'Fácil'   THEN 68 + (s.rodada * 5)
                    WHEN 'Médio'   THEN 50 + (s.rodada * 6)
                    WHEN 'Difícil' THEN 32 + (s.rodada * 6)
                END
                + ((e.id_estudante % 5) * 3 - 6)
            )
        ) THEN q.gabarito
        ELSE ELT(
            1 + ((e.id_estudante + q.id_questao + s.rodada) % 4),
            IF(q.gabarito = 'A', 'D', 'A'),
            IF(q.gabarito = 'B', 'E', 'B'),
            IF(q.gabarito = 'C', 'A', 'C'),
            IF(q.gabarito = 'D', 'C', 'D')
        )
    END AS alternativa_marcada,
    0 AS acertou,
    CASE q.nivel_dificuldade
        WHEN 'Fácil'   THEN 45 + ((e.id_estudante * 7 + q.id_questao * 3) % 40)
        WHEN 'Médio'   THEN 75 + ((e.id_estudante * 11 + q.id_questao * 5) % 55)
        WHEN 'Difícil' THEN 110 + ((e.id_estudante * 13 + q.id_questao * 9) % 70)
    END AS tempo_segundos
FROM simulados s
CROSS JOIN estudantes e
CROSS JOIN questoes q;

UPDATE respostas_alunos r
JOIN questoes q ON r.id_questao = q.id_questao
SET r.acertou = IF(r.alternativa_marcada = q.gabarito, 1, 0);

-- ============================================================================
-- 4. DATA WAREHOUSE (STAR SCHEMA — enade_analytics_dw)
-- ============================================================================
CREATE DATABASE enade_analytics_dw CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE enade_analytics_dw;

CREATE TABLE dim_turma (
    sk_turma INT AUTO_INCREMENT PRIMARY KEY,
    id_turma_origem INT NOT NULL,
    codigo_turma VARCHAR(20) NOT NULL,
    nome_turma VARCHAR(100) NOT NULL,
    periodo_letivo VARCHAR(20) NOT NULL
);

CREATE TABLE dim_estudante_anon (
    sk_estudante INT AUTO_INCREMENT PRIMARY KEY,
    id_estudante_origem INT NOT NULL,
    codigo_anonimo VARCHAR(15) NOT NULL
);

CREATE TABLE dim_simulado (
    sk_simulado INT AUTO_INCREMENT PRIMARY KEY,
    id_simulado_origem INT NOT NULL,
    titulo_simulado VARCHAR(100) NOT NULL,
    rodada INT NOT NULL,
    data_aplicacao DATE NOT NULL
);

CREATE TABLE dim_eixo_questao (
    sk_questao INT AUTO_INCREMENT PRIMARY KEY,
    id_questao_origem INT NOT NULL,
    eixo_tematico VARCHAR(100) NOT NULL,
    nivel_dificuldade VARCHAR(20) NOT NULL,
    enunciado_resumo VARCHAR(255) NOT NULL,
    gabarito CHAR(1) NOT NULL
);

CREATE TABLE fato_desempenho_simulado (
    sk_fato INT AUTO_INCREMENT PRIMARY KEY,
    sk_turma INT NOT NULL,
    sk_estudante INT NOT NULL,
    sk_simulado INT NOT NULL,
    sk_questao INT NOT NULL,
    alternativa_marcada CHAR(1) NOT NULL,
    acertou TINYINT(1) NOT NULL,
    pontuacao DECIMAL(5,2) NOT NULL,
    tempo_segundos INT NOT NULL,
    FOREIGN KEY (sk_turma) REFERENCES dim_turma(sk_turma),
    FOREIGN KEY (sk_estudante) REFERENCES dim_estudante_anon(sk_estudante),
    FOREIGN KEY (sk_simulado) REFERENCES dim_simulado(sk_simulado),
    FOREIGN KEY (sk_questao) REFERENCES dim_eixo_questao(sk_questao)
);

-- ============================================================================
-- 5. PROCESSO ETL (CARGA DO OLTP PARA O DATA WAREHOUSE)
-- ============================================================================
INSERT INTO dim_turma (id_turma_origem, codigo_turma, nome_turma, periodo_letivo)
SELECT id_turma, codigo_turma, nome_turma, periodo_letivo
FROM enade_analytics_oltp.turmas;

INSERT INTO dim_estudante_anon (id_estudante_origem, codigo_anonimo)
SELECT id_estudante, codigo_anonimo
FROM enade_analytics_oltp.estudantes
WHERE consentimento_lgpd = 1;

INSERT INTO dim_simulado (id_simulado_origem, titulo_simulado, rodada, data_aplicacao)
SELECT id_simulado, titulo_simulado, rodada, data_aplicacao
FROM enade_analytics_oltp.simulados;

INSERT INTO dim_eixo_questao (id_questao_origem, eixo_tematico, nivel_dificuldade, enunciado_resumo, gabarito)
SELECT id_questao, eixo_tematico, nivel_dificuldade, enunciado_resumo, gabarito
FROM enade_analytics_oltp.questoes;

INSERT INTO fato_desempenho_simulado (
    sk_turma, sk_estudante, sk_simulado, sk_questao,
    alternativa_marcada, acertou, pontuacao, tempo_segundos
)
SELECT 
    dt.sk_turma,
    de.sk_estudante,
    ds.sk_simulado,
    dq.sk_questao,
    r.alternativa_marcada,
    r.acertou,
    IF(r.acertou = 1, 1.00, 0.00) AS pontuacao,
    r.tempo_segundos
FROM enade_analytics_oltp.respostas_alunos r
JOIN enade_analytics_oltp.estudantes e ON r.id_estudante = e.id_estudante
JOIN dim_turma dt ON e.id_turma = dt.id_turma_origem
JOIN dim_estudante_anon de ON r.id_estudante = de.id_estudante_origem
JOIN dim_simulado ds ON r.id_simulado = ds.id_simulado_origem
JOIN dim_eixo_questao dq ON r.id_questao = dq.id_questao_origem;

-- ============================================================================
-- 6. CONSULTAS DE CONFERÊNCIA RÁPIDA
-- ============================================================================
SELECT 
    dt.nome_turma,
    ds.rodada,
    COUNT(*) AS total_respostas,
    ROUND(AVG(f.acertou) * 100, 1) AS taxa_acerto_pct
FROM fato_desempenho_simulado f
JOIN dim_turma dt ON f.sk_turma = dt.sk_turma
JOIN dim_simulado ds ON f.sk_simulado = ds.sk_simulado
GROUP BY dt.nome_turma, ds.rodada
ORDER BY ds.rodada;

-- ============================================================================
-- 1. BANCO TRANSACIONAL (OLTP) - SISTEMA DE SIMULADOS ENADE GTI
-- ============================================================================
CREATE DATABASE IF NOT EXISTS enade_analytics_oltp
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE enade_analytics_oltp;

-- Tabela de Turmas / Grupos
CREATE TABLE turma (
    id_turma INT AUTO_INCREMENT PRIMARY KEY,
    nome_turma VARCHAR(80) NOT NULL,
    periodo VARCHAR(20) NOT NULL
);

-- Tabela de Estudantes (Anonimizada desde a origem para conformidade com a LGPD)
CREATE TABLE estudante_anonimizado (
    id_estudante INT AUTO_INCREMENT PRIMARY KEY,
    codigo_anonimo VARCHAR(30) NOT NULL UNIQUE, -- Ex: EST_001 (sem nome, e-mail ou CPF)
    consentimento_lgpd BOOLEAN NOT NULL DEFAULT TRUE,
    id_turma INT NOT NULL,
    CONSTRAINT fk_est_turma FOREIGN KEY (id_turma) REFERENCES turma(id_turma)
);

-- Tabela de Simulados / Rodadas ao longo do semestre
CREATE TABLE simulado (
    id_simulado INT AUTO_INCREMENT PRIMARY KEY,
    titulo_simulado VARCHAR(120) NOT NULL,
    data_aplicacao DATE NOT NULL,
    etapa_semestre VARCHAR(40) NOT NULL
);

-- Tabela de Questões (Espelho da planilha Banco_Questoes_SimuladoPiloto_ENADE)
CREATE TABLE questao (
    id_questao INT PRIMARY KEY,
    eixo_tematico VARCHAR(120) NOT NULL,
    nivel_dificuldade ENUM('Fácil', 'Médio', 'Difícil') NOT NULL,
    enunciado TEXT NOT NULL,
    alternativa_a TEXT NOT NULL,
    alternativa_b TEXT NOT NULL,
    alternativa_c TEXT NOT NULL,
    alternativa_d TEXT NOT NULL,
    alternativa_e TEXT NOT NULL,
    resposta_correta CHAR(1) NOT NULL,
    justificativa TEXT NOT NULL
);

-- Tabela de Respostas dos Estudantes
CREATE TABLE resposta_estudante (
    id_resposta INT AUTO_INCREMENT PRIMARY KEY,
    id_simulado INT NOT NULL,
    id_estudante INT NOT NULL,
    id_questao INT NOT NULL,
    alternativa_marcada CHAR(1) NOT NULL,
    acertou TINYINT(1) NOT NULL, -- 1 = Correto, 0 = Incorreto
    data_hora_resposta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_resp_simulado FOREIGN KEY (id_simulado) REFERENCES simulado(id_simulado),
    CONSTRAINT fk_resp_estudante FOREIGN KEY (id_estudante) REFERENCES estudante_anonimizado(id_estudante),
    CONSTRAINT fk_resp_questao FOREIGN KEY (id_questao) REFERENCES questao(id_questao)
);

-- ============================================================================
-- 2. CARGA DE DADOS INICIAIS (TURMAS, ESTUDANTES ANÔNIMOS, SIMULADOS, QUESTÕES)
-- ============================================================================

INSERT INTO turma (nome_turma, periodo) VALUES
('GTI - 6º Período (Noite)', '2026/2'),
('GTI - Concluintes (Turma A)', '2026/2'),
('GTI - Concluintes (Turma B)', '2026/2');

INSERT INTO estudante_anonimizado (codigo_anonimo, consentimento_lgpd, id_turma) VALUES
('EST_001', TRUE, 1),
('EST_002', TRUE, 1),
('EST_003', TRUE, 1),
('EST_004', TRUE, 2),
('EST_005', TRUE, 2),
('EST_006', TRUE, 2),
('EST_007', TRUE, 3),
('EST_008', TRUE, 3),
('EST_009', TRUE, 3),
('EST_010', TRUE, 3);

INSERT INTO simulado (titulo_simulado, data_aplicacao, etapa_semestre) VALUES
('Simulado Piloto ENADE - Rodada 1', '2026-10-15', 'Meio do Semestre'),
('Simulado Revisão ENADE - Rodada 2', '2026-11-10', 'Pré-Prova');

INSERT INTO questao (
    id_questao, eixo_tematico, nivel_dificuldade, enunciado,
    alternativa_a, alternativa_b, alternativa_c, alternativa_d, alternativa_e,
    resposta_correta, justificativa
) VALUES
(1, 'Banco de dados', 'Médio',
 'Uma equipe de TI decide criar um Data Warehouse para consolidar dados de vendas de uma rede de lojas. Ao aplicar a modelagem dimensional de Kimball, qual é a decisão que orienta diretamente a escolha das dimensões e dos fatos?',
 'Escolher a ferramenta de BI que será usada para os dashboards.',
 'Declarar o grão (nível de detalhe) da tabela fato.',
 'Definir o orçamento do projeto.',
 'Migrar todo o banco operacional para a nuvem.',
 'Treinar os usuários finais na ferramenta de consulta.',
 'B',
 'O grão define o nível de detalhe de cada registro da tabela fato — sem essa decisão, não é possível escolher corretamente as dimensões e os fatos (método dos 4 passos de Kimball).'),

(2, 'Tecnologias para inteligência de negócio', 'Fácil',
 'Em um cubo OLAP de vendas, um analista está visualizando os dados agregados por Ano. Ele clica para ver o detalhamento por Trimestre e depois por Mês. Essa operação é conhecida como:',
 'Slice', 'Dice', 'Drill-down', 'Pivot', 'Roll-up',
 'C',
 'Drill-down é a operação OLAP que aumenta o nível de detalhe, navegando de um resumo (Ano) para níveis mais granulares (Trimestre, Mês).'),

(3, 'Tecnologias para inteligência de negócio', 'Fácil',
 'Um dashboard apresenta apenas o número total de vendas do mês, sem contexto, comparação ou narrativa. Segundo os princípios de data storytelling, qual é a principal limitação dessa entrega?',
 'O dashboard usa muitas cores.',
 'Falta contexto e uma narrativa que ajude o público a interpretar o número e agir sobre ele.',
 'O número está desatualizado.',
 'A ferramenta usada não é gratuita.',
 'O dashboard não tem gráficos de pizza.',
 'B',
 'Data storytelling defende que dados isolados, sem contexto e narrativa, não apoiam a tomada de decisão — falta relacionar o número a uma comparação, causa ou ação recomendada.'),

(4, 'Governança de tecnologia da informação', 'Médio',
 'Uma organização decide implementar um framework de governança de TI para garantir que os investimentos em tecnologia estejam alinhados aos objetivos do negócio e que os riscos sejam geridos adequadamente. Qual das opções abaixo é um objetivo típico da governança de TI?',
 'Escolher a linguagem de programação da equipe de desenvolvimento.',
 'Garantir que decisões de TI apoiem os objetivos estratégicos da organização e o uso responsável de recursos.',
 'Definir o layout da intranet corporativa.',
 'Escolher o fornecedor de papel para a impressora.',
 'Contratar estagiários para o suporte técnico.',
 'B',
 'Governança de TI trata do alinhamento estratégico, da gestão de riscos e do uso responsável de recursos — não de decisões técnicas ou operacionais pontuais.'),

(5, 'Gestão dos serviços de TI', 'Fácil',
 'O ITIL é um conjunto de boas práticas amplamente utilizado para:',
 'Desenvolvimento de algoritmos de machine learning.',
 'Gestão de serviços de TI, cobrindo desde o planejamento até a melhoria contínua.',
 'Modelagem de bancos de dados relacionais.',
 'Configuração de redes sem fio.',
 'Programação orientada a objetos.',
 'B',
 'ITIL (Information Technology Infrastructure Library) é um framework de boas práticas de gestão de serviços de TI, do planejamento à melhoria contínua.'),

(6, 'Gerência de projetos', 'Fácil',
 'Em uma metodologia ágil como o Scrum, o período fixo de tempo em que a equipe desenvolve um incremento do produto é chamado de:',
 'Sprint', 'Milestone', 'Backlog', 'Daily', 'Release',
 'A',
 'Sprint é o período fixo (geralmente 1 a 4 semanas) em que a equipe Scrum desenvolve um incremento potencialmente entregável do produto.'),

(7, 'Segurança da informação', 'Médio',
 'Uma equipe de projeto está coletando respostas de um simulado com estudantes voluntários para alimentar um Data Warehouse. Segundo os princípios de segurança da informação e da LGPD, qual prática é indispensável antes de armazenar esses dados?',
 'Armazenar o nome completo dos participantes para facilitar contato futuro.',
 'Anonimizar os dados pessoais e obter consentimento informado dos participantes.',
 'Publicar os resultados individuais no site da instituição.',
 'Guardar os dados apenas em uma planilha compartilhada sem senha.',
 'Enviar os dados brutos por e-mail para todos os professores do curso.',
 'B',
 'A LGPD exige base legal (aqui, consentimento) para tratar dados pessoais, e a anonimização reduz o risco de exposição indevida dos participantes.'),

(8, 'Processos organizacionais', 'Médio',
 'Antes de automatizar um processo de negócio com uma nova solução de TI, uma boa prática recomendada é:',
 'Automatizar imediatamente, sem analisar o processo atual.',
 'Mapear e entender o processo atual (as-is) para identificar gargalos antes de propor melhorias (to-be).',
 'Eliminar toda a documentação do processo.',
 'Reduzir a equipe responsável pelo processo antes de qualquer análise.',
 'Aguardar a próxima auditoria externa para iniciar qualquer mudança.',
 'B',
 'Mapear o processo as-is antes de propor o to-be evita automatizar ineficiências existentes e orienta melhorias baseadas em evidências.'),

(9, 'Sistemas de informações gerenciais', 'Fácil',
 'Um Sistema de Informações Gerenciais (SIG) tem como principal função:',
 'Substituir completamente a tomada de decisão humana.',
 'Fornecer informações consolidadas e relatórios que apoiem a tomada de decisão gerencial.',
 'Armazenar apenas dados de recursos humanos.',
 'Realizar exclusivamente o controle de estoque físico.',
 'Gerenciar exclusivamente a infraestrutura de rede.',
 'B',
 'SIGs consolidam dados operacionais em relatórios e informações úteis para o nível gerencial — não substituem a decisão humana, apenas a apoiam.'),

(10, 'Redes de computadores', 'Fácil',
 'O protocolo responsável por traduzir nomes de domínio (como exemplo.com.br) em endereços IP é o:',
 'HTTP', 'FTP', 'DNS', 'SMTP', 'TCP',
 'C',
 'DNS (Domain Name System) é o serviço/protocolo responsável por resolver nomes de domínio em endereços IP.'),

(11, 'Engenharia de software', 'Médio',
 'Em metodologias ágeis de desenvolvimento de software, o principal objetivo de entregas incrementais e iterativas é:',
 'Adiar ao máximo o contato com o cliente.',
 'Permitir validação frequente com o cliente e adaptação rápida a mudanças de requisitos.',
 'Eliminar a necessidade de testes de software.',
 'Garantir que todo o software seja entregue de uma só vez, no final do projeto.',
 'Reduzir a documentação a zero em qualquer circunstância.',
 'B',
 'Entregas incrementais e iterativas permitem feedback contínuo do cliente e adaptação a mudanças — princípio central do Manifesto Ágil.'),

(12, 'Algoritmos', 'Difícil',
 'Um algoritmo de busca percorre, no pior caso, todos os elementos de uma lista não ordenada de tamanho n para encontrar um valor. A complexidade desse algoritmo, em notação Big-O, é:',
 'O(1)', 'O(log n)', 'O(n)', 'O(n²)', 'O(2^n)',
 'C',
 'A busca linear em uma lista não ordenada, no pior caso, examina todos os n elementos uma única vez, resultando em complexidade O(n).'),

(13, 'Arquitetura de computadores', 'Médio',
 'A memória cache de um processador tem como principal objetivo:',
 'Substituir permanentemente o disco rígido.',
 'Reduzir o tempo de acesso a dados e instruções frequentemente utilizados pelo processador.',
 'Armazenar backups de longo prazo.',
 'Aumentar a resolução da placa de vídeo.',
 'Gerenciar a energia da fonte de alimentação.',
 'B',
 'A cache é uma memória rápida que armazena dados/instruções de uso frequente, reduzindo o tempo médio de acesso do processador.'),

(14, 'Ética, tecnologia e sociedade', 'Fácil',
 'Ao usar uma ferramenta de IA generativa para gerar questões de um simulado ou resumos executivos, uma política ética recomendada é:',
 'Publicar o conteúdo gerado pela IA sem qualquer revisão humana.',
 'Revisar criticamente o conteúdo gerado, verificando fatos e adequação, antes de utilizá-lo.',
 'Atribuir a autoria do conteúdo apenas à ferramenta de IA, sem qualquer responsabilidade humana.',
 'Utilizar dados pessoais sensíveis para treinar a IA sem consentimento.',
 'Evitar completamente qualquer verificação, já que a IA nunca erra.',
 'B',
 'O uso ético de IA generativa pressupõe revisão crítica humana do conteúdo produzido, mantendo a responsabilidade pela qualidade e veracidade.'),

(15, 'Gestão estratégica organizacional', 'Difícil',
 'Uma organização utiliza o Balanced Scorecard (BSC) para traduzir sua estratégia em ações. Além da perspectiva financeira, quais outras perspectivas são tipicamente consideradas no BSC?',
 'Apenas a perspectiva de clientes.',
 'Clientes, processos internos, e aprendizado e crescimento.',
 'Apenas a perspectiva de concorrentes.',
 'Apenas a perspectiva de fornecedores.',
 'Apenas a perspectiva jurídica.',
 'B',
 'O BSC clássico de Kaplan e Norton considera quatro perspectivas: financeira, clientes, processos internos, e aprendizado e crescimento.');

-- Respostas de exemplo (Simulado 1 e Simulado 2) para testar o pipeline e os gráficos
INSERT INTO resposta_estudante (id_simulado, id_estudante, id_questao, alternativa_marcada, acertou) VALUES
-- Simulado 1 (algumas lacunas em Algoritmos, Gestão estratégica e Governança)
(1, 1, 1, 'B', 1), (1, 1, 2, 'C', 1), (1, 1, 4, 'A', 0), (1, 1, 7, 'B', 1), (1, 1, 12, 'A', 0), (1, 1, 15, 'A', 0),
(1, 2, 1, 'B', 1), (1, 2, 3, 'B', 1), (1, 2, 6, 'A', 1), (1, 2, 8, 'B', 1), (1, 2, 12, 'D', 0), (1, 2, 15, 'C', 0),
(1, 3, 2, 'C', 1), (1, 3, 5, 'B', 1), (1, 3, 9, 'B', 1), (1, 3, 10, 'C', 1), (1, 3, 11, 'B', 1), (1, 3, 14, 'B', 1),
(1, 4, 1, 'C', 0), (1, 4, 4, 'B', 1), (1, 4, 7, 'B', 1), (1, 4, 12, 'B', 0), (1, 4, 13, 'B', 1), (1, 4, 15, 'B', 1),
(1, 5, 3, 'B', 1), (1, 5, 6, 'A', 1), (1, 5, 8, 'A', 0), (1, 5, 10, 'C', 1), (1, 5, 12, 'C', 1), (1, 5, 14, 'B', 1),

-- Simulado 2 (evolução após revisão)
(2, 1, 1, 'B', 1), (2, 1, 2, 'C', 1), (2, 1, 4, 'B', 1), (2, 1, 7, 'B', 1), (2, 1, 12, 'C', 1), (2, 1, 15, 'B', 1),
(2, 2, 1, 'B', 1), (2, 2, 3, 'B', 1), (2, 2, 6, 'A', 1), (2, 2, 8, 'B', 1), (2, 2, 12, 'C', 1), (2, 2, 15, 'B', 1),
(2, 3, 2, 'C', 1), (2, 3, 5, 'B', 1), (2, 3, 9, 'B', 1), (2, 3, 10, 'C', 1), (2, 3, 11, 'B', 1), (2, 3, 14, 'B', 1),
(2, 4, 1, 'B', 1), (2, 4, 4, 'B', 1), (2, 4, 7, 'B', 1), (2, 4, 12, 'C', 1), (2, 4, 13, 'B', 1), (2, 4, 15, 'B', 1),
(2, 5, 3, 'B', 1), (2, 5, 6, 'A', 1), (2, 5, 8, 'B', 1), (2, 5, 10, 'C', 1), (2, 5, 12, 'C', 1), (2, 5, 14, 'B', 1);


-- ============================================================================
-- 3. DATA WAREHOUSE (MODELO DIMENSIONAL STAR SCHEMA)
-- ============================================================================
CREATE DATABASE IF NOT EXISTS enade_analytics_dw
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE enade_analytics_dw;

CREATE TABLE dim_eixo_questao (
    sk_questao INT AUTO_INCREMENT PRIMARY KEY,
    id_questao_oltp INT NOT NULL,
    eixo_tematico VARCHAR(120) NOT NULL,
    nivel_dificuldade VARCHAR(20) NOT NULL
);

CREATE TABLE dim_simulado (
    sk_simulado INT AUTO_INCREMENT PRIMARY KEY,
    id_simulado_oltp INT NOT NULL,
    titulo_simulado VARCHAR(120) NOT NULL,
    data_aplicacao DATE NOT NULL,
    etapa_semestre VARCHAR(40) NOT NULL
);

CREATE TABLE dim_turma (
    sk_turma INT AUTO_INCREMENT PRIMARY KEY,
    id_turma_oltp INT NOT NULL,
    nome_turma VARCHAR(80) NOT NULL,
    periodo VARCHAR(20) NOT NULL
);

CREATE TABLE dim_estudante_anon (
    sk_estudante INT AUTO_INCREMENT PRIMARY KEY,
    codigo_anonimo VARCHAR(30) NOT NULL
);

CREATE TABLE fato_desempenho_simulado (
    id_fato INT AUTO_INCREMENT PRIMARY KEY,
    sk_questao INT NOT NULL,
    sk_simulado INT NOT NULL,
    sk_turma INT NOT NULL,
    sk_estudante INT NOT NULL,
    acertou TINYINT(1) NOT NULL,
    pontuacao DECIMAL(5,2) NOT NULL,
    CONSTRAINT fk_fato_questao FOREIGN KEY (sk_questao) REFERENCES dim_eixo_questao(sk_questao),
    CONSTRAINT fk_fato_simulado FOREIGN KEY (sk_simulado) REFERENCES dim_simulado(sk_simulado),
    CONSTRAINT fk_fato_turma FOREIGN KEY (sk_turma) REFERENCES dim_turma(sk_turma),
    CONSTRAINT fk_fato_estudante FOREIGN KEY (sk_estudante) REFERENCES dim_estudante_anon(sk_estudante)
);


-- ============================================================================
-- 4. ETL (CARGA DO BANCO OLTP PARA O DATA WAREHOUSE)
-- ============================================================================
TRUNCATE TABLE fato_desempenho_simulado;
TRUNCATE TABLE dim_eixo_questao;
TRUNCATE TABLE dim_simulado;
TRUNCATE TABLE dim_turma;
TRUNCATE TABLE dim_estudante_anon;

INSERT INTO dim_eixo_questao (id_questao_oltp, eixo_tematico, nivel_dificuldade)
SELECT id_questao, eixo_tematico, nivel_dificuldade
FROM enade_analytics_oltp.questao;

INSERT INTO dim_simulado (id_simulado_oltp, titulo_simulado, data_aplicacao, etapa_semestre)
SELECT id_simulado, titulo_simulado, data_aplicacao, etapa_semestre
FROM enade_analytics_oltp.simulado;

INSERT INTO dim_turma (id_turma_oltp, nome_turma, periodo)
SELECT id_turma, nome_turma, periodo
FROM enade_analytics_oltp.turma;

INSERT INTO dim_estudante_anon (codigo_anonimo)
SELECT codigo_anonimo
FROM enade_analytics_oltp.estudante_anonimizado;

INSERT INTO fato_desempenho_simulado (
    sk_questao, sk_simulado, sk_turma, sk_estudante, acertou, pontuacao
)
SELECT
    dq.sk_questao,
    ds.sk_simulado,
    dt.sk_turma,
    de.sk_estudante,
    r.acertou,
    CASE WHEN r.acertou = 1 THEN 100.00 ELSE 0.00 END AS pontuacao
FROM enade_analytics_oltp.resposta_estudante r
JOIN enade_analytics_oltp.estudante_anonimizado e ON r.id_estudante = e.id_estudante
JOIN enade_analytics_oltp.questao q ON r.id_questao = q.id_questao
JOIN enade_analytics_oltp.simulado s ON r.id_simulado = s.id_simulado
JOIN dim_eixo_questao dq ON dq.id_questao_oltp = q.id_questao
JOIN dim_simulado ds ON ds.id_simulado_oltp = s.id_simulado
JOIN dim_turma dt ON dt.id_turma_oltp = e.id_turma
JOIN dim_estudante_anon de ON de.codigo_anonimo = e.codigo_anonimo;


-- ============================================================================
-- 5. CONSULTAS ANALÍTICAS PARA APOIAR O DASHBOARD E A MINERAÇÃO DE LACUNAS
-- ============================================================================

-- 1) Taxa de acerto (%) por eixo temático (piores eixos primeiro)
SELECT
    dq.eixo_tematico,
    COUNT(*) AS total_respostas,
    ROUND(AVG(f.acertou) * 100, 1) AS taxa_acerto_pct
FROM fato_desempenho_simulado f
JOIN dim_eixo_questao dq ON f.sk_questao = dq.sk_questao
GROUP BY dq.eixo_tematico
ORDER BY taxa_acerto_pct ASC;

-- 2) Desempenho por turma
SELECT
    dt.nome_turma,
    ROUND(AVG(f.acertou) * 100, 1) AS taxa_acerto_pct
FROM fato_desempenho_simulado f
JOIN dim_turma dt ON f.sk_turma = dt.sk_turma
GROUP BY dt.nome_turma
ORDER BY taxa_acerto_pct DESC;

-- 3) Perfil de desempenho / agrupamento (clusters) por estudante anônimo
SELECT
    de.codigo_anonimo,
    COUNT(*) AS respostas,
    ROUND(AVG(f.acertou) * 100, 1) AS taxa_acerto_pct,
    CASE
        WHEN AVG(f.acertou) >= 0.80 THEN 'Alto desempenho'
        WHEN AVG(f.acertou) >= 0.50 THEN 'Desempenho intermediário (lacunas pontuais)'
        ELSE 'Lacuna crítica / prioridade de reforço'
    END AS cluster_desempenho
FROM fato_desempenho_simulado f
JOIN dim_estudante_anon de ON f.sk_estudante = de.sk_estudante
GROUP BY de.codigo_anonimo
ORDER BY taxa_acerto_pct ASC;

-- 4) Evolução entre simulados ao longo do semestre
SELECT
    ds.titulo_simulado,
    ds.data_aplicacao,
    ROUND(AVG(f.acertou) * 100, 1) AS taxa_acerto_pct
FROM fato_desempenho_simulado f
JOIN dim_simulado ds ON f.sk_simulado = ds.sk_simulado
GROUP BY ds.id_simulado_oltp, ds.titulo_simulado, ds.data_aplicacao
ORDER BY ds.data_aplicacao ASC;
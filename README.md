# ENADE Analytics — GTI (IFPR)

Projeto de BI feito para analisar os resultados de uma pesquisa simulada, voltado ao ENADE 2026, passando pelo banco transacional no MySQL, ETL para o Data Warehouse e dashboard no Power BI.

## O que o projeto mostra
* Desempenho por eixo temático (pra ver onde estão as maiores dificuldades)
* Comparação entre turmas
* Desempenho por estudante anônimo (usando códigos tipo `EST_001` por conta da LGPD)
* Evolução entre as rodadas do simulado
* Filtro por nível de dificuldade

## Como foi montado
* **MySQL (`enade_analytics_oltp` e `enade_analytics_dw`):** bases criadas e populadas com questões piloto e respostas simuladas, organizadas em modelo estrela (`fato_desempenho_simulado` ligada às dimensões de eixo, estudante anônimo, simulado e turma).
* **Power BI Desktop:** conexão com o MySQL local, medida `Taxa Acerto` em DAX e painel interativo.

## Arquivos neste repositório
* `script_enade_analytics.sql`: criação dos bancos/tabelas, dados e carga/ETL.
* `dashboard_enade_analytics.pbix`: arquivo do relatório no Power BI.
* `dashboard_enade_analytics.pdf`: versão em PDF do painel.
* Vídeo de demonstração (mostrando o banco/modelo e o dashboard funcionando).

## Como rodar na máquina
1. Ligue o MySQL (no WampServer ou serviço local) e rode o `script_enade_analytics.sql`.
2. Abra o `dashboard_enade_analytics.pbix` no Power BI Desktop e atualize os dados se precisar.

**Aluna:** Melaine Borges Alves — GTI / IFPR

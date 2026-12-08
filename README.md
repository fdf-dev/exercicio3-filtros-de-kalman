# Filtros de Kalman para Localização Veicular

Implementações, em MATLAB, de filtros de Kalman linear e estendido para estimar estados de um veículo a partir de medições de GPS, pseudodistâncias e tacômetro.

## Objetivo

Comparar um filtro de Kalman linear (KF), com estado de posição e velocidade, e um filtro de Kalman estendido (EKF), que também estima o deslocamento do relógio do receptor. Os experimentos avaliam combinações de GPS, pseudodistâncias de satélites e tacômetro, usando RMSE e faixas estimadas de `±3σ`.

## Como executar

Abra esta pasta no MATLAB e execute cada script separadamente:

```matlab
atividade3_1
atividade3_2
```

Os scripts leem `simulated_data.mat` e geram figuras na pasta atual. `real_data.mat` está incluído, mas não é carregado pelos scripts atuais.

## Arquivos

- `atividade3_1.m`: filtro de Kalman linear.
- `atividade3_2.m`: filtro de Kalman estendido.
- `modelo_filtro.m`: modelo auxiliar.
- `simulated_data.mat` e `real_data.mat`: conjuntos de dados MATLAB.
- `kf_*.png` e `ekf_*.png`: estimativas e erros dos filtros.
- `Relatório – Atividade 3 Filtro de Kalman (1).docx`: metodologia, métricas e discussão.

## Resultado resumido

Os gráficos permitem comparar estimativas, erros e incertezas dos filtros nos diferentes cenários de medição; o relatório apresenta as métricas e a discussão dos experimentos.

O relatório ainda contém o campo de identificação `[nome]`; revise-o antes de compartilhar uma versão final.

Não foi definida uma licença de redistribuição para este repositório.# Filtros de Kalman para Localização Veicular

Implementações em MATLAB de um filtro de Kalman linear e de um filtro de Kalman estendido para estimar posição, velocidade e, no caso das pseudodistâncias, o deslocamento do relógio do receptor.

## Experimentos

1. **KF linear** — estado `[posição; velocidade]`, usando GPS e, em um segundo caso, GPS mais tacômetro.
2. **EKF** — estado `[posição; velocidade; deslocamento do relógio]`, usando pseudodistâncias de três satélites e, em um segundo caso, também o tacômetro.

Os scripts medem RMSE em relação à referência e comparam os erros às faixas estimadas de `±3σ`.

## Como executar

Abra esta pasta no MATLAB e execute separadamente:

```matlab
atividade3_1
atividade3_2
```

Ambos os scripts leem `simulated_data.mat` e geram figuras na pasta atual. `real_data.mat` também está incluído, mas não é carregado pelos scripts atuais.

## Arquivos

- `atividade3_1.m`: filtro de Kalman linear.
- `atividade3_2.m`: filtro de Kalman estendido.
- `modelo_filtro.m`: modelo auxiliar.
- `simulated_data.mat` e `real_data.mat`: conjuntos de dados MATLAB.
- Arquivos `kf_*.png` e `ekf_*.png`: resultados gráficos.
- `Relatório – Atividade 3 Filtro de Kalman (1).docx`: modelos, métricas e discussão.

## Observação

O relatório inclui um campo de identificação do aluno ainda marcado como `[nome]`; revise-o antes de compartilhar uma versão final do documento.

Não foi definida uma licença de redistribuição para este repositório.

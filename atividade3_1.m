% Atividade 3.1 - Filtro de Kalman linear, estado X = [x; v]
% Caso 1: apenas posicao do GPS      -> H = [1 0]
% Caso 2: posicao GPS + tacometro    -> H = eye(2)
clear; clc; close all;
load simulated_data.mat;

t  = double(t(:));          % t vem como uint8 no .mat: converter para double!
Te = double(Te);
nepoch = length(t);
x_real = strada.x(:);
v_real = strada.v(:);

n = 2;                      % tamanho do vetor de estado

%% Modelo de transicao (velocidade ~ constante, ruido = aceleracao)
F  = [1 Te; 0 1];
sa = 0.5;                   % desvio padrao da aceleracao [m/s^2]  (PARAMETRO A AJUSTAR)
Q  = sa^2 * [Te^4/4 Te^3/2; Te^3/2 Te^2];

nomes = {'KF (so GPS)', 'KF (GPS + tacometro)'};
cores = {'r', 'b'};

for caso = 1:2
    % Matrizes de observacao e ruido de medida
    if caso == 1
        H = [1 0];
        R = gps.sx^2;
    else
        H = eye(2);
        R = diag([gps.sx^2, tachy.sv^2]);
    end

    % Estado inicial
    X = [gps.x(1); 0];
    P = diag([gps.sx^2, 10^2]);

    % Salvamento
    Xs  = zeros(n, nepoch);
    Pxx = zeros(1, nepoch);     % variancia de x
    Pvv = zeros(1, nepoch);     % variancia de v

    for i = 1:nepoch
        % ---------- Correcao ----------
        if caso == 1
            z = gps.x(i);
        else
            z = [gps.x(i); tachy.v(i)];
        end
        inov = z - H*X;                 % inovacao
        S    = H*P*H' + R;
        K    = P*H'/S;                  % ganho de Kalman
        X    = X + K*inov;
        I    = eye(n);
        P    = (I-K*H)*P*(I-K*H)' + K*R*K';   % forma de Joseph

        % ---------- Salvamento ----------
        Xs(:,i) = X;
        Pxx(i)  = P(1,1);
        Pvv(i)  = P(2,2);

        % ---------- Predicao ----------
        X = F*X;
        P = F*P*F' + Q;
    end

    res(caso).Xs  = Xs;
    res(caso).Pxx = Pxx;
    res(caso).Pvv = Pvv;
    res(caso).ex  = Xs(1,:)' - x_real;
    res(caso).ev  = Xs(2,:)' - v_real;

    fprintf('%s: RMSE x = %.3f m | RMSE v = %.3f m/s | erro max x = %.3f m\n', ...
        nomes{caso}, rms(res(caso).ex), rms(res(caso).ev), max(abs(res(caso).ex)));
end
fprintf('GPS bruto:   RMSE x = %.3f m\n', rms(gps.x(:) - x_real));
fprintf('Tacometro:   RMSE v = %.3f m/s\n', rms(tachy.v(:) - v_real));

%% Graficos: estimativa x referencia
figure;
subplot(2,1,1); hold on; grid on;
plot(t, x_real, 'k', 'LineWidth', 1.5);
plot(t, gps.x(:), '.c');
for caso = 1:2, plot(t, res(caso).Xs(1,:)', cores{caso}); end
legend('Real', 'GPS', nomes{:}, 'Location', 'northwest');
ylabel('x [m]'); title('Abscissa do veiculo');

subplot(2,1,2); hold on; grid on;
plot(t, v_real, 'k', 'LineWidth', 1.5);
plot(t, tachy.v(:), '.c');
for caso = 1:2, plot(t, res(caso).Xs(2,:)', cores{caso}); end
legend('Real', 'Tacometro', nomes{:}, 'Location', 'northwest');
ylabel('v [m/s]'); xlabel('t [s]'); title('Velocidade do veiculo');

%% Graficos: erros com +/- 3 sigma
figure;
for caso = 1:2
    subplot(2,1,caso); hold on; grid on;
    plot(t, res(caso).ex, cores{caso});
    plot(t,  3*sqrt(res(caso).Pxx), 'k--');
    plot(t, -3*sqrt(res(caso).Pxx), 'k--');
    ylabel('erro x [m]');
    title(['Erro de posicao - ' nomes{caso} ' (tracejado = +/- 3 sigma estimado)']);
end
xlabel('t [s]');

figure;
for caso = 1:2
    subplot(2,1,caso); hold on; grid on;
    plot(t, res(caso).ev, cores{caso});
    plot(t,  3*sqrt(res(caso).Pvv), 'k--');
    plot(t, -3*sqrt(res(caso).Pvv), 'k--');
    ylabel('erro v [m/s]');
    title(['Erro de velocidade - ' nomes{caso}]);
end
xlabel('t [s]');

%% Salvar figuras (na pasta atual)
saveas(figure(1), 'kf_estimativa.png');
saveas(figure(2), 'kf_erro_posicao.png');
saveas(figure(3), 'kf_erro_velocidade.png');

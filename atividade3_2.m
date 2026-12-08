% Atividade 3.2 - Filtro de Kalman Estendido, estado X = [x; v; d]
% d = c*dt = deslocamento do relogio do receptor, EM METROS
% Caso 1: apenas pseudodistancias (PR) dos 3 satelites
% Caso 2: PR + velocidade do tacometro
clear; clc; close all;
load simulated_data.mat;

t  = double(t(:));
Te = double(Te);
nepoch = length(t);
x_real = strada.x(:);
v_real = strada.v(:);
d_real = double(c) * dt(:);          % verdade do relogio, em metros

n = 3;

%% Modelo de transicao (linear)
F  = [1 Te 0; 0 1 0; 0 0 1];
sa = 0.3;                            % ruido de aceleracao [m/s^2]      (AJUSTAR)
sd = 3.0;                            % ruido do relogio [m/sqrt(s)]     (AJUSTAR)
Q  = zeros(3);
Q(1:2,1:2) = sa^2 * [Te^4/4 Te^3/2; Te^3/2 Te^2];
Q(3,3)     = sd^2 * Te;

nomes = {'EKF (so PR)', 'EKF (PR + tacometro)'};
cores = {'r', 'b'};

for caso = 1:2
    % Estado inicial: chute de x e d estimado a partir das PR do 1o instante
    x_ini = x_real(1) + 50;          % chute (qualquer valor proximo)
    sat1  = [gps.s1.x(1) gps.s1.y(1); gps.s2.x(1) gps.s2.y(1); gps.s3.x(1) gps.s3.y(1)];
    PR1   = [gps.s1.PR(1); gps.s2.PR(1); gps.s3.PR(1)];
    rho0  = sqrt((x_ini - sat1(:,1)).^2 + sat1(:,2).^2);
    d_ini = mean(PR1 - rho0);

    X = [x_ini; 0; d_ini];
    P = diag([100^2, 10^2, 1000^2]);

    Xs = zeros(n, nepoch);
    Ps = zeros(n, nepoch);           % diagonal de P

    for i = 1:nepoch
        % Satelites e medidas neste instante
        sat = [gps.s1.x(i) gps.s1.y(i);
               gps.s2.x(i) gps.s2.y(i);
               gps.s3.x(i) gps.s3.y(i)];
        z   = [gps.s1.PR(i); gps.s2.PR(i); gps.s3.PR(i)];
        sig = [gps.s1.sPR;   gps.s2.sPR;   gps.s3.sPR];

        % ---------- Correcao ----------
        dx  = X(1) - sat(:,1);
        rho = sqrt(dx.^2 + sat(:,2).^2);      % veiculo em y = 0
        h   = rho + X(3);                     % PR prevista
        H   = [dx./rho, zeros(3,1), ones(3,1)];   % Jacobiano

        if caso == 2
            z   = [z; tachy.v(i)];
            sig = [sig; tachy.sv];
            h   = [h; X(2)];
            H   = [H; 0 1 0];
        end

        R    = diag(sig.^2);
        inov = z - h;
        S    = H*P*H' + R;
        K    = P*H'/S;
        X    = X + K*inov;
        I    = eye(n);
        P    = (I-K*H)*P*(I-K*H)' + K*R*K';

        % ---------- Salvamento ----------
        Xs(:,i) = X;
        Ps(:,i) = diag(P);

        % ---------- Predicao ----------
        X = F*X;
        P = F*P*F' + Q;
    end

    res(caso).Xs = Xs;
    res(caso).Ps = Ps;
    e = [Xs(1,:)'-x_real, Xs(2,:)'-v_real, Xs(3,:)'-d_real];
    res(caso).e = e;

    fprintf('%s: RMSE x = %.3f m | v = %.3f m/s | d = %.3f m\n', ...
        nomes{caso}, rms(e(:,1)), rms(e(:,2)), rms(e(:,3)));
end

%% Graficos: estimativa x referencia
ref = {x_real, v_real, d_real};
lab = {'x [m]', 'v [m/s]', 'c\cdotdt [m]'};
tit = {'Abscissa', 'Velocidade', 'Deslocamento do relogio (em metros)'};
figure;
for k = 1:3
    subplot(3,1,k); hold on; grid on;
    plot(t, ref{k}, 'k', 'LineWidth', 1.5);
    for caso = 1:2, plot(t, res(caso).Xs(k,:)', cores{caso}); end
    ylabel(lab{k}); title(tit{k});
    if k == 1, legend('Real', nomes{:}, 'Location', 'northwest'); end
end
xlabel('t [s]');

%% Graficos: erros com +/- 3 sigma
for caso = 1:2
    figure;
    for k = 1:3
        subplot(3,1,k); hold on; grid on;
        plot(t, res(caso).e(:,k), cores{caso});
        plot(t,  3*sqrt(res(caso).Ps(k,:)), 'k--');
        plot(t, -3*sqrt(res(caso).Ps(k,:)), 'k--');
        ylabel(['erro ' lab{k}]);
    end
    subplot(3,1,1); title([nomes{caso} ' - erros com +/- 3 sigma estimado']);
    xlabel('t [s]');
end

%% Salvar figuras (na pasta atual)
saveas(figure(1), 'ekf_estimativa.png');
saveas(figure(2), 'ekf_erro_so_PR.png');
saveas(figure(3), 'ekf_erro_PR_tacometro.png');
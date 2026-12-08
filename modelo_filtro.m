% Modelo para se implementar rapidamente um filtro de Kalman
% Danilo Alves de Lima
clear 
clc
load simulated_data.mat; %Carrega os dados no workspace

nepoch=length(t);

% Tamanho do vetor de estado
n=4; %par exemple X=(x,y,vx,vy)

% Parametros de salvamento
Xs=zeros(n,nepoch); 
% Por exemplo, nos salvamos aqui apenas 2 termos da matriz de covariancia
Px1=zeros(1,nepoch); %variancia
Px1x2=zeros(1,nepoch); %covariancia

% Estado inicial do filtro (a ser modificado)
X=zeros(n,1);
P=100*eye(n,n); 

for i=1:nepoch,
   % Correcao
   %...
   
   % Salvamento (corresponde a saida do filtro)
   Xs(:,i)=X;
   Px1(i)=P(1,1);
   Px1x2(i)=P(1,2);

   % Predicao
   %...
end

% Exibicao da correcao + referencia
figure
plot(t,strada.x,t,Xs(1,:)','r');
ylabel('m'); 
title('Abscissa do veiculo');

% Exibicao da correcao + referencia
figure
plot(t,strada.v,t,Xs(2,:)','r');
ylabel('m/s'); 
title('Velocidade do veiculo');

% Exibicao dos erros com +/- o desvio padrao estimado
figure;
plot(t,Xs(1,:)'-strada.x);zoom on;hold on;
plot(t,3*sqrt(Px1),'r');plot(t,-3*sqrt(Px1),'r');ylabel('x');
title('Erro de estimacao com +/- 3 vezes o desvio padrao estimado');

disp(['Erro medio em x= ', num2str(mean(Xs(1,:)'-strada.x)),...
      '. Erro maximo em x= ', num2str(max(abs(Xs(1,:)'-strada.x)))]);
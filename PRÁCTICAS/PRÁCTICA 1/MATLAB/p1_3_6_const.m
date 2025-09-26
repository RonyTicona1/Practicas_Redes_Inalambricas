% =========================================================================
% SCRIPT PRINCIPAL - DIAGRAMA DE CONSTELACIÓN
% =========================================================================

% Limpieza inicial
clear all; close all; clc;

% Cargar tus datos (usa tu código existente)
nombreArchivo = 'capture2_1250M_5M_60.sc16q11';
numMuestras = 1e6;

fileID = fopen(nombreArchivo, 'r');
datosIntercalados = fread(fileID, 2 * numMuestras, 'int16');
fclose(fileID);

datosIntercalados = double(datosIntercalados) / 2048.0;
I = datosIntercalados(1:2:end);
Q = datosIntercalados(2:2:end);
muestras = I + 1j * Q;

% =========================================================================
% CREAR DIAGRAMA DE CONSTELACIÓN
% =========================================================================

% Crear figura para la constelación
figure('Name', 'Diagrama de Constelación', 'Position', [200, 200, 800, 600]);

% Graficar constelación con transparencia
scatter(real(muestras), imag(muestras), 1, 'filled', 'MarkerFaceAlpha', 0.1, ...
        'MarkerEdgeAlpha', 0.1);

title('Diagrama de Constelación - Captura SDR');
xlabel('Componente I (Real)');
ylabel('Componente Q (Imaginaria)');
grid on;
axis equal;
hold on;

% Calcular y mostrar centro de masa
centro_i = mean(real(muestras));
centro_q = mean(imag(muestras));
plot(centro_i, centro_q, 'ro', 'MarkerSize', 8, 'LineWidth', 2, ...
     'DisplayName', 'Centro de masa');

hold off;
legend('show');

% Análisis cuantitativo
disp('=== ANÁLISIS DE CONSTELACIÓN ===');
fprintf('Centro de masa: (%.6f, %.6f)\n', centro_i, centro_q);
fprintf('Dispersión I: %.6f\n', std(real(muestras)));
fprintf('Dispersión Q: %.6f\n', std(imag(muestras)));
fprintf('Relación I/Q: %.4f\n', std(real(muestras))/std(imag(muestras)));

% Análisis de forma
radio_promedio = mean(sqrt(real(muestras).^2 + imag(muestras).^2));
fprintf('Radio promedio: %.6f\n', radio_promedio);

% Interpretación básica
disp('--- INTERPRETACIÓN ---');
if std(real(muestras)) > 2 * std(imag(muestras)) || std(imag(muestras)) > 2 * std(real(muestras))
    disp('• Desbalance significativo entre componentes I y Q');
else
    disp('• Componentes I y Q balanceados');
end

if abs(centro_i) > 0.1 || abs(centro_q) > 0.1
    disp('• Centro desplazado - posible DC offset');
else
    disp('• Centro cerca del origen - buen balance DC');
end
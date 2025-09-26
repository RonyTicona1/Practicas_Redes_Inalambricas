% =========================================================================
% PASO 5: PARTE 3.6.a - SEÑAL CON MÁXIMA GANANCIA (60 dB)
% =========================================================================

% --- Parámetros de la nueva captura ---
nombreArchivoAltaGanancia = 'capture2_1250M_5M_60.sc16q11';
numMuestras = 1e6;
frecuenciaMuestreo = 5e6;
ganancia = 60; % Máxima ganancia del BladeRF

% --- Lectura del archivo con alta ganancia ---
fileID = fopen(nombreArchivoAltaGanancia, 'r');
if fileID == -1
    error('No se pudo abrir el archivo de alta ganancia. Verifica que exista.');
end

datosIntercalados = fread(fileID, 2 * numMuestras, 'int16');
fclose(fileID);

% --- Procesamiento de las muestras ---
datosIntercalados = double(datosIntercalados) / 2048.0;
I_alta = datosIntercalados(1:2:end);
Q_alta = datosIntercalados(2:2:end);
muestras_alta_ganancia = I_alta + 1j * Q_alta;

disp('¡Datos de alta ganancia (60 dB) cargados correctamente!');

% --- a) Magnitud de la señal I/Q ---
figure;

% Graficar la magnitud de las primeras 500 muestras
subplot(2,1,1);
plot(abs(muestras_alta_ganancia(1:500)), 'LineWidth', 1.5, 'Color', [0.8, 0.2, 0.2]);
title(['Magnitud de la Señal I/Q con Alta Ganancia (' num2str(ganancia) ' dB)']);
xlabel('Número de Muestra');
ylabel('Magnitud |I + jQ|');
grid on;

% Añadir línea que muestra el nivel de saturación (aproximado)
hold on;
yline(1.0, '--r', 'Límite aproximado de saturación', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');
hold off;
legend('Señal', 'Límite saturación');

% --- b) Espectro de la señal con alta ganancia ---
% Calcular FFT y reordenar
X_alta = fft(muestras_alta_ganancia);
X_alta_shifted = fftshift(X_alta);

% Crear eje de frecuencias
ejeFrecuencia = linspace(-frecuenciaMuestreo/2, frecuenciaMuestreo/2, numMuestras);
ejeFrecuenciaMHz = ejeFrecuencia / 1e6;

% Graficar espectro en escala logarítmica (más útil para ver distorsión)
subplot(2,1,2);
magnitud_dB_alta = 20 * log10(abs(X_alta_shifted) + eps);
plot(ejeFrecuenciaMHz, magnitud_dB_alta, 'LineWidth', 1.5);
title(['Espectro con Alta Ganancia (' num2str(ganancia) ' dB) - Escala Logarítmica']);
xlabel('Frecuencia (MHz)');
ylabel('Magnitud (dB)');
grid on;
xlim([-frecuenciaMuestreo/2e6, frecuenciaMuestreo/2e6]);

% --- Análisis de posibles efectos de la alta ganancia ---
disp('=== ANÁLISIS DE ALTA GANANCIA ===');
fprintf('Ganancia utilizada: %d dB\n', ganancia);
fprintf('Máxima magnitud en tiempo: %.4f\n', max(abs(muestras_alta_ganancia)));
fprintf('Mínima magnitud en tiempo: %.4f\n', min(abs(muestras_alta_ganancia)));

% Verificar posible clipping (saturación)
umbral_saturacion = 0.95; % 95% del máximo teórico (1.0 en formato escalado)
muestras_saturadas = sum(abs(muestras_alta_ganancia) > umbral_saturacion);
porcentaje_saturacion = (muestras_saturadas / numMuestras) * 100;

fprintf('Muestras potencialmente saturadas: %d (%.2f%%)\n', muestras_saturadas, porcentaje_saturacion);

if porcentaje_saturacion > 5
    disp('⚠️  POSIBLE CLIPPING DETECTADO: La ganancia podría ser demasiado alta');
    disp('   Esto causa distorsión por saturación del ADC');
else
    disp('✓ Ganancia dentro de rangos aceptables');
end

disp('Punto 3.6.a completado correctamente');
% =========================================================================
% PASO 1: LEER EL ARCHIVO DE MUESTRAS I/Q
% =========================================================================

% --- Parámetros de la captura ---
nombreArchivo = 'capture_1250M_5M_30.sc16q11'; % Nombre del archivo.
numMuestras = 1e6; % Capturamos 1 millón de muestras.
frecuenciaMuestreo = 5e6; % Usamos un ancho de banda de 5MHz, que es nuestra Fs.

% --- Lectura del archivo binario ---
% Abrimos el archivo en modo de solo lectura ('r').
fileID = fopen(nombreArchivo, 'r');
if fileID == -1
    error('No se pudo abrir el archivo. Asegúrate de que está en la misma carpeta que este script.');
end

% Leemos los datos. 'int16' especifica que cada número es un entero de 16 bits.
% El bladeRF guarda los datos de forma intercalada: I, Q, I, Q, ...
% Por eso leemos 2 * numMuestras valores.
datosIntercalados = fread(fileID, 2 * numMuestras, 'int16');
fclose(fileID); % Cerramos el archivo.

% --- Conversión a muestras complejas ---
% Los datos están como enteros, los convertimos a un formato de punto flotante para poder trabajar con ellos.
datosIntercalados = double(datosIntercalados);

% El formato 'sc16q11' del bladeRF requiere que escalemos los valores.
% Dividimos por 2^11 = 2048 para obtener la amplitud correcta.
datosIntercalados = datosIntercalados / 2048.0;

% Ahora, separamos los datos intercalados en I y Q.
% Tomamos los elementos en posiciones impares (1, 3, 5, ...) para I.
I = datosIntercalados(1:2:end);
% Tomamos los elementos en posiciones pares (2, 4, 6, ...) para Q.
Q = datosIntercalados(2:2:end);

% Finalmente, combinamos I y Q para formar números complejos.
% Esta es la señal que vamos a analizar.
muestras = I + 1j * Q;

disp('¡Datos cargados y procesados correctamente!');

% ===============================================================
% PASO 2: GRAFICAR EN EL DOMINIO DEL TIEMPO
% ===============================================================

% Creamos una figura para la gráfica.
figure;

% Graficamos la magnitud de las primeras 500 muestras complejas.
% La magnitud abs(muestra) nos da la "amplitud" total de la señal en cada punto.
plot(abs(muestras(1:500)));

% Añadimos títulos y etiquetas para que la gráfica sea clara.
title('Señal en el Dominio del Tiempo (Primeras 500 Muestras)');
xlabel('Número de Muestra');
ylabel('Magnitud |I+jQ|');

grid on; % Activa una cuadrícula para facilitar la lectura.

% =========================================================================
% PASO 3: GRAFICAR EN EL DOMINIO DE LA FRECUENCIA
% =========================================================================

% 1. Calcular la DFT de nuestras muestras.
tic; % Inicia un cronómetro para ver cuánto tarda el cálculo.
X = fft(muestras);
toc; % Detiene el cronómetro y muestra el tiempo transcurrido.

% 2. Reordenar la salida de la FFT.
% Por defecto, fft() ordena las frecuencias de 0 a Fs.
% Es más intuitivo ver la frecuencia cero (nuestra frecuencia central de 1250 MHz)
% en el centro de la gráfica, con las frecuencias negativas a la izquierda.
% fftshift() hace exactamente eso.
X_shifted = fftshift(X);

% 3. Crear el eje de frecuencias.
% Necesitamos un vector que nos diga qué frecuencia (en MHz) corresponde a cada
% punto de la DFT. El espectro va desde -Fs/2 hasta +Fs/2.
ejeFrecuencia = linspace(-frecuenciaMuestreo/2, frecuenciaMuestreo/2, numMuestras);
ejeFrecuenciaMHz = ejeFrecuencia / 1e6; % Convertimos de Hz a MHz.

% 4. Graficar el Espectro en Escala Lineal.
% La salida de la FFT es compleja. Para ver la "potencia" en cada frecuencia,
% calculamos su magnitud con abs().

figure;
plot(ejeFrecuenciaMHz, abs(X_shifted)); % Eje X en MHz para mejor lectura

% Añadimos títulos y etiquetas.
title('Espectro de la Señal (Magnitud Lineal)');
xlabel('Frecuencia (MHz)');
ylabel('Magnitud Lineal |X(f)|');
grid on;
xlim([-frecuenciaMuestreo/2e6, frecuenciaMuestreo/2e6]); % Límites del eje X de -2.5 a 2.5 MHz
%axis tight; % Ajusta los ejes para que se vean bien.
%xlim([-f_sample/2e6, f_sample/2e6]);

disp('Punto 3.5.a completado correctamente');

% =========================================================================
% PASO 4: PARTE B - COMPONENTES REAL E IMAGINARIA Y ESPECTRO EN ESCALA LOGARÍTMICA
% =========================================================================

% --- b.1) Componentes real e imaginaria en el mismo gráfico ---
figure;

% Graficamos las componentes real (I) e imaginaria (Q) de las primeras 500 muestras
plot(real(muestras(1:500)), 'b', 'LineWidth', 1.5, 'DisplayName', 'Parte Real (I)');
hold on;
plot(imag(muestras(1:500)), 'r', 'LineWidth', 1.5, 'DisplayName', 'Parte Imaginaria (Q)');
hold off;

% Añadimos títulos y etiquetas
title('Componentes Real e Imaginaria de la Señal (Primeras 500 Muestras)');
xlabel('Número de Muestra');
ylabel('Amplitud');
legend('show');
grid on;

% --- b.2) Magnitud del espectro con escala logarítmica ---
figure;

% Calculamos la magnitud en escala logarítmica (dB)
% Usamos 20*log10 para convertir a decibeles, añadiendo épsilon para evitar log(0)
magnitud_dB = 20 * log10(abs(X_shifted) + eps);

% Graficamos el espectro en escala logarítmica
plot(ejeFrecuenciaMHz, magnitud_dB, 'LineWidth', 1.5);

% Añadimos títulos y etiquetas
title('Espectro de la Señal (Escala Logarítmica - dB)');
xlabel('Frecuencia (MHz)');
ylabel('Magnitud (dB)');
grid on;
%xlim([-frecuenciaMuestreo/2e6, frecuenciaMuestreo/2e6]); % Límites de -2.5 a 2.5 MHz
axis tight;

disp('Punto 3.5.b completado correctamente');
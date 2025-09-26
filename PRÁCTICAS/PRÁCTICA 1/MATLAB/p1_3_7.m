% =========================================================================
% PRÁCTICA 1 - PUNTO 3.7
% ANALIZADOR DE ESPECTROS PARA SEÑALES BLADERF
% =========================================================================

function analizador_espectros_bladerf()
    % Limpieza inicial
    clear all; close all; clc;
    
    disp('=== ANALIZADOR DE ESPECTROS BLADERF ===');
    disp('Universidad Nacional de San Agustín de Arequipa');
    disp('Redes Inalámbricas - Dr. Alexander Hilario Tacuri');
    disp(' ');
    
    % Menú principal
    while true
        disp('=== MENÚ PRINCIPAL ===');
        disp('1. Analizar archivo de captura existente');
        disp('2. Capturar y analizar en tiempo real (simulado)');
        disp('3. Comparar diferentes ganancias');
        disp('4. Salir');
        
        opcion = input('Seleccione una opción: ');
        
        switch opcion
            case 1
                analizar_archivo_existente();
            case 2
                modo_tiempo_real();
            case 3
                comparar_ganancias();
            case 4
                disp('¡Hasta luego!');
                break;
            otherwise
                disp('Opción no válida. Intente nuevamente.');
        end
    end
end

% =========================================================================
% FUNCIÓN PRINCIPAL - ANÁLISIS DE ARCHIVO EXISTENTE
% =========================================================================
function analizar_archivo_existente()
    % Solicitar archivo al usuario
    disp(' ');
    nombreArchivo = input('Ingrese el nombre del archivo (.sc16q11): ', 's');
    
    % Parámetros de la captura
    config = obtener_configuracion();
    
    % Leer y procesar datos
    [muestras, fs] = leer_procesar_datos(nombreArchivo, config);
    
    if isempty(muestras)
        return;
    end
    
    % Análisis completo
    analisis_completo(muestras, fs, nombreArchivo);
end

% =========================================================================
% FUNCIÓN PARA OBTENER CONFIGURACIÓN
% =========================================================================
function config = obtener_configuracion()
    config.numMuestras = 1e6;
    config.frecuenciaMuestreo = 5e6;
    config.frecuenciaCentral = 1250e6;
    config.ganancia = input('Ingrese la ganancia utilizada (dB): ');
end

% =========================================================================
% FUNCIÓN PARA LEER Y PROCESAR DATOS (de prácticas anteriores)
% =========================================================================
function [muestras, fs] = leer_procesar_datos(nombreArchivo, config)
    try
        fileID = fopen(nombreArchivo, 'r');
        if fileID == -1
            error('No se pudo abrir el archivo.');
        end
        
        datosIntercalados = fread(fileID, 2 * config.numMuestras, 'int16');
        fclose(fileID);
        
        % Procesamiento SC16Q11
        datosIntercalados = double(datosIntercalados) / 2048.0;
        I = datosIntercalados(1:2:end);
        Q = datosIntercalados(2:2:end);
        muestras = I + 1j * Q;
        
        fs = config.frecuenciaMuestreo;
        disp('✓ Datos cargados y procesados correctamente');
        
    catch ME
        disp(['Error: ' ME.message]);
        muestras = [];
        fs = [];
    end
end

% =========================================================================
% ANÁLISIS COMPLETO (utiliza todas las funciones anteriores)
% =========================================================================
function analisis_completo(muestras, fs, nombreArchivo)
    % Crear figura principal
    figure('Name', ['Analizador de Espectros - ' nombreArchivo], ...
           'Position', [100, 100, 1200, 800]);
    
    % 1. DOMINIO DEL TIEMPO
    subplot(3,2,1);
    plot_tiempo(muestras, 'Señal en Dominio del Tiempo');
    
    % 2. COMPONENTES I y Q
    subplot(3,2,2);
    plot_componentes_iq(muestras);
    
    % 3. ESPECTRO LINEAL
    subplot(3,2,3);
    plot_espectro_lineal(muestras, fs);
    
    % 4. ESPECTRO LOGARÍTMICO
    subplot(3,2,4);
    plot_espectro_log(muestras, fs);
    
    % 5. ESPECTRO 3D (WATERFALL)
    subplot(3,2,[5,6]);
    plot_waterfall(muestras, fs);
    
    % 6. ANÁLISIS ESTADÍSTICO
    analisis_estadistico(muestras);
end

% =========================================================================
% FUNCIONES DE VISUALIZACIÓN (de prácticas anteriores)
% =========================================================================
function plot_tiempo(muestras, titulo)
    plot(abs(muestras(1:500)));
    title(titulo);
    xlabel('Muestra');
    ylabel('Magnitud');
    grid on;
end

function plot_componentes_iq(muestras)
    plot(real(muestras(1:500)), 'b', 'DisplayName', 'I (Real)');
    hold on;
    plot(imag(muestras(1:500)), 'r', 'DisplayName', 'Q (Imag)');
    hold off;
    title('Componentes I y Q');
    xlabel('Muestra');
    ylabel('Amplitud');
    legend;
    grid on;
end

function plot_espectro_lineal(muestras, fs)
    X = fftshift(fft(muestras));
    frecuencias = linspace(-fs/2, fs/2, length(muestras)) / 1e6;
    
    plot(frecuencias, abs(X));
    title('Espectro - Escala Lineal');
    xlabel('Frecuencia (MHz)');
    ylabel('Magnitud');
    xlim([-fs/2e6, fs/2e6]);
    grid on;
end

function plot_espectro_log(muestras, fs)
    X = fftshift(fft(muestras));
    frecuencias = linspace(-fs/2, fs/2, length(muestras)) / 1e6;
    
    plot(frecuencias, 20*log10(abs(X) + eps));
    title('Espectro - Escala Logarítmica (dB)');
    xlabel('Frecuencia (MHz)');
    ylabel('Magnitud (dB)');
    xlim([-fs/2e6, fs/2e6]);
    grid on;
end

% =========================================================================
% NUEVA FUNCIÓN - WATERFALL SPECTRUM
% =========================================================================
function plot_waterfall(muestras, fs)
    % Dividir la señal en segmentos para espectrograma
    segment_length = 1024;
    overlap = 512;
    
    [S, F, T] = spectrogram(muestras, segment_length, overlap, segment_length, fs);
    
    % Convertir a dB
    S_dB = 20*log10(abs(S) + eps);
    F_MHz = F / 1e6;
    
    % Graficar waterfall
    imagesc(T, F_MHz, S_dB);
    axis xy; % Invertir eje Y para frecuencia baja abajo
    colorbar;
    title('Espectrograma (Waterfall)');
    xlabel('Tiempo (s)');
    ylabel('Frecuencia (MHz)');
    ylim([-fs/2e6, fs/2e6]);
end

% =========================================================================
% ANÁLISIS ESTADÍSTICO
% =========================================================================
function analisis_estadistico(muestras)
    disp(' ');
    disp('=== ANÁLISIS ESTADÍSTICO ===');
    fprintf('Número de muestras: %d\n', length(muestras));
    fprintf('Magnitud máxima: %.4f\n', max(abs(muestras)));
    fprintf('Magnitud mínima: %.4f\n', min(abs(muestras)));
    fprintf('Magnitud promedio: %.4f\n', mean(abs(muestras)));
    fprintf('Desviación estándar: %.4f\n', std(abs(muestras)));
    
    % Detección de señales fuertes
    umbral = mean(abs(muestras)) + 3*std(abs(muestras));
    senales_fuertes = sum(abs(muestras) > umbral);
    fprintf('Señales potencialmente fuertes: %d (%.2f%%)\n', ...
            senales_fuertes, (senales_fuertes/length(muestras))*100);
end

% =========================================================================
% MODO TIEMPO REAL (SIMULADO)
% =========================================================================
function modo_tiempo_real()
    disp(' ');
    disp('=== MODO TIEMPO REAL (SIMULADO) ===');
    disp('Nota: Esta simulación genera señales de prueba');
    disp('Para uso real, se necesitaría integración con API del BladeRF');
    
    fs = 5e6;
    t = 0:1/fs:1-1/fs;
    
    % Generar señal de prueba con múltiples tonos
    senal = 0.5*cos(2*pi*0.5e6*t) + 0.3*cos(2*pi*1.2e6*t) + 0.1*randn(size(t));
    senal_compleja = senal .* exp(1j*2*pi*0.1e6*t);
    
    analisis_completo(senal_compleja, fs, 'Señal de Prueba en Tiempo Real');
end

% =========================================================================
% COMPARACIÓN DE GANANCIAS
% =========================================================================
function comparar_ganancias()
    disp(' ');
    disp('=== COMPARACIÓN DE GANANCIAS ===');
    
    % Solicitar archivos
    archivo_baja = input('Archivo con ganancia baja: ', 's');
    archivo_alta = input('Archivo con ganancia alta: ', 's');
    
    % Configuración
    config = obtener_configuracion();
    
    % Leer datos
    [muestras_baja, fs] = leer_procesar_datos(archivo_baja, config);
    [muestras_alta, ~] = leer_procesar_datos(archivo_alta, config);
    
    if isempty(muestras_baja) || isempty(muestras_alta)
        return;
    end
    
    % Comparar espectros
    figure('Name', 'Comparación de Ganancias', 'Position', [100, 100, 1000, 600]);
    
    subplot(2,1,1);
    X_baja = fftshift(fft(muestras_baja));
    X_alta = fftshift(fft(muestras_alta));
    frecuencias = linspace(-fs/2, fs/2, length(muestras_baja)) / 1e6;
    
    plot(frecuencias, 20*log10(abs(X_baja) + eps), 'b', 'DisplayName', 'Baja Ganancia');
    hold on;
    plot(frecuencias, 20*log10(abs(X_alta) + eps), 'r', 'DisplayName', 'Alta Ganancia');
    hold off;
    title('Comparación de Espectros');
    xlabel('Frecuencia (MHz)');
    ylabel('Magnitud (dB)');
    legend;
    grid on;
    xlim([-fs/2e6, fs/2e6]);
    
    subplot(2,1,2);
    plot(frecuencias, 20*log10(abs(X_alta)./(abs(X_baja) + eps)), 'g');
    title('Diferencia entre Ganancias (Alta/Baja)');
    xlabel('Frecuencia (MHz)');
    ylabel('Diferencia (dB)');
    grid on;
    xlim([-fs/2e6, fs/2e6]);
end

% Ejecutar analizador
analizador_espectros_bladerf();
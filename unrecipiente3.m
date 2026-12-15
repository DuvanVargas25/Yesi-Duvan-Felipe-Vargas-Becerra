function unrecipiente2()
clear; clc; close all;
    %% 1. CREACIÓN DE LA INTERFAZ GRÁFICA (APP EN CÓDIGO PURO)
    fig = uifigure('Name', 'Vaciado de Tanque Cilíndrico - Método RK4', ...
        'Position', [100, 100, 1220, 680], 'Color', [0.96, 0.97, 0.98]);

    % --- PANEL IZQUIERDO: PARÁMETROS Y TABLA EDITABLE ---
    pnlIzq = uipanel(fig, 'Title', '1. Datos Experimentales y Geometría', ...
        'FontWeight', 'bold', 'FontSize', 12, ...
        'Position', [15, 15, 510, 650], 'BackgroundColor', 'w');

    % Campos de entrada para dimensiones
    uilabel(pnlIzq, 'Text', 'Diámetro tanque DT [cm]:', 'Position', [15, 590, 155, 22], 'FontWeight', 'bold');
    edtDT = uieditfield(pnlIzq, 'numeric', 'Value', 6.89, 'Limits', [0.1, 200], ...
        'Position', [175, 590, 70, 24]);

    uilabel(pnlIzq, 'Text', 'Diámetro orificio do [mm]:', 'Position', [260, 590, 160, 22], 'FontWeight', 'bold');
    edtDo = uieditfield(pnlIzq, 'numeric', 'Value', 6.87, 'Limits', [0.1, 100], ...
        'Position', [420, 590, 70, 24]);

    uilabel(pnlIzq, 'Text', 'Gravedad g [m/s²]:', 'Position', [15, 555, 155, 22]);
    edtG = uieditfield(pnlIzq, 'numeric', 'Value', 9.78, 'Limits', [1, 20], ...
        'Position', [175, 555, 70, 24]);

    uilabel(pnlIzq, 'Text', 'Cd teórico:', 'Position', [260, 555, 160, 22]);
    edtCd = uieditfield(pnlIzq, 'numeric', 'Value', 0.61, 'Limits', [0.01, 1], ...
        'Position', [420, 555, 70, 24]);

    % Datos iniciales por defecto en la tabla (puedes editarlos o pegarlos directo)
    datosIniciales = [
         0, 18.0, 18.0, 18.0, 18.00, 0.000;
         1, 16.5, 16.9, 16.7, 16.70, 0.200;
         2, 15.5, 15.7, 15.6, 15.60, 0.100;
         3, 14.3, 14.5, 14.4, 14.40, 0.100;
         4, 13.3, 13.4, 13.3, 13.33, 0.058;
         5, 12.1, 12.3, 12.3, 12.23, 0.115;
         6, 11.2, 11.3, 11.2, 11.23, 0.058;
         7, 10.2, 10.4, 10.3, 10.30, 0.100;
         8,  9.4,  9.5,  9.5,  9.47, 0.058;
         9,  8.4,  8.6,  8.5,  8.50, 0.100;
        10,  7.6,  7.8,  7.7,  7.70, 0.100;
        11,  6.8,  7.0,  6.9,  6.90, 0.100;
        12,  6.1,  6.3,  6.3,  6.23, 0.115;
        13,  5.4,  5.5,  5.5,  5.47, 0.058;
        14,  4.7,  4.8,  4.8,  4.77, 0.058;
        15,  4.2,  4.3,  4.2,  4.23, 0.058;
        16,  3.6,  3.7,  3.6,  3.63, 0.058;
        17,  3.0,  3.2,  3.2,  3.13, 0.115;
        18,  2.6,  2.7,  2.7,  2.67, 0.058;
        19,  2.2,  2.3,  2.3,  2.27, 0.058;
        20,  1.8,  1.9,  1.8,  1.83, 0.058;
        21,  1.5,  1.5,  1.5,  1.50, 0.000;
        22,  1.3,  1.4,  1.1,  1.27, 0.153;
        23,  1.0,  0.9,  1.0,  0.97, 0.058;
        24,  0.7,  0.7,  0.8,  0.73, 0.058;
        25,  0.6,  0.6,  0.6,  0.60, 0.000;
        26,  0.4,  0.5,  0.5,  0.47, 0.058
    ];

    % Tabla interactiva editable (Columnas 1 a 4 editables; 5 y 6 se calculan solas)
    tblDatos = uitable(pnlIzq, ...
        'Data', datosIniciales, ...
        'ColumnName', {'t [s]', 'h1 [cm]', 'h2 [cm]', 'h3 [cm]', 'Prom [cm]', 'DE s [cm]'}, ...
        'ColumnEditable', [true, true, true, true, false, false], ...
        'ColumnWidth', {55, 72, 72, 72, 85, 85}, ...
        'Position', [15, 95, 480, 445], ...
        'CellEditCallback', @actualizarEstadisticasTabla);

    % Botones para manejar filas de la tabla
    btnAgregar = uibutton(pnlIzq, 'Text', '+ Agregar Fila', ...
        'Position', [15, 55, 115, 30], 'ButtonPushedFcn', @agregarFila);

    btnEliminar = uibutton(pnlIzq, 'Text', '- Quitar Fila', ...
        'Position', [140, 55, 115, 30], 'ButtonPushedFcn', @eliminarFila);

    btnLimpiar = uibutton(pnlIzq, 'Text', 'Limpiar Datos', ...
        'Position', [265, 55, 110, 30], 'ButtonPushedFcn', @limpiarTabla);

    % Botón principal de cálculo
    btnCalcular = uibutton(pnlIzq, 'Text', 'CALCULAR RK4 Y CALIBRAR', ...
        'FontWeight', 'bold', 'FontSize', 12, ...
        'BackgroundColor', [0.12, 0.35, 0.58], 'FontColor', 'w', ...
        'Position', [15, 12, 480, 35], 'ButtonPushedFcn', @ejecutarSimulacion);

    % --- PANEL DERECHO: GRÁFICA Y RESULTADOS NUMÉRICOS ---
    pnlDer = uipanel(fig, 'Title', '2. Simulación Numérica (RK4), Analítica y Calibración', ...
        'FontWeight', 'bold', 'FontSize', 12, ...
        'Position', [540, 15, 665, 650], 'BackgroundColor', 'w');

    ax = uiaxes(pnlDer, 'Position', [20, 210, 625, 405]);
    title(ax, 'Vaciado de Tanque Cilíndrico: Modelo Teórico, Calibrado y Experimental');
    xlabel(ax, 'Tiempo t [s]', 'FontWeight', 'bold');
    ylabel(ax, 'Nivel del agua h(t) [cm]', 'FontWeight', 'bold');
    grid(ax, 'on');

    % Área de texto para mostrar todos los resultados (Tareas 1.1, 1.2 y 1.3)
    txtResultados = uitextarea(pnlDer, 'Editable', 'off', ...
        'FontName', 'Consolas', 'FontSize', 11, ...
        'Position', [20, 15, 625, 180]);

    % Ejecutar una primera simulación al abrir la ventana
    ejecutarSimulacion();

    %% 2. FUNCIONES CALLBACK DE LA INTERFAZ
    function actualizarEstadisticasTabla(~, ~)
        M = tblDatos.Data;
        for f = 1:size(M, 1)
            corridas = M(f, 2:4);
            M(f, 5) = round(mean(corridas, 'omitnan'), 2);
            M(f, 6) = round(std(corridas, 0, 'omitnan'), 3);
        end
        tblDatos.Data = M;
    end

    function agregarFila(~, ~)
        M = tblDatos.Data;
        if isempty(M)
            nuevaFila = [0, 18, 18, 18, 18, 0];
        else
            dt_est = 1;
            if size(M, 1) >= 2
                dt_est = M(end, 1) - M(end-1, 1);
            end
            nuevaFila = [M(end, 1) + dt_est, 0, 0, 0, 0, 0];
        end
        tblDatos.Data = [M; nuevaFila];
    end

    function eliminarFila(~, ~)
        M = tblDatos.Data;
        if size(M, 1) > 1
            tblDatos.Data = M(1:end-1, :);
        end
    end

    function limpiarTabla(~, ~)
        M = zeros(27, 6);
        M(:, 1) = (0:26)';
        tblDatos.Data = M;
    end

    function ejecutarSimulacion(~, ~)
        actualizarEstadisticasTabla();
        M = tblDatos.Data;

        % Filtrar filas válidas (donde haya datos no nulos)
        validas = ~isnan(M(:, 1)) & ~isnan(M(:, 5));
        M = M(validas, :);

        if size(M, 1) < 2
            uialert(fig, 'Ingresa al menos 2 registros en la tabla.', 'Datos insuficientes');
            return;
        end

        % Leer parámetros geométricos y convertir a SI (metros)
        DT = edtDT.Value / 100;     % cm -> m
        do = edtDo.Value / 1000;    % mm -> m
        g  = edtG.Value;
        Cd_teo = edtCd.Value;

        AT = (pi/4) * DT^2;
        Ao = (pi/4) * do^2;

        t_exp     = M(:, 1);
        h_exp_m   = M(:, 5) / 100;  % Promedio cm -> m
        std_exp_m = M(:, 6) / 100;  % Desviación estándar cm -> m

        h0 = h_exp_m(1);
        t_vac_exp = t_exp(end);

        if h0 <= 0
            uialert(fig, 'La altura inicial h(0) debe ser mayor a 0 cm.', 'Error en datos');
            return;
        end

        % Limpiar gráfica anterior
        cla(ax);
        hold(ax, 'on');

        % Graficar datos experimentales con barras de error
        errorbar(ax, t_exp, h_exp_m*100, std_exp_m*100, 'ko', ...
            'MarkerFaceColor', 'k', 'MarkerSize', 5, 'DisplayName', 'Experimental (\pm 1 DE)');

        % TAREA 1.1 Y 1.2: RK4 para ht = 2, 0.5 y 0.1 s vs Solución Analítica
        pasos = [2, 0.5, 0.1];
        colores = {'r--', 'b-.', 'g-'};
        lineasTexto = {};

        t_vac_teo = (2 * AT * sqrt(h0)) / (Cd_teo * Ao * sqrt(2 * g));
        lineasTexto{end+1} = sprintf('=== TIEMPOS DE VACIADO (h0 = %.1f cm) ===', h0*100);
        lineasTexto{end+1} = sprintf('Tiempo vaciado teórico (Cd = %.2f): %.2f s', Cd_teo, t_vac_teo);
        lineasTexto{end+1} = sprintf('Tiempo vaciado experimental:        %.2f s', t_vac_exp);
        lineasTexto{end+1} = '';
        lineasTexto{end+1} = '=== CONVERGENCIA RK4 VS SOLUCIÓN ANALÍTICA (TAREA 1.2) ===';

        for idx = 1:length(pasos)
            ht = pasos(idx);
            [t_rk, h_rk] = resolver_rk4_tanque(h0, ht, Cd_teo, Ao, AT, g);

            % Solución analítica exacta (Ec. 5)
            h_ana = max(0, (sqrt(h0) - ((Cd_teo * Ao * sqrt(2*g)) / (2*AT)) .* t_rk).^2);

            % Error relativo porcentual verdadero Et
            idx_val = h_ana > 1e-4;
            Et = abs((h_ana(idx_val) - h_rk(idx_val)) ./ h_ana(idx_val)) * 100;

            lineasTexto{end+1} = sprintf('Paso ht = %.1f s -> Error relativo verdadero medio Et: %.5f %%', ...
                ht, mean(Et));

            plot(ax, t_rk, h_rk*100, colores{idx}, 'LineWidth', 1.5, ...
                'DisplayName', sprintf('RK4 Teórico (ht = %.1f s)', ht));
        end

        % TAREA 1.3: Calibración de Cd_real minimizando RMSE
        funcion_rmse = @(Cd_p) calcular_rmse(Cd_p, t_exp, h_exp_m, h0, Ao, AT, g);
        Cd_real = fminbnd(funcion_rmse, 0.05, 1.0);
        rmse_min = funcion_rmse(Cd_real);

        [t_cal, h_cal] = resolver_rk4_tanque(h0, 0.1, Cd_real, Ao, AT, g);
        plot(ax, t_cal, h_cal*100, 'm-', 'LineWidth', 2, ...
            'DisplayName', sprintf('RK4 Calibrado (Cd_{real} = %.3f)', Cd_real));

        lineasTexto{end+1} = '';
        lineasTexto{end+1} = '=== CALIBRACIÓN EXPERIMENTAL (TAREA 1.3) ===';
        lineasTexto{end+1} = sprintf('Coeficiente calibrado Cd_real: %.4f', Cd_real);
        lineasTexto{end+1} = sprintf('RMSE mínimo alcanzado:         %.4f m (%.2f cm)', rmse_min, rmse_min*100);

        legend(ax, 'Location', 'northeast');
        hold(ax, 'off');

        % Mostrar reporte en el cuadro de texto
        txtResultados.Value = lineasTexto;
    end
end

%% 3. ALGORITMO RK4 PROPIO Y FUNCIÓN OBJETIVO RMSE
function [t, h] = resolver_rk4_tanque(h0, ht, Cd, Ao, AT, g)
    f = @(h_val) -Cd * (Ao / AT) * sqrt(2 * g * max(0, h_val));
    t(1) = 0;
    h(1) = h0;
    i = 1;

    while h(i) > 0
        k1 = f(h(i));
        k2 = f(h(i) + 0.5 * ht * k1);
        k3 = f(h(i) + 0.5 * ht * k2);
        k4 = f(h(i) + ht * k3);

        h_sig = h(i) + (ht / 6) * (k1 + 2*k2 + 2*k3 + k4);

        if h_sig <= 0
            t(i+1) = t(i) + ht;
            h(i+1) = 0;
            break;
        end

        t(i+1) = t(i) + ht;
        h(i+1) = h_sig;
        i = i + 1;
    end
end

function error_rmse = calcular_rmse(Cd, t_exp, h_exp, h0, Ao, AT, g)
    [t_sim, h_sim] = resolver_rk4_tanque(h0, 0.1, Cd, Ao, AT, g);
    h_interp = interp1(t_sim, h_sim, t_exp, 'linear', 0);
    error_rmse = sqrt(mean((h_exp - h_interp).^2));
end
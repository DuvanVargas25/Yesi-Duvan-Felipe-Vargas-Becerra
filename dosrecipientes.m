function dosrecipientes()
clear; clc; close all;
    %% 1. INTERFAZ GRÁFICA PARA SISTEMA DE DOS TANQUES EN CASCADA (ETAPA 2)
    fig = uifigure('Name', 'Etapa 2: Sistema de Dos Tanques en Cascada - RK4 Vectorial', ...
        'Position', [100, 80, 1200, 680], 'Color', [0.96, 0.97, 0.98]);

    % --- PANEL IZQUIERDO: PARÁMETROS DEL SISTEMA ACOPLADO ---
    pnlIzq = uipanel(fig, 'Title', '1. Parámetros Físicos y Calibrados', ...
        'FontWeight', 'bold', 'FontSize', 12, ...
        'Position', [15, 15, 430, 650], 'BackgroundColor', 'w');

    % Subsección: Tanque 1 (Superior)
    uilabel(pnlIzq, 'Text', 'TANQUE 1 (SUPERIOR)', 'FontWeight', 'bold', ...
        'FontColor', [0.12, 0.35, 0.58], 'Position', [15, 595, 300, 22]);

    uilabel(pnlIzq, 'Text', 'Diámetro DT1 [cm]:', 'Position', [15, 565, 175, 22]);
    edtDT1 = uieditfield(pnlIzq, 'numeric', 'Value', 7.0, 'Limits', [0.1, 200], ...
        'Position', [210, 565, 90, 24], 'ValueChangedFcn', @actualizarValoresDerivados);

    uilabel(pnlIzq, 'Text', 'Orificio do1 [mm]:', 'Position', [15, 532, 175, 22]);
    edtDo1 = uieditfield(pnlIzq, 'numeric', 'Value', 8.0, 'Limits', [0.1, 100], ...
        'Position', [210, 532, 90, 24], 'ValueChangedFcn', @actualizarValoresDerivados);

    uilabel(pnlIzq, 'Text', 'Nivel inicial h1(0) [cm]:', 'Position', [15, 499, 175, 22]);
    edtH10 = uieditfield(pnlIzq, 'numeric', 'Value', 18.0, 'Limits', [0.1, 200], ...
        'Position', [210, 499, 90, 24]);

    uilabel(pnlIzq, 'Text', 'Cd1 (Cd_real calibrado):', 'Position', [15, 466, 175, 22], 'FontWeight', 'bold');
    edtCd1 = uieditfield(pnlIzq, 'numeric', 'Value', 0.57, 'Limits', [0.01, 1.0], ...
        'Position', [210, 466, 90, 24]);

    % Subsección: Tanque 2 (Inferior)
    uilabel(pnlIzq, 'Text', 'TANQUE 2 (INFERIOR)', 'FontWeight', 'bold', ...
        'FontColor', [0.12, 0.35, 0.58], 'Position', [15, 422, 300, 22]);

    chkIgualTanque = uicheckbox(pnlIzq, 'Text', 'Usar AT2 = AT1 (Tarea 2.2)', ...
        'Value', true, 'Position', [15, 395, 250, 22], 'ValueChangedFcn', @actualizarValoresDerivados);

    uilabel(pnlIzq, 'Text', 'Diámetro DT2 [cm]:', 'Position', [15, 365, 175, 22]);
    edtDT2 = uieditfield(pnlIzq, 'numeric', 'Value', 7.0, 'Limits', [0.1, 200], ...
        'Enable', 'off', 'Position', [210, 365, 90, 24]);

    chkRelacionDo2 = uicheckbox(pnlIzq, 'Text', 'Usar do2 = 0.7 * do1 (Tarea 2.2)', ...
        'Value', true, 'Position', [15, 332, 250, 22], 'ValueChangedFcn', @actualizarValoresDerivados);

    uilabel(pnlIzq, 'Text', 'Orificio do2 [mm]:', 'Position', [15, 302, 175, 22]);
    edtDo2 = uieditfield(pnlIzq, 'numeric', 'Value', 5.6, 'Limits', [0.1, 100], ...
        'Enable', 'off', 'Position', [210, 302, 90, 24]);

    uilabel(pnlIzq, 'Text', 'Nivel inicial h2(0) [cm]:', 'Position', [15, 269, 175, 22]);
    edtH20 = uieditfield(pnlIzq, 'numeric', 'Value', 0.0, 'Limits', [0, 200], ...
        'Position', [210, 269, 90, 24]);

    uilabel(pnlIzq, 'Text', 'Cd2 (Coef. descarga 2):', 'Position', [15, 236, 175, 22]);
    edtCd2 = uieditfield(pnlIzq, 'numeric', 'Value', 0.61, 'Limits', [0.01, 1.0], ...
        'Position', [210, 236, 90, 24]);

    uilabel(pnlIzq, 'Text', 'Altura máx. Tanque 2 [cm]:', 'Position', [15, 203, 185, 22]);
    edtH2Lim = uieditfield(pnlIzq, 'numeric', 'Value', 18.0, 'Limits', [1, 200], ...
        'Position', [210, 203, 90, 24]);

    % Subsección: Parámetros Numéricos
    uilabel(pnlIzq, 'Text', 'SIMULACIÓN RK4 VECTORIAL', 'FontWeight', 'bold', ...
        'FontColor', [0.12, 0.35, 0.58], 'Position', [15, 160, 300, 22]);

    uilabel(pnlIzq, 'Text', 'Paso de tiempo ht [s]:', 'Position', [15, 130, 175, 22]);
    edtHt = uieditfield(pnlIzq, 'numeric', 'Value', 0.1, 'Limits', [0.001, 5], ...
        'Position', [210, 130, 90, 24]);

    uilabel(pnlIzq, 'Text', 'Gravedad g [m/s²]:', 'Position', [15, 97, 175, 22]);
    edtG = uieditfield(pnlIzq, 'numeric', 'Value', 9.78, 'Limits', [1, 20], ...
        'Position', [210, 97, 90, 24]);

    % Botón ejecutar
    btnSimular = uibutton(pnlIzq, 'Text', 'SIMULAR SISTEMA EN CASCADA (RK4)', ...
        'FontWeight', 'bold', 'FontSize', 12, ...
        'BackgroundColor', [0.12, 0.35, 0.58], 'FontColor', 'w', ...
        'Position', [15, 20, 400, 42], 'ButtonPushedFcn', @ejecutarEtapa2);

    % --- PANEL DERECHO: GRÁFICA ACOPLADA Y ANÁLISIS DE PICO ---
    pnlDer = uipanel(fig, 'Title', '2. Evolución Temporal de Niveles h1(t) y h2(t)', ...
        'FontWeight', 'bold', 'FontSize', 12, ...
        'Position', [460, 15, 725, 650], 'BackgroundColor', 'w');

    ax = uiaxes(pnlDer, 'Position', [20, 210, 685, 405]);
    title(ax, 'Sistema de Dos Tanques Acoplados en Cascada (RK4 Vectorial)');
    xlabel(ax, 'Tiempo t [s]', 'FontWeight', 'bold');
    ylabel(ax, 'Nivel del agua h(t) [cm]', 'FontWeight', 'bold');
    grid(ax, 'on');

    txtReporte = uitextarea(pnlDer, 'Editable', 'off', ...
        'FontName', 'Consolas', 'FontSize', 11, ...
        'Position', [20, 15, 685, 180]);

    % Sincronizar valores iniciales y correr primera simulación
    actualizarValoresDerivados();
    ejecutarEtapa2();

    %% 2. FUNCIONES DE CONTROL Y SIMULACIÓN
    function actualizarValoresDerivados(~, ~)
        if chkIgualTanque.Value
            edtDT2.Value = edtDT1.Value;
            edtDT2.Enable = 'off';
        else
            edtDT2.Enable = 'on';
        end

        if chkRelacionDo2.Value
            edtDo2.Value = round(0.7 * edtDo1.Value, 3);
            edtDo2.Enable = 'off';
        else
            edtDo2.Enable = 'on';
        end
    end

    function ejecutarEtapa2(~, ~)
        actualizarValoresDerivados();

        % Conversión de unidades a Sistema Internacional (metros)
        DT1 = edtDT1.Value / 100;
        do1 = edtDo1.Value / 1000;
        h1_0 = edtH10.Value / 100;
        Cd1 = edtCd1.Value;

        DT2 = edtDT2.Value / 100;
        do2 = edtDo2.Value / 1000;
        h2_0 = edtH20.Value / 100;
        Cd2 = edtCd2.Value;
        h2_lim = edtH2Lim.Value / 100;

        ht = edtHt.Value;
        g  = edtG.Value;

        AT1 = (pi/4) * DT1^2;
        Ao1 = (pi/4) * do1^2;
        AT2 = (pi/4) * DT2^2;
        Ao2 = (pi/4) * do2^2;

        % Llamar al solucionador RK4 vectorial (Tarea 2.1)
        [t, h1, h2] = resolver_rk4_cascada(h1_0, h2_0, ht, Cd1, Ao1, AT1, Cd2, Ao2, AT2, g);

        % Encontrar el nivel máximo h2_max y el tiempo pico t_pico (Tarea 2.2)
        [h2_max, idx_pico] = max(h2);
        t_pico = t(idx_pico);
        t_total = t(end);

        % Verificar desbordamiento respecto a la altura física del Tanque 2
        if h2_max >= h2_lim
            idx_desb = find(h2 >= h2_lim, 1, 'first');
            estadoDesborde = sprintf('¡ALERTA DE DESBORDAMIENTO! Ocurre en t = %.2f s (supera %.1f cm)', ...
                t(idx_desb), h2_lim*100);
        else
            margen = (h2_lim - h2_max) * 100;
            estadoDesborde = sprintf('Sin desbordamiento (margen libre de %.2f cm respecto a %.1f cm)', ...
                margen, h2_lim*100);
        end

        % Graficar resultados
        cla(ax);
        hold(ax, 'on');

        plot(ax, t, h1*100, 'b-', 'LineWidth', 2, 'DisplayName', 'Tanque 1 (Superior): h_1(t)');
        plot(ax, t, h2*100, 'r-', 'LineWidth', 2, 'DisplayName', 'Tanque 2 (Inferior): h_2(t)');

        % Marcar punto máximo h2_max en la gráfica
        plot(ax, t_pico, h2_max*100, 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 8, ...
            'DisplayName', sprintf('Nivel máximo h_{2,máx} = %.2f cm (t = %.2f s)', h2_max*100, t_pico));

        % Línea de referencia de altura máxima física del Tanque 2
        yline(ax, h2_lim*100, 'k--', 'LineWidth', 1.2, ...
            'DisplayName', sprintf('Borde Tanque 2 (%.1f cm)', h2_lim*100));

        legend(ax, 'Location', 'northeast');
        hold(ax, 'off');

        % Generar reporte textual
        reporte = {
            '=== PARÁMETROS DEL SISTEMA ACOPLADO (TAREA 2.2) ===', ...
            sprintf('Tanque 1: DT1 = %.2f cm | do1 = %.2f mm | Cd1 = %.4f', DT1*100, do1*1000, Cd1), ...
            sprintf('Tanque 2: DT2 = %.2f cm | do2 = %.2f mm | Cd2 = %.4f', DT2*100, do2*1000, Cd2), ...
            '', ...
            '=== RESULTADOS NUMÉRICOS RK4 VECTORIAL ===', ...
            sprintf('Nivel máximo alcanzado en Tanque 2 (h2_máx): %.2f cm (%.4f m)', h2_max*100, h2_max), ...
            sprintf('Tiempo en que ocurre el pico (t_pico):       %.2f s', t_pico), ...
            sprintf('Tiempo total de vaciado del sistema:        %.2f s', t_total), ...
            sprintf('Estado operativo Tanque 2: %s', estadoDesborde)
        };
        txtReporte.Value = reporte;
    end
end

%% 3. ALGORITMO RK4 VECTORIAL PARA EL SISTEMA DE EDOs ACOPLADAS (TAREA 2.1)
function [t, h1, h2] = resolver_rk4_cascada(h1_0, h2_0, ht, Cd1, Ao1, AT1, Cd2, Ao2, AT2, g)
    % Ecs. (6) y (7) del documento:
    % dh1/dt = -Cd1 * (Ao1/AT1) * sqrt(2*g*h1)
    % dh2/dt =  Cd1 * (Ao1/AT2) * sqrt(2*g*h1) - Cd2 * (Ao2/AT2) * sqrt(2*g*h2)
    f1 = @(y1, ~)  -Cd1 * (Ao1 / AT1) * sqrt(2 * g * max(0, y1));
    f2 = @(y1, y2)  Cd1 * (Ao1 / AT2) * sqrt(2 * g * max(0, y1)) ...
                  - Cd2 * (Ao2 / AT2) * sqrt(2 * g * max(0, y2));

    t(1)  = 0;
    h1(1) = h1_0;
    h2(1) = h2_0;
    i = 1;
    max_iter = 200000; % Protección contra bucles infinitos

    % Simular hasta que ambos tanques se vacíen (h1 <= 1e-5 y h2 <= 1e-5)
    while (h1(i) > 1e-5 || h2(i) > 1e-5) && i < max_iter
        % Pendientes k1 para ambas variables
        k1_1 = f1(h1(i), h2(i));
        k1_2 = f2(h1(i), h2(i));

        % Pendientes k2 (punto medio)
        k2_1 = f1(h1(i) + 0.5*ht*k1_1, h2(i) + 0.5*ht*k1_2);
        k2_2 = f2(h1(i) + 0.5*ht*k1_1, h2(i) + 0.5*ht*k1_2);

        % Pendientes k3 (punto medio corregido)
        k3_1 = f1(h1(i) + 0.5*ht*k2_1, h2(i) + 0.5*ht*k2_2);
        k3_2 = f2(h1(i) + 0.5*ht*k2_1, h2(i) + 0.5*ht*k2_2);

        % Pendientes k4 (extremo del intervalo)
        k4_1 = f1(h1(i) + ht*k3_1, h2(i) + ht*k3_2);
        k4_2 = f2(h1(i) + ht*k3_1, h2(i) + ht*k3_2);

        % Actualización vectorial simultánea
        h1_sig = max(0, h1(i) + (ht / 6) * (k1_1 + 2*k2_1 + 2*k3_1 + k4_1));
        h2_sig = max(0, h2(i) + (ht / 6) * (k1_2 + 2*k2_2 + 2*k3_2 + k4_2));

        t(i+1)  = t(i) + ht;
        h1(i+1) = h1_sig;
        h2(i+1) = h2_sig;
        i = i + 1;
    end
end
function dosrecipientes()
% DOSRECIPIENTES  Etapa 2: sistema de dos tanques en cascada resuelto con RK4 vectorial.
%   Ecs. (6) y (7):
%       dh1/dt = -Cd1*(Ao1/AT1)*sqrt(2*g*h1)
%       dh2/dt =  Cd1*(Ao1/AT2)*sqrt(2*g*h1) - Cd2*(Ao2/AT2)*sqrt(2*g*h2)
%   Uso: escribir  dosrecipientes  en la ventana de comandos de MATLAB.
%   Requiere MATLAB R2018a o superior.
clc; close all;

    %% 1. INTERFAZ GRÁFICA (distribución con rejillas: se adapta al tamaño de la ventana)
    colAzul  = [0.10, 0.27, 0.47];
    colFondo = [0.95, 0.96, 0.98];

    % La ventana se ajusta al tamaño de la pantalla para que el botón siempre sea visible
    scr = get(groot, 'ScreenSize');
    anchoV = min(1320, scr(3) - 60);
    altoV  = min(720,  scr(4) - 140);
    fig = uifigure('Name', 'Etapa 2: Sistema de Dos Tanques en Cascada - RK4 Vectorial', ...
        'Position', [max(10, (scr(3) - anchoV)/2), max(40, (scr(4) - altoV)/2), anchoV, altoV], ...
        'Color', colFondo);

    % Rejilla principal: encabezado arriba, controles a la izquierda, resultados a la derecha
    main = uigridlayout(fig, [2, 2]);
    main.RowHeight     = {46, '1x'};
    main.ColumnWidth   = {410, '1x'};
    main.Padding       = [14, 14, 14, 14];
    main.RowSpacing    = 12;
    main.ColumnSpacing = 14;
    main.BackgroundColor = colFondo;

    % --- Encabezado ---
    hdr = uilabel(main, 'Text', '  Sistema de dos tanques en cascada  |  RK4 vectorial (Ecs. 6 y 7)', ...
        'FontSize', 17, 'FontWeight', 'bold', 'FontColor', 'w', 'BackgroundColor', colAzul);
    hdr.Layout.Row = 1;  hdr.Layout.Column = [1, 2];

    % --- Columna izquierda: tres bloques separados + botón ---
    gIzq = uigridlayout(main, [4, 1]);
    gIzq.Layout.Row = 2;  gIzq.Layout.Column = 1;
    gIzq.RowHeight = {150, 240, 95, 44};
    gIzq.Padding = [0, 0, 0, 0];
    gIzq.RowSpacing = 10;
    gIzq.Scrollable = 'on';   % respaldo: si la pantalla es muy pequeña, aparece barra de desplazamiento
    gIzq.BackgroundColor = colFondo;

    % ===== Bloque 1: Tanque 1 (superior) =====
    p1 = uipanel(gIzq, 'Title', 'Tanque 1 (superior)', 'FontWeight', 'bold', ...
        'FontSize', 13, 'BackgroundColor', 'w', 'ForegroundColor', colAzul);
    g1 = nuevaRejilla(p1, 4);
    edtDT1 = campo(g1, 1, 'Diámetro DT1 [cm]',        7.0,  [0.1, 200], false);
    edtDo1 = campo(g1, 2, 'Orificio do1 [mm]',        8.0,  [0.1, 100], false);
    edtH10 = campo(g1, 3, 'Nivel inicial h1(0) [cm]', 18.0, [0.1, 200], false);
    edtCd1 = campo(g1, 4, 'Cd1 (Cd real calibrado)',  0.57, [0.01, 1],  true);

    % ===== Bloque 2: Tanque 2 (inferior) =====
    p2 = uipanel(gIzq, 'Title', 'Tanque 2 (inferior)', 'FontWeight', 'bold', ...
        'FontSize', 13, 'BackgroundColor', 'w', 'ForegroundColor', colAzul);
    g2 = nuevaRejilla(p2, 7);
    chkIgualTanque = casilla(g2, 1, 'Usar AT2 = AT1 (Tarea 2.2)');
    edtDT2 = campo(g2, 2, 'Diámetro DT2 [cm]',         7.0,  [0.1, 200], false);
    chkRelacionDo2 = casilla(g2, 3, 'Usar do2 = 0.7 * do1 (Tarea 2.2)');
    edtDo2 = campo(g2, 4, 'Orificio do2 [mm]',         5.6,  [0.1, 100], false);
    edtH20 = campo(g2, 5, 'Nivel inicial h2(0) [cm]',  0.0,  [0, 200],   false);
    edtCd2 = campo(g2, 6, 'Cd2 (coef. de descarga 2)', 0.61, [0.01, 1],  false);
    edtH2Lim = campo(g2, 7, 'Altura máx. Tanque 2 [cm]', 18.0, [1, 200], false);
    edtDT2.Enable = 'off';
    edtDo2.Enable = 'off';

    % ===== Bloque 3: Simulación RK4 vectorial =====
    p3 = uipanel(gIzq, 'Title', 'Simulación RK4 vectorial', 'FontWeight', 'bold', ...
        'FontSize', 13, 'BackgroundColor', 'w', 'ForegroundColor', colAzul);
    g3 = nuevaRejilla(p3, 2);
    edtHt = campo(g3, 1, 'Paso de tiempo ht [s]', 0.1,  [0.001, 5], false);
    edtG  = campo(g3, 2, 'Gravedad g [m/s²]',     9.78, [1, 20],    false);

    % ===== Botón ejecutar =====
    btnSimular = uibutton(gIzq, 'Text', 'SIMULAR SISTEMA EN CASCADA (RK4)', ...
        'FontWeight', 'bold', 'FontSize', 13, ...
        'BackgroundColor', colAzul, 'FontColor', 'w');
    btnSimular.ButtonPushedFcn = @ejecutarEtapa2;

    % Callbacks de los campos que dependen de otros
    edtDT1.ValueChangedFcn = @actualizarValoresDerivados;
    edtDo1.ValueChangedFcn = @actualizarValoresDerivados;
    chkIgualTanque.ValueChangedFcn = @actualizarValoresDerivados;
    chkRelacionDo2.ValueChangedFcn = @actualizarValoresDerivados;

    % --- Columna derecha: gráfica (arriba, grande) y resultados (abajo) ---
    gDer = uigridlayout(main, [2, 1]);
    gDer.Layout.Row = 2;  gDer.Layout.Column = 2;
    gDer.RowHeight = {'2.3x', '1x'};
    gDer.Padding = [0, 0, 0, 0];
    gDer.RowSpacing = 12;
    gDer.BackgroundColor = colFondo;

    pnlGraf = uipanel(gDer, 'Title', 'Evolución temporal de los niveles h1(t) y h2(t)', ...
        'FontWeight', 'bold', 'FontSize', 13, 'BackgroundColor', 'w', 'ForegroundColor', colAzul);
    gG = uigridlayout(pnlGraf, [1, 1]);
    gG.Padding = [10, 10, 10, 10];
    gG.BackgroundColor = 'w';
    ax = uiaxes(gG);
    ax.FontSize = 12;
    ax.Box = 'on';
    title(ax, 'Sistema de dos tanques acoplados en cascada (RK4 vectorial)');
    xlabel(ax, 'Tiempo t [s]', 'FontWeight', 'bold');
    ylabel(ax, 'Nivel del agua h(t) [cm]', 'FontWeight', 'bold');
    grid(ax, 'on');

    pnlRes = uipanel(gDer, 'Title', 'Resultados y análisis de pico (Tarea 2.2)', ...
        'FontWeight', 'bold', 'FontSize', 13, 'BackgroundColor', 'w', 'ForegroundColor', colAzul);
    gR = uigridlayout(pnlRes, [1, 1]);
    gR.Padding = [10, 10, 10, 10];
    gR.BackgroundColor = 'w';
    txtReporte = uitextarea(gR, 'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 12);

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

        plot(ax, t, h1*100, 'b-', 'LineWidth', 2, 'DisplayName', 'Tanque 1 (superior): h_1(t)');
        plot(ax, t, h2*100, 'r-', 'LineWidth', 2, 'DisplayName', 'Tanque 2 (inferior): h_2(t)');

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

%% 3. FUNCIONES AUXILIARES DE INTERFAZ
function g = nuevaRejilla(parent, nFilas)
    % Rejilla de 2 columnas: etiqueta a la izquierda, campo numérico alineado a la derecha
    g = uigridlayout(parent, [nFilas, 2]);
    g.ColumnWidth = {'1x', 110};
    g.RowHeight = repmat({24}, 1, nFilas);
    g.Padding = [12, 6, 12, 6];
    g.RowSpacing = 5;
    g.BackgroundColor = 'w';
end

function ef = campo(g, fila, texto, valor, limites, negrita)
    % Crea la pareja etiqueta + campo numérico en la fila indicada
    lbl = uilabel(g, 'Text', texto);
    lbl.Layout.Row = fila;  lbl.Layout.Column = 1;
    if negrita
        lbl.FontWeight = 'bold';
    end
    ef = uieditfield(g, 'numeric', 'Value', valor, 'Limits', limites, ...
        'HorizontalAlignment', 'right');
    ef.Layout.Row = fila;  ef.Layout.Column = 2;
end

function chk = casilla(g, fila, texto)
    % Casilla de verificación que ocupa el ancho completo de la fila
    chk = uicheckbox(g, 'Text', texto, 'Value', true);
    chk.Layout.Row = fila;  chk.Layout.Column = [1, 2];
end

%% 4. ALGORITMO RK4 VECTORIAL PARA EL SISTEMA DE EDOs ACOPLADAS (TAREA 2.1)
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

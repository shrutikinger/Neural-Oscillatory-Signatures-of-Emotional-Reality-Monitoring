%% FIGURE 5.S2: Time-frequency representations of oscillatory activity of incorrect trials during the encoding phase, recorded from the frontal scalp region
% -------------------------------------------------------------------------
% This script reproduces Figure 5.S2. from the manuscript and completes:
%   - Condition-specific visualization 
%   - Figure export (300 dpi)
%
%
% REQUIREMENTS:
%   - MATLAB (R2025b or later)
%   - Figure5_S2.mat & brewermap.m in current directory 
%
% OUTPUT:
%   - Figure replicating Figure 5.S2.
%
% DATE:  19 November 2026

clc
close all
clearvars

%% --------------------------- LOAD DATA -------------------------------

load Figure5_S2

%% --------------------------- FIGURE SETUP -------------------------------



toi_idx = times >= 0 & times <= 5000;

max_clim = max(abs(mean_ERSP(:)), [], 'omitnan');
[~, idx0] = min(abs(times - 0));
[~, end_idx] = max(times);

closest0 = times(idx0);
closest_endidx = times(end_idx);
all_freqs = find(freqs>=4 & freqs<=80);

figure('Position', [100, 100, 800, 700]);
t = tiledlayout(3,2, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');
left_idx  = 1;
right_idx = 2;

conditions = {'prcp_Af','prcp_Neu','prcp_Hpy', ...
    'img_Af','img_Neu','img_Hpy'};

titles = { ...
    'A) Perception Afraid', ...
    'C) Perception Neutral', ...
    'E) Perception Happy', ...
    'B) Imagery Afraid', ...
    'D) Imagery Neutral', ...
    'F) Imagery Happy'};
for fig = 1:6

    current_name = conditions{fig};
    if contains(current_name, 'prcp', 'IgnoreCase', true)

        plot_pos = left_idx;
        left_idx = left_idx + 2;

    elseif contains(current_name, 'img', 'IgnoreCase', true)

        plot_pos = right_idx;
        right_idx = right_idx + 2;

    end

    ax = nexttile(plot_pos);
    

    imagesc(times(toi_idx), freqs(all_freqs), mean_ERSP(all_freqs,toi_idx,fig))
    
    % Frequency bands: Beta; Gamma
    bands = [
        13 30;
        31 80];


    band_names = {'Beta'; 'Gamma'};
    bandColors = [
        0 0 0;
        0 0 0]; 

    for b = 1:size(bands,1)

        y_start  = bands(b,1);
        y_height = bands(b,2) - bands(b,1);

        rectangle('Position', ...
            [closest0, y_start, closest_endidx-closest0, y_height], ...
            'EdgeColor', bandColors(b,:), ...
            'LineWidth', 1.5, ...
            'LineStyle', ':');



        if b == 1
            x_pos = closest0 + 3900;  % Beta position
            y_pos = y_start + y_height/2;
        elseif b == 2
            x_pos = closest0 + 3700;  % Gamma position
            y_pos = y_start + y_height/2;
        end

        text(x_pos, y_pos, ...
            band_names{b}, ...
            'Color', bandColors(b,:), ...
            'FontSize', 11, ...
            'FontWeight', 'bold', ...
            'VerticalAlignment', 'middle', ...
            'HorizontalAlignment', 'left');

    end

    axis xy
    ax = gca;


   

    % X-axis label only bottom row
    if ismember(plot_pos, [5 6])
        xlabel('Time relative to stimulus onset (ms)','FontSize',11)
    end

    % Y-axis label only left column
    if ismember(plot_pos, [1 3 5])
        ylabel('Frequency (Hz)','FontSize',11)
    end
   
    ax.LineWidth = 1.5
    title(titles{fig},FontSize=14)
    ax.TickDir = "out"
    clim([-max_clim max_clim])
    
    colormap(brewermap([], '-RdBu'));
    if ismember(plot_pos, [2 4 6])



        cb = colorbar;
        cb.Label.String = 'Power (dB)';
        cb.Label.Rotation = 270;
        cb.Label.FontSize = 11;
       
    end
    box off


end

%% ===================== SAVE FIGURE (300 DPI) ============================
exportgraphics(gcf,'Figure5.S2.tiff','Resolution',300)


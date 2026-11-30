%% FIGURE 5.S6: Time-frequency representations of oscillatory activity of incorrect trials during the retrieval phase, recorded from the occipital scalp region
% -------------------------------------------------------------------------
% This script reproduces Figure 5.S6 from the manuscript and completes:
%   - Condition-specific visualization 
%   - Figure export (300 dpi)
%
%
% REQUIREMENTS:
%   - MATLAB (R2025b or later)
%   - Statistics and Machine Learning Toolbox 
%   - Figure5_S6.mat & brewermap.m in current directory for plotting colors
%
% OUTPUT:
%   - Figure replicating Figure 5.S6
%
% DATE:  19 November 2026

clc
close all
clearvars 

%% --------------------------- LOAD DATA -------------------------------

load Figure5_S6

%% --------------------------- FIGURE SETUP -------------------------------

% load times.mat
% load freqs.mat

all_freqs = find(freqs>=4 & freqs<=80);
max_clim = max(abs(mean_ERSP(:)), [], 'omitnan');

[~, idx_start] = min(abs(times - 300));
[~, idx_end] = min(abs(times - 800));
[~, idx3000] = min(abs(times - 3000));
closest300 = times(idx_start);
closest800 = times(idx_end);
closest3000 = times(idx3000);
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

figure('Position', [100, 100, 800, 700]);

hold on
t = tiledlayout(3,2, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');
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

    imagesc(times, freqs(all_freqs), mean_ERSP(all_freqs,:,fig))
    

    forest_green = [0.13 0.55 0.13];
    axis xy
   
    xline(mean_RT(fig),'Color',forest_green, LineWidth=2,LineStyle='-.')
    xline(0,'k',LineWidth=2,LineStyle='-.')

      % Frequency bands
    bands = [
             12 30
             31 80];

    bandColors = [
        0 0 0
        0 0 0];   

    band_names = {'Beta', 'Gamma'}

    for b = 1:size(bands,1)

        y_start  = bands(b,1);
        y_height = bands(b,2) - bands(b,1);

        rectangle('Position', ...
            [closest300, y_start, closest800-closest300, y_height], ...
            'EdgeColor', bandColors(b,:), ...
            'LineWidth', 1.5, ...
            'LineStyle', ':');


        if b == 1
            x_pos = closest300+100 ;  % Beta position
            y_pos = y_start + y_height/2;
        elseif b == 2
            x_pos = closest300 ;  % Gamma position
            y_pos = y_start + y_height/2;
        end

        text(x_pos, y_pos, ...
            band_names{b}, ...
            'Color', bandColors(b,:), ...
            'FontSize', 10, ...
            'FontWeight', 'bold', ...
            'VerticalAlignment', 'middle', ...
            'HorizontalAlignment', 'left');

    end
     title(titles{fig}, 'Interpreter', 'none','FontSize',14)

    ax= gca

    % X-axis label only bottom row
    if ismember(plot_pos, [5 6])
        xlabel('Time relative to stimulus onset (ms)','FontSize',11)
    end

    % Y-axis label only left column
    if ismember(plot_pos, [1 3 5])
        ylabel('Frequency (Hz)','FontSize',11)
    end
    ax.LineWidth = 1.5
 
    ax.TickDir = "out"

    clim([-max_clim max_clim])
    colormap(brewermap([], '-RdBu'));

    if ismember(plot_pos, [2 4 6])



        cb = colorbar;
        
        clim([-6 6])
        cb.Ticks = -6:2:6;
        cb.Label.String = 'Power (dB)';
        cb.Label.Rotation = 270;
        cb.Label.FontSize = 11;
      
    end
    box off

   
    xlim([times(1) closest3000])

end
hold off


%% ===================== SAVE FIGURE (300 DPI) ============================
exportgraphics(gcf,'Figure5.S6.tiff','Resolution',300)


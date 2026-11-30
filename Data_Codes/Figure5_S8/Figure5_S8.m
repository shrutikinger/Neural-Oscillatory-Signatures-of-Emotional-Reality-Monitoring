%% FIGURE 5.S8: Time-frequency representations of oscillatory activity of incorrect trials during the retrieval phase, recorded from the frontal scalp region
% -------------------------------------------------------------------------
% This script reproduces Figure 5.S8 from the manuscript and completes:
%   - Condition-specific visualization 
%   - Figure export (300 dpi)
%
%
% REQUIREMENTS:
%   - MATLAB (R2025b or later)
%   - Statistics and Machine Learning Toolbox 
%   - .mat file: 'P%_retrieval_data.mat', 'times.mat',...
%                'freqs.mat', 'labels.mat', 'incorrRT_all.mat'
%                 in current directory% 
% [check participant ids of .mat files: P1, P2, P3,P4, P6, P6, P7, P8, P9, P10, P11, P12, P13, 
% P14, P15, P16, P17, P18, P19, P20, P21, P22, P23, P24, P26, P27]
%   - .m file: brewermap.m in current directory for plotting colors
%
% OUTPUT:
%   - Figure replicating Figure 5.S8
%
% DATE:  19 November 2026

clc
close all
clearvars 

%% --------------------------- LOAD DATA -------------------------------

cd Figure5_S8
participants = [1:3 5:15 17:24 26:27];

conditions = {'prcp_Af','prcp_Neu','prcp_Hpy', ...
    'img_Af','img_Neu','img_Hpy'};


load labels.mat
load incorrRT_all.mat

selected_labels = {'Fp1', 'AF7', 'AF3', 'AFz', 'F3', 'F5',...
    'F1', 'Fz', 'FC3', 'FC1',  'FC4', 'FC2',...
    'F6', 'F4', 'F2', 'AF8', 'AF4', 'Fp2'};


chan_idx = find(ismember(lower(labels), lower(selected_labels)));

nParticipants = numel(participants);
nConditions   = numel(conditions);
nChans = numel(chan_idx);

% Get dimensions from first participant
S = load(sprintf('P%d_retrieval_data.mat', participants(1)), 'meanERSP_chanwise');

first_ersp = S.meanERSP_chanwise.(conditions{1});

[nFreq, nTime, nTotalChans] = size(first_ersp);


all_ERSP_across_chans = nan( ...
    nFreq, nTime, nParticipants, nConditions);

% ---------------------------------------------------------
% Load ERSP for every participant and condition
% ---------------------------------------------------------

for subj = 1:nParticipants

    p = participants(subj);

    file = sprintf('P%d_retrieval_data.mat', p);

    S = load(file, 'meanERSP_chanwise');


    for cond = 1:nConditions


        current_ersp = S.meanERSP_chanwise.(conditions{cond});

        
        selected_ersp = current_ersp(:,:,chan_idx);

        mean_selected_chans = mean(selected_ersp, 3, 'omitnan');

        all_ERSP_across_chans(:,:,subj,cond) = ...
            mean_selected_chans;

       


    end

end



% ---------------------------------------------------------
% Average across participants
% ---------------------------------------------------------


mean_ERSP = mean(all_ERSP_across_chans, 3, 'omitnan');
mean_RT = mean(incorrRT_all,1,'omitnan')*1000;

%% --------------------------- FIGURE SETUP -------------------------------

load times.mat
load freqs.mat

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
for fig = 1:nConditions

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
        
        clim([-4 4])
        cb.Ticks = -4:2:4;
        cb.Label.String = 'Power (dB)';
        cb.Label.Rotation = 270;
        cb.Label.FontSize = 11;
      
    end
    box off

   
    xlim([times(1) closest3000])

end
hold off


%% ===================== SAVE FIGURE (300 DPI) ============================
exportgraphics(gcf,'Figure5.S8.tiff','Resolution',300)


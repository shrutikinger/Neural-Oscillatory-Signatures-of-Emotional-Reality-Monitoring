%% FIGURE 5.S1.: N170 ERP
% -------------------------------------------------------------------------
% This script reproduces Figure 5.S1. from the manuscript and completes:
%   - Condition-specific visualization 
%   - Figure export (300 dpi)
%
%
% REQUIREMENTS:
%   - MATLAB (R2025b or later)
%   - .mat file: 'Figure5_S1.mat', 
%
% OUTPUT:
%   - Figure replicating Figure 5.S1
%
% DATE:  19 November 2026

clc
close all
clearvars

%% --------------------------- LOAD DATA -------------------------------

load Figure5_S1.mat

%% --------------------------- FIGURE SETUP -------------------------------


figure('Position',[100 100 600 600]);

hold on


colors = [228 174 44
    77 82 82
    64  176 166] / 255;

for cond = 1:3

    plot(plot_times,mean_ERP(cond,:), ...
         'LineWidth', 3, ...
         'LineStyle','-','Color',colors(cond,:));

end

for cond = 4:6

    plot(plot_times,mean_ERP(cond,:), ...
         'LineWidth', 3, ...
         'LineStyle',':','Color',colors(cond-3,:));

end

yline(0, '--k');

xlabel('Time (ms)','FontSize',16);
ylabel('Amplitude (\muV)','FontSize',16);

legend( ...
    {'Perception Afraid', ...
     'Perception Neutral', ...
     'Perception Happy', ...
     'Imagery Afraid', ...
     'Imagery Neutral', ...
     'Imagery Happy'}, ...
    'Location','best');

box off
set(gca,'TickDir','out','LineWidth',1.5);



hold off

%% ===================== SAVE FIGURE (300 DPI) ============================
exportgraphics(gcf, 'Figure5.S1.tif', 'Resolution', 300);
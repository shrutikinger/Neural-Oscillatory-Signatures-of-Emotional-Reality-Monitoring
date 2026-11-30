%% FIGURE 5.5.: Scatter plots & Statistical Analysis: 
% Encoding Phase (Frontal region): Items Correctly Encoded and Subsequently Correctly Retrieved
% -------------------------------------------------------------------------
% This script reproduces Figure 5.5. from the manuscript and completes:
%   - Condition-specific visualization 
%   - Figure export (300 dpi)
%
%
% REQUIREMENTS:
%   - MATLAB (R2025b or later)
%   - .mat file: 'Figure5_5.mat' in current directory for Linear Mixed Effects Model 
%     statistical analysis for Gamma-Beta coupling
%
% OUTPUT:
%   - Figure replicating Figure 5.5
%   - Statistical Analysis provided in Table 5.S3 (stored as *.csv file)

% DATE:  19 November 2026


clc
close all
clearvars

%% ===================== Load Data & Build Long Format Table============================


load Figure5_5.mat

anx = anxiety_score(:);
condFields = fieldnames(ERSP_gamma);
nCond = length(condFields);
nP = 24;
tRows = nP * nCond;

sub_col = cell(tRows, 1);
anx_col = zeros(tRows, 1);
src_col = cell(tRows, 1);
emo_col = cell(tRows, 1);
gam_col = zeros(tRows, 1);
bet_col = zeros(tRows, 1);

rowIdx = 1;
for c = 1:nCond
    fN = condFields{c};
    lN = lower(fN);

    if contains(lN, {'prcp', 'perc', 'perception'})
        sV = 'Perceived';
    else
        sV = 'Imagined';
    end

    if contains(lN, 'af')
        eV = 'Afraid';
    elseif contains(lN, {'ne', 'neu'})
        eV = 'Neutral';
    else
        eV = 'Happy';
    end

    mG = mean(ERSP_gamma.(fN), 2, 'omitnan');
    mB = mean(ERSP_beta.(fN), 2, 'omitnan');

    for s = 1:nP
        sub_col{rowIdx} = sprintf('P%02d', s);
        anx_col(rowIdx) = anx(s);
        src_col{rowIdx} = sV;
        emo_col{rowIdx} = eV;
        gam_col(rowIdx) = mG(s);
        bet_col(rowIdx) = mB(s);
        rowIdx = rowIdx + 1;
    end
end

varNames = {'Participant','Anxiety','Source','Emotion','Gamma','Beta'};
T = table(sub_col, anx_col, src_col, emo_col, gam_col, bet_col, ...
    'VariableNames', varNames);

T.Source = reordercats(categorical(T.Source), {'Perceived','Imagined'});
T.Emotion = reordercats(categorical(T.Emotion), {'Neutral','Happy','Afraid'});
T.Participant = categorical(T.Participant);

%% ===================== Cell-Wise 2.5 SD Winsorization ============================

T.G_Win = T.Gamma;
T.B_Win = T.Beta;
uS = unique(T.Source);
uE = unique(T.Emotion);

for s = 1:length(uS)
    for e = 1:length(uE)
        m = (T.Source == uS(s)) & (T.Emotion == uE(e));
        gM = mean(T.Gamma(m)); gS = std(T.Gamma(m));
        bM = mean(T.Beta(m));  bS = std(T.Beta(m));

        T.G_Win(m) = min(max(T.Gamma(m), gM - 2.5*gS), gM + 2.5*gS);
        T.B_Win(m) = min(max(T.Beta(m),  bM - 2.5*bS), bM + 2.5*bS);
    end
end

%% ===================== Assumption Checks for LME model fitting ============================

[~, p_norm, stat_norm] = lillietest(T.G_Win);

cG = categorical(strcat(string(T.Source), '_', string(T.Emotion)));
uG = unique(cG);
LDev = zeros(height(T), 1);
for g = 1:length(uG)
    gm = (cG == uG(g));
    LDev(gm) = abs(T.G_Win(gm) - mean(T.G_Win(gm)));
end
[~, aT_lev] = anova1(LDev, cG, 'off');
p_lev = aT_lev{2, 6};
F_lev = aT_lev{2, 5};
df1_l = aT_lev{2, 3};
df2_l = aT_lev{3, 3};

tVar = 'G_Win';
tApplied = 'None (Winsorized Raw)';
hAdj = false;

if p_lev < 0.05
    T.G_Src = sqrt(T.G_Win + abs(min(T.G_Win)) + 1);
    LDevS = zeros(height(T), 1);
    for g = 1:length(uG)
        gm = (cG == uG(g));
        LDevS(gm) = abs(T.G_Src(gm) - mean(T.G_Src(gm)));
    end
    [~, aT_s] = anova1(LDevS, cG, 'off');
    if aT_s{2, 6} >= 0.05
        tVar = 'G_Src';
        tApplied = 'Square Root';
    else
        hAdj = true;
    end
end

T.Anxiety_C = T.Anxiety - mean(T.Anxiety, 'omitnan');
T.Beta_C = T.B_Win - mean(T.B_Win, 'omitnan');

%% ===================== LME Model Fitting ============================

f_str = [tVar ' ~ Beta_C * Source * Emotion * Anxiety_C + (1 | Participant)'];
lme = fitlme(T, f_str, 'DummyVarCoding', 'reference');


%% ===================== Extract Fixed Effects & Two-Tier Corrections ============================


[~, rMSE, sR] = covarianceParameters(lme);
rStd = sqrt(rMSE);
subjStd = sR{1}.Estimate(1);
cN = lme.CoefficientNames;
nC = length(cN);

if hAdj
    [~, ~, rS] = fixedEffects(lme, 'CovarianceMethod', ...
        'robust-White', 'DFMethod', 'Satterthwaite');
    b_Est = lme.Coefficients.Estimate;
    b_SE  = rS.SE;
    b_t   = rS.tStat;
    b_DF  = rS.DF;
    b_p   = rS.pValue;
    aT    = anova(lme, 'DFMethod', 'Satterthwaite');
else
    b_Est = lme.Coefficients.Estimate;
    b_SE  = lme.Coefficients.SE;
    b_t   = lme.Coefficients.tStat;
    b_DF  = lme.Coefficients.DF;
    b_p   = lme.Coefficients.pValue;
    aT    = anova(lme);
end
nA = height(aT);

% Tier 1 (Primary Hypotheses) vs Tier 2 (Exploratory) for Omnibus ANOVA

idx_a_prim = [];
for k = 1:nA
    parts = strsplit(aT.Term{k}, ':');
    hasBeta = any(strcmp(parts, 'Beta_C'));
    hasSrc  = any(strcmp(parts, 'Source'));
    hasEmo  = any(strcmp(parts, 'Emotion'));
    hasAnx  = any(strcmp(parts, 'Anxiety_C'));
    if (hasBeta && hasSrc && ~hasEmo && ~hasAnx) || ...
       (hasBeta && hasSrc &&  hasEmo && ~hasAnx) || ...
       (hasBeta && hasSrc &&  hasEmo &&  hasAnx)
        idx_a_prim(end + 1) = k; %#ok<AGROW>
    end
end
idx_a_expl = setdiff(find(~strcmp(aT.Term, '(Intercept)')), idx_a_prim);

% Tier 1 (Primary Hypotheses) vs Tier 2 (Exploratory) for Coefficients
idx_c_prim = [];
for k = 1:nC
    parts = strsplit(cN{k}, ':');
    hasBeta = any(strcmp(parts, 'Beta_C'));
    hasSrc  = any(startsWith(parts, 'Source_'));
    hasEmo  = any(startsWith(parts, 'Emotion_'));
    hasAnx  = any(strcmp(parts, 'Anxiety_C'));
    if (hasBeta && hasSrc && ~hasEmo && ~hasAnx) || ...
       (hasBeta && hasSrc &&  hasEmo && ~hasAnx) || ...
       (hasBeta && hasSrc &&  hasEmo &&  hasAnx)
        idx_c_prim(end + 1) = k; 
    end
end
idx_c_expl = setdiff(find(~strcmp(cN, '(Intercept)')), idx_c_prim);

% Compute Benjamini-Hochberg FDR within each tier

fdr_c = b_p;
for grp = {idx_c_prim, idx_c_expl}
    ix = grp{1}; 
    m = length(ix);
    [sp, sI] = sort(b_p(ix));
    

    af = sp .* (m ./ (1:m)');
    for i = (m - 1):-1:1, 
        af(i) = min(af(i), af(i + 1)); 
    end
    fdr_c(ix(sI)) = min(1, af);
end

fdr_a = aT.pValue;
for grp = {idx_a_prim, idx_a_expl}
    ix = grp{1}; 
    m = length(ix);
    [sp, sI] = sort(aT.pValue(ix));
    ah = zeros(m, 1);
    

    af = sp .* (m ./ (1:m)');
    for i = (m - 1):-1:1, af(i) = min(af(i), af(i + 1)); end
    fdr_a(ix(sI)) = min(1, af);
end
m_a = length(idx_a_prim);
m_c = length(idx_c_prim);

%% ===================== Write Statistical Report & Save Data ============================


reportFile = 'Encoding Phase - Frontal Region: Items Correctly Encoded and Subsequently Correctly Retrieved.txt';
fID = fopen(reportFile, 'w');

fprintf(fID, '=== DESIGN SPECIFICATION & DIAGNOSTICS ===\n');
fprintf(fID, '* Formula: %s\n', f_str);
fprintf(fID, '* Trans: %s\n', tApplied);
fprintf(fID, '* Lilliefors Normality: LStat = %.4f, p = %.3e\n', ...
    stat_norm, p_norm);
fprintf(fID, '* Levene Variance: F(%d,%d) = %.4f, p = %.3e\n', ...
    df1_l, df2_l, F_lev, p_lev);
fprintf(fID, '* Satterthwaite Adjustments Triggered: %s\n', mat2str(hAdj));
fprintf(fID, '* Primary Family (Tier 1, m = %d Omnibus / %d Coeffs): ', ...
    m_a, m_c);
fprintf(fID, 'Source:Beta_C, Source:Emotion:Beta_C, ');
fprintf(fID, 'Source:Emotion:Anxiety_C:Beta_C\n');
fprintf(fID, '* Exploratory Family (Tier 2, m = %d Omnibus / %d Coeffs): ', ...
    length(idx_a_expl), length(idx_c_expl));
fprintf(fID, 'All remaining fixed terms\n');
fprintf(fID, '* Fit Metrics: AIC = %.2f | BIC = %.2f | ', ...
    lme.ModelCriterion.AIC, lme.ModelCriterion.BIC);
fprintf(fID, 'ResStd = %.4f | SubjID_std = %.4f\n\n', rStd, subjStd);

fprintf(fID, '=== PARAMETER COEFFICIENTS MATRIX ===\n');
fprintf(fID, '%-45s %-9s %-8s %-7s %-6s %-9s %-9s %-9s\n', ...
    'Term Name','Est','SE','tStat','DF','Raw_p','FDR_p', ...
    'Cohens_d');
for idx = 1:nC
    d = (2 * b_t(idx)) / sqrt(b_DF(idx));
    fprintf(fID, ...
        '%-45s %-9.4f %-8.4f %-7.2f %-6d %-9.2e %-9.2e %-9.3f\n', ...
        cN{idx}, b_Est(idx), b_SE(idx), b_t(idx), int32(b_DF(idx)), ...
        b_p(idx), fdr_c(idx), d);
end

fprintf(fID, '\n=== TYPE III OMNIBUS ANOVA MATRIX ===\n');
fprintf(fID, '%-35s %-9s %-4s %-7s %-9s %-9s %-9s %-7s\n', ...
    'Omnibus Term Name','FStat','DF1','Adj_DF2','Raw_p','FDR_p', ...
    'Part_Eta2');
for idx = 1:nA
    fV = aT.FStat(idx);
    d1 = aT.DF1(idx);
    d2 = aT.DF2(idx);
    eta = (fV * d1) / (fV * d1 + d2);
    fprintf(fID, ...
        '%-35s %-9.3f %-4d %-7.1f %-9.2e %-9.2e %-9.3f\n', ...
        aT.Term{idx}, fV, d1, d2, aT.pValue(idx), fdr_a(idx), ...
         eta);
end
fclose(fID);
fprintf('Saved statistical report: %s\n', reportFile);

Winsorised_Table = T;

%% ===================== Use Winsorised Table for plotting ============================


clearvars -except Winsorised_Table

idx_PrcpAf = contains(string(Winsorised_Table.Source), "Perceived") & ...
      contains(string(Winsorised_Table.Emotion), "Afraid");

idx_PrcpNeu = contains(string(Winsorised_Table.Source), "Perceived") & ...
      contains(string(Winsorised_Table.Emotion), "Neutral");

idx_PrcpHpy = contains(string(Winsorised_Table.Source), "Perceived") & ...
      contains(string(Winsorised_Table.Emotion), "Happy");


idx_ImgAf = contains(string(Winsorised_Table.Source), "Imagined") & ...
      contains(string(Winsorised_Table.Emotion), "Afraid");

idx_ImgNeu = contains(string(Winsorised_Table.Source), "Imagined") & ...
      contains(string(Winsorised_Table.Emotion), "Neutral");

idx_ImgHpy = contains(string(Winsorised_Table.Source), "Imagined") & ...
      contains(string(Winsorised_Table.Emotion), "Happy");



Beta_win_PrcpAf = Winsorised_Table.Beta_C(idx_PrcpAf,:);
Beta_win_PrcpNeu = Winsorised_Table.Beta_C(idx_PrcpNeu,:);
Beta_win_PrcpHpy = Winsorised_Table.Beta_C(idx_PrcpHpy,:);

Beta_win_ImgAf = Winsorised_Table.Beta_C(idx_ImgAf,:);
Beta_win_ImgNeu = Winsorised_Table.Beta_C(idx_ImgNeu,:);
Beta_win_ImgHpy = Winsorised_Table.Beta_C(idx_ImgHpy,:);


Gamma_win_PrcpAf = Winsorised_Table.G_Win(idx_PrcpAf,:);
Gamma_win_PrcpNeu = Winsorised_Table.G_Win(idx_PrcpNeu,:);
Gamma_win_PrcpHpy = Winsorised_Table.G_Win(idx_PrcpHpy,:);

Gamma_win_ImgAf = Winsorised_Table.G_Win(idx_ImgAf,:);
Gamma_win_ImgNeu = Winsorised_Table.G_Win(idx_ImgNeu,:);
Gamma_win_ImgHpy = Winsorised_Table.G_Win(idx_ImgHpy,:);





%% ===================== Split the data points into low anxiety and high anxiety subset ============================


anxiety_score = Winsorised_Table.Anxiety(1:24);

idx_low = find(anxiety_score<=median(anxiety_score));
idx_high = find(anxiety_score>median(anxiety_score));

% Group the condition vectors into cell arrays for looping
beta_conditions = {Beta_win_PrcpAf, Beta_win_ImgAf,Beta_win_PrcpNeu,...
    Beta_win_ImgNeu, Beta_win_PrcpHpy, Beta_win_ImgHpy};

gamma_conditions = {Gamma_win_PrcpAf, Gamma_win_ImgAf, Gamma_win_PrcpNeu,...
    Gamma_win_ImgNeu, Gamma_win_PrcpHpy, Gamma_win_ImgHpy};

xmin = min(cell2mat(beta_conditions(:)))
xmax = max(cell2mat(beta_conditions(:)))

ymin = min(cell2mat(gamma_conditions(:)))
ymax = max(cell2mat(gamma_conditions(:)))

condition_names = {'A) Perception Afraid', 'B) Imagery Afraid', 'C) Perception Neutral',...
    'D) Imagery Neutral', 'E) Perception Happy', 'F) Imagery Happy'};

%% ===================== FIGURE SETUP ============================

color_HA = [228 174 44]/255;
        
color_lA = [64 176 166]/255;

figure('Position', [100, 100, 650, 800]);
t = tiledlayout(3, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

%------Loop through each emotion/source condition------

for i = 1:6
    X = beta_conditions{i};
    Y = gamma_conditions{i};
    cond_name = condition_names{i};
    

    nexttile
    hold on;
  
    
    %------LOW ANXIETY GROUP------
    x_low = X(idx_low);
    y_low = Y(idx_low);

  
    jitter_amount = 0.005;
    x_low_jitter = x_low + jitter_amount * randn(size(x_low));
    y_low_jitter = y_low + jitter_amount * randn(size(y_low));
 
    

    %------Plot low anxiety scatter points------
    hlow = scatter(x_low_jitter, y_low_jitter,150,  '^','filled', ...
    'MarkerFaceColor', color_lA, ...  
    'MarkerEdgeColor', color_lA*0.7, ...    
    'LineWidth', 1.5, 'MarkerFaceAlpha', 0.4,...
    'DisplayName', 'Low Anxiety');

 
    
    %------HIGH ANXIETY GROUP------
   
    x_high = X(idx_high);
    y_high = Y(idx_high);

   
 
    x_high_jitter = x_high + jitter_amount * randn(size(x_high));
    y_high_jitter = y_high + jitter_amount * randn(size(y_high));
   
    %------Plot high anxiety scatter points------

    hhigh = scatter(x_high_jitter, y_high_jitter,150,  'o', 'filled', ...
    'MarkerFaceColor', color_HA, ... 
    'MarkerEdgeColor', color_HA*0.7, ...  
    'LineWidth', 1.5, 'MarkerFaceAlpha', 0.5,...
    'DisplayName', 'High Anxiety');

    h = lsline;
    set(h(1), 'Color', color_HA, 'LineWidth', 3,'LineStyle','-'); % First line for high FA
    set(h(2), 'Color',color_lA, 'LineWidth', 3,'LineStyle',":"); % Second line for low FA




    cov_low = cov(x_low_jitter, y_low_jitter);
    cov_high = cov(x_high_jitter, y_high_jitter);


   
    ax = gca; 


 
    %------Plot Formatting------
    if i == 5|| i==6
        xlabel(['Mean-centred Beta Power (dB)'], 'FontSize', 11);
    end

    if i==1 || i==3|| i==5
        ylabel(['Gamma Power (dB)'], 'FontSize', 11);
    end


    title([cond_name],'FontSize',14,'FontWeight','bold')
    ld = legend([hlow hhigh], {'Low Anxiety', 'High Anxiety'}, 'Location', 'southeast','Box','off',FontSize=11);
    lgd.ItemTokenSize = [25, 25];
    ax.LineWidth = 1.5;
    ax.TickDir = "out";

    ymin = -6
    ymax = 2
    xmin = -2
    xmax = 2

    xlim([xmin xmax])
    ylim([ymin ymax])
    xticks(xmin:1:xmax)
    yticks(ymin:1:ymax)
    hold off;

end


%% ===================== SAVE FIGURE (300 DPI) ============================
exportgraphics(gcf,'Figure5.5.tif','Resolution',300)

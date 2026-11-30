%% Behavioural Results: Accuracy
% -------------------------------------------------------------------------
% This script reproduces Behavioural results
%
%
% REQUIREMENTS:
%   - MATLAB (R2025b or later)
%   - .mat file: 'Behavioural_data.mat' in current directory
%
% OUTPUT:
%   - Behavioural Results : Type III ANOVA and Fixed-effects estimate
%
% DATE:  19 November 2026


clear; 
close all; 
clc;

%% ===================== Load Data & Build Long Format Table============================


load Behavioural_data.mat

raw_accuracy = accuracy;

raw_anxiety = anxiety_score;

numParticipants = 24;
numConditions = 6;
totalRows = numParticipants * numConditions;

sub_col = cell(totalRows, 1);
src_col = cell(totalRows, 1);
emo_col = cell(totalRows, 1);
anx_col = zeros(totalRows, 1);
acc_col = zeros(totalRows, 1);

sources = {'Perceived','Perceived','Perceived', ...
           'Imagined','Imagined','Imagined'};
emotions = {'Afraid','Neutral','Happy', ...
            'Afraid','Neutral','Happy'};

rowIdx = 1;
for c = 1:numConditions
    sV = sources{c};
    eV = emotions{c};
    for s = 1:numParticipants
        sub_col{rowIdx} = sprintf('P%02d', s);
        src_col{rowIdx} = sV;
        emo_col{rowIdx} = eV;
        anx_col(rowIdx) = raw_anxiety(s);
        acc_col(rowIdx) = raw_accuracy(s, c);
        rowIdx = rowIdx + 1;
    end
end

varNames = {'Participant','Source','Emotion','Anxiety','Accuracy'};
T = table(sub_col, src_col, emo_col, anx_col, acc_col, ...
    'VariableNames', varNames);

%% =====================Enforce Baselines & Apply 2.5 SD Winsorization============================


T.Participant = categorical(T.Participant);
T.Source  = reordercats(categorical(T.Source), {'Perceived','Imagined'});
T.Emotion = reordercats(categorical(T.Emotion), {'Neutral','Happy','Afraid'});

T.Acc_Win = T.Accuracy;
uS = unique(T.Source);
uE = unique(T.Emotion);

for s = 1:length(uS)
    for e = 1:length(uE)
        m = (T.Source == uS(s)) & (T.Emotion == uE(e));
        cellMean = mean(T.Accuracy(m), 'omitnan');
        cellStd  = std(T.Accuracy(m), 'omitnan');
        if cellStd == 0, cellStd = 1e-6; end

        gL = cellMean - 2.5 * cellStd;
        gH = cellMean + 2.5 * cellStd;
        T.Acc_Win(m) = min(max(T.Accuracy(m), gL), gH);
    end
end

%% ===================== Assumption Checks for LME model fitting ============================

[~, p_norm, stat_norm] = lillietest(T.Acc_Win);

cG = categorical(strcat(string(T.Source), '_', string(T.Emotion)));
uG = unique(cG);
LDev = zeros(height(T), 1);
for g = 1:length(uG)
    gm = (cG == uG(g));
    LDev(gm) = abs(T.Acc_Win(gm) - mean(T.Acc_Win(gm), 'omitnan'));
end
[~, aT_lev] = anova1(LDev, cG, 'off');
p_lev = aT_lev{2, 6};
F_lev = aT_lev{2, 5};
df1_l = aT_lev{2, 3};
df2_l = aT_lev{3, 3};

tVar = 'Acc_Win';
tApplied = 'None (Winsorized Raw)';
hAdj = false;

if p_lev < 0.05
    T.Acc_Src = sqrt(T.Acc_Win + abs(min(T.Acc_Win)) + 1);
    LDevS = zeros(height(T), 1);
    for g = 1:length(uG)
        gm = (cG == uG(g));
        LDevS(gm) = abs(T.Acc_Src(gm) - mean(T.Acc_Src(gm), 'omitnan'));
    end
    [~, aT_s] = anova1(LDevS, cG, 'off');
    if aT_s{2, 6} >= 0.05
        tVar = 'Acc_Src';
        tApplied = 'Square Root';
    else
        hAdj = true;
    end
end

%% ===================== LME Model Fitting ============================

f_str = [tVar ' ~ Source * Emotion * Anxiety + (1 | Participant)'];
fprintf('\n>> Fitting Behavioral Accuracy LME Model...\n');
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

% Tier 1 (Primary Hypotheses) vs Tier 2 (Exploratory) for Omnibus ANOVA:
%   1) Source
%   2) Source x Emotion
%   3) Source x Emotion x Anxiety
idx_a_prim = [];
for k = 1:nA
    parts = strsplit(aT.Term{k}, ':');
    hasSrc = any(strcmp(parts, 'Source'));
    hasEmo = any(strcmp(parts, 'Emotion'));
    hasAnx = any(strcmp(parts, 'Anxiety'));
    if (hasSrc && ~hasEmo && ~hasAnx) || ...
       (hasSrc &&  hasEmo && ~hasAnx) || ...
       (hasSrc &&  hasEmo &&  hasAnx)
        idx_a_prim(end + 1) = k; %#ok<AGROW>
    end
end
idx_a_expl = setdiff(find(~strcmp(aT.Term, '(Intercept)')), idx_a_prim);

% Tier 1 (Primary Hypotheses) vs Tier 2 (Exploratory) for Coefficients
idx_c_prim = [];
for k = 1:nC
    parts = strsplit(cN{k}, ':');
    hasSrc = any(startsWith(parts, 'Source_'));
    hasEmo = any(startsWith(parts, 'Emotion_'));
    hasAnx = any(strcmp(parts, 'Anxiety'));
    if (hasSrc && ~hasEmo && ~hasAnx) || ...
       (hasSrc &&  hasEmo && ~hasAnx) || ...
       (hasSrc &&  hasEmo &&  hasAnx)
        idx_c_prim(end + 1) = k; %#ok<AGROW>
    end
end
idx_c_expl = setdiff(find(~strcmp(cN, '(Intercept)')), idx_c_prim);

% Compute Benjamini-Hochberg FDR within each tier

fdr_c = b_p;
for grp = {idx_c_prim, idx_c_expl}
    ix = grp{1}; m = length(ix);
    [sp, sI] = sort(b_p(ix));
    
    af = sp .* (m ./ (1:m)');
    for i = (m - 1):-1:1
        af(i) = min(af(i), af(i + 1)); 
    end
    fdr_c(ix(sI)) = min(1, af);
end

fdr_a = aT.pValue;
for grp = {idx_a_prim, idx_a_expl}
    ix = grp{1}; m = length(ix);
    [sp, sI] = sort(aT.pValue(ix));
    
   
    af = sp .* (m ./ (1:m)');
    for i = (m - 1):-1:1
        af(i) = min(af(i), af(i + 1)); 
    end
    fdr_a(ix(sI)) = min(1, af);
end
m_a = length(idx_a_prim);
m_c = length(idx_c_prim);

%% ===================== Write Statistical Report & Save Data ============================



reportFile = 'LME_Behavioral_Accuracy_Validation_Report.txt';
fID = fopen(reportFile, 'w');

fprintf(fID, '=== DESIGN SPECIFICATION & DIAGNOSTICS ===\n');
fprintf(fID, '* Reference Baseline: Perceived Source / Neutral Emotion\n');
fprintf(fID, '* Formula: %s\n', f_str);
fprintf(fID, '* Trans: %s\n', tApplied);
fprintf(fID, '* Lilliefors Normality: LStat = %.4f, p = %.3e\n', ...
    stat_norm, p_norm);
fprintf(fID, '* Levene Variance: F(%d,%d) = %.4f, p = %.3e\n', ...
    df1_l, df2_l, F_lev, p_lev);
fprintf(fID, '* Satterthwaite Adjustments Triggered: %s\n', mat2str(hAdj));
fprintf(fID, '* Primary Family (Tier 1, m = %d Omnibus / %d Coeffs): ', ...
    m_a, m_c);
fprintf(fID, 'Source, Source:Emotion, Source:Emotion:Anxiety\n');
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

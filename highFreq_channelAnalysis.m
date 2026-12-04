% mcpiastra, sept 2023, revisited july 2024 and july 2025

clear; clc; close all;
addpath('path2fieldtrip/')
ft_defaults;
%
color1 = [0 1 0] * 0.6;      % Darker green
color2 = (1 - [0 1 0]) * 0.6; % Darker magenta
% read in data
folderpath = '../highFreq/';
filename = [folderpath, 'EEGfilename'];  
%% figures of GMFP without re-doing all steps

load([filename '-outputEvokedPotential.mat'])
% --- Figure size and units ---
w_cm = 4;
h_cm = 3;

fig1 = figure('Visible','on');  % set to 'off' if you don’t need to see it
set(fig1, 'Units','centimeters', ...
         'Position',[0 0 w_cm h_cm]);

% --- Paper / PDF size matches figure exactly ---
set(fig1, 'PaperUnits','centimeters', ...
         'PaperSize',[w_cm h_cm], ...
         'PaperPosition',[0 0 w_cm h_cm], ...
         'PaperPositionMode','manual');

% --- Axes with space for labels ---
ax = axes('Parent', fig1, ...
          'Units','normalized', ...
          'Position',[0.35 0.25 0.6 0.60]);  % adjust if labels are clipped

% --- Your plot ---
plot(ax, 1000*avgEP_raw.time, 1000*avgEP_raw.avg, ...
     'Color', color1, 'LineWidth', 0.5);
hold(ax, 'on');
plot(ax, 1000*avgEP_raw.time, 1000*EEG_raw_gmfp.avg, ...
     'Color', color2, 'LineWidth', 1);

xline_val = 0;  % in ms
yl = [-6000 10000];  % current y-limits
plot(ax, [xline_val xline_val], yl, '-', ...
     'Color', [0.5 0.5 0.5], 'LineWidth', 1);

xlabel(ax, 'Time (ms)');
ylabel(ax, '\muV');
ylim(ax, [-6000 10000]);
xlim(ax, [-2 10.5]);

% --- Tighten inset (optional) ---
ax.LooseInset = ax.TightInset;

% --- Font size ---
ax.FontSize = 7;  % 7–9 pt is typical for a 7 cm wide figure

% --- Export to PDF ---
print(fig1, [filename, '-EPraw.pdf'], '-dpdf', '-r0');

% for the 5.5 component

% --- Figure size and units ---
w_cm = 4;
h_cm = 3;

fig1 = figure('Visible','on');  % set to 'off' if you don’t need to see it
set(fig1, 'Units','centimeters', ...
         'Position',[0 0 w_cm h_cm]);

% --- Paper / PDF size matches figure exactly ---
set(fig1, 'PaperUnits','centimeters', ...
         'PaperSize',[w_cm h_cm], ...
         'PaperPosition',[0 0 w_cm h_cm], ...
         'PaperPositionMode','manual');

% --- Axes with space for labels ---
ax = axes('Parent', fig1, ...
          'Units','normalized', ...
          'Position',[0.35 0.25 0.6 0.60]);  % adjust if labels are clipped

% --- Your plot ---
plot(ax, 1000*avgEP_ts.time, 1000*avgEP_ts.avg, ...
     'Color', color1, 'LineWidth', 0.5);
hold(ax, 'on');
plot(ax, 1000*avgEP_ts.time, 1000*EEG_free_gmfp.avg, ...
     'Color', color2, 'LineWidth', 1);

xline_val = 5.5;  % in ms
yl = [-6000 10000];  % current y-limits
plot(ax, [xline_val xline_val], yl, '-', ...
     'Color', [0.5 0.5 0.5], 'LineWidth', 1);

xlabel(ax, 'Time (ms)');
ylabel(ax, '\muV');
ylim(ax, [-5 5]);
xlim(ax, [-2 10.5]);

% --- Tighten inset (optional) ---
ax.LooseInset = ax.TightInset;

% --- Font size ---
ax.FontSize = 7;  % 7–9 pt is typical for a 7 cm wide figure

% --- Export to PDF ---
print(fig1, [filename, '-EPfree.pdf'], '-dpdf', '-r0');

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% start of analysis

cfg            = [];
cfg.dataset    = [filename, '.edf'];
cfg.continuous = 'yes';
cfg.channel    = 'all';
data           = ft_preprocessing(cfg);

% change names of channel labels - checked
myelec_label= {'Fp1', 'Fpz', 'Fp2','F7','F3','Fz','F4','F8','FC5','FC1','FC2',...
'FC6','M1','T7','C3','Cz','C4','T8','M2','CP5','CP1','CP2','CP6','P7','P3',...
'Pz','P4','P8','POz','O1','Oz','O2','AF7','AF3','AF4','AF8','F5','F1','F2',...
'F6','FC3','FCz','FC4','C5','C1','C2','C6','CP3','CPz','CP4','P5','P1','P2',...
'P6','PO5','PO3','PO4','PO6','FT7','TP7','FT8','TP8','PO7','PO8','EMG1','EMG2','Trigger'}';

montage = [];
montage.tra      = eye(size(data.label,1));
montage.labelold = data.label;
montage.labelnew = myelec_label;

data    = ft_apply_montage(data,montage);
%%
cfg            = [];
cfg.viewmode   = 'vertical';
% cfg.channel = {'M2','M1','FC3'};
% cfg.channel = {'EEG M1-Ref1'};

ft_databrowser(cfg, data); % M2 is good!
%% basic preprocessing: reject "artifacts"
cfg        = [];
cfg.metric = 'range';  % used range bigger than 20, none are
cfg.method = 'summary'; % use by default summary method
data       = ft_rejectvisual(cfg,data); 

%% change reference to avg
cfg = [];
cfg.reref = 'yes';
cfg.refmethod = 'avg';
cfg.refchannel = 'all';
% cfg.demean        = 'yes';
data = ft_preprocessing(cfg, data);
avgref_yes = mean(data.trial{1});
t = data.time{1}(1:100:end);
figure, plot(t,avgref_yes(1:100:end))
xlabel('time (s)')
ylabel('mV')

% divide into trials

% use M2 to define trials
% check visually: 50 samples from peak to peak = 12.5 ms
chan4peaks = data.trial{1}(strcmp(data.label, 'M1'),:);

[peaks_all, locs_all] = findpeaks(chan4peaks,'MinPeakDistance',5,'MinPeakHeight',2); % 2 for most of dataset
figure, plot(chan4peaks), hold on, plot(locs_all, peaks_all, 'r+') %20Kpeaks

%%
some_locs = locs_all > 7.718e+06 & locs_all < 9.5e+06; %848

locs= locs_all(some_locs);
peaks = peaks_all(some_locs);
figure, plot(chan4peaks), hold on, plot(locs, peaks, 'r+') 

%% decide pre and post: for this I zoom in and see how many samples are between two peaks
msBefore = 2; msAfter = 10.5; 

pretrl   = msBefore*4; 
posttrl  = msAfter*4; 
trl_startstop = [];
trl_startstop(:,1) = locs-pretrl;
trl_startstop(:,2) = locs+posttrl; 


%
cfg_trl = [];
cfg_trl.trl = [trl_startstop -pretrl*ones(size(trl_startstop,1),1)];
data_trial = ft_redefinetrial(cfg_trl, data);

trl = cfg_trl.trl; %766 (only one train)

% timelock analysis
cfg = [];
cfg.preproc.demean = 'yes';
cfg.preproc.baselinewindow = [-0.0010 -0.0005]; 
cfg.covariance       = 'yes';
avgEP_raw = ft_timelockanalysis(cfg, data_trial);

% global mean field power calculation for visualization purposes

cfg = [];
cfg.method = 'amplitude';
EEG_raw_gmfp = ft_globalmeanfield(cfg, avgEP_raw);
%
figure,
plot(1000*avgEP_raw.time,1000*avgEP_raw.avg,'color',color1);
hold on;
plot(1000*avgEP_raw.time,1000*EEG_raw_gmfp.avg,'color',color2,'linewidth',3);
xlabel('Time (ms)'), ylabel('\muV')

%%
saveas(gcf,[filename, '-EPraw.png']) 

%% template subtraction %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% second bit
sig = avgEP_raw.avg;
chan2an =  {'M1','M2'}; 

idx_mast = find(ismember(avgEP_raw.label, chan2an) > 0);
avg_mast = mean(sig(idx_mast,:));

figure, plot(avg_mast),hold on, plot(sig(idx_mast,:)')
%
[~, minmin] = min(avg_mast);
start_templ = minmin + 1;
template = avg_mast(start_templ:end);
figure, plot(template)

% relative error
template_m = repmat(template, size(sig,1),1);
err_rel_m = (template_m - sig(:,start_templ:end))./template_m;
figure, plot(err_rel_m')
%
re_avg = mean(err_rel_m(:,2:5),2); 

fitted_templ = (1-re_avg).*template_m;
sig_free = sig(:,start_templ:end) - fitted_templ;
figure, plot(fitted_templ')
figure, plot(sig(:,start_templ:end)')

close all
figure
plot(1000*avgEP_raw.time,1000*sig(1, :),'color',[0,0,0.5]);
hold on, 
plot(1000*avgEP_raw.time(start_templ:end),1000*fitted_templ(1, :),'color',[0,0.6,0],'linewidth',3);
title('Fitting of template with FP1')
xlabel('Time(ms)'), ylabel('Amplitude(uV)')

figure
plot(1000*avgEP_raw.time(start_templ:end),1000*sig_free,'color',[0,0,0.5]);
title('Signal after artifact removal with mastoid templates')
xlabel('Time(ms)'), ylabel('Amplitude(uV)')

% first bit: interpolate

x = [avgEP_raw.time(1), avgEP_raw.time(start_templ)];
xq = avgEP_raw.time(1):2.5000e-04:avgEP_raw.time(start_templ);
sig_int = zeros(size(sig,1),start_templ);
avg_sig_free = mean(sig_free,2);
for i=1:size(sig,1)
    v = [0, avg_sig_free(i)];
    sig_int(i,:) = interp1(x,v,xq);
end

sig_free_all = sig;
sig_free_all(:,1:start_templ) = sig_int;
sig_free_all(:,start_templ+1:end) = sig_free(:,2:end); % I write on the sig_free with the sig_int

avgEP_ts = avgEP_raw;
avgEP_ts.avg = sig_free_all;

cfg = [];
cfg.method = 'amplitude';
EEG_free_gmfp = ft_globalmeanfield(cfg, avgEP_ts);

figure,
plot(1000*avgEP_ts.time,1000*avgEP_ts.avg,'color',color1);
hold on;
plot(1000*avgEP_ts.time,1000*EEG_free_gmfp.avg,'color',color2,'linewidth',3);
xlabel('Time (ms)'), ylabel('\muV')
%%
saveas(gcf,[filename, '-EPfree.png']) 

%% save stuff

save([filename '-outputEvokedPotential.mat'], 'avgEP_raw', 'avgEP_ts', 'EEG_raw_gmfp', 'EEG_free_gmfp')


%% Topoplot 
load layout_m10_v3.mat
cfg = [];
cfg.layout = layout_m10 %Electrode locations
layout = ft_prepare_layout(cfg);
ft_layoutplot(cfg);

% Define blue, white, and red as RGB
blue = [0 0 1];
white = [1 1 1];
red  = [1 0 0];

% Create a colormap with 256 colors, interpolating from blue to white to red
n = 256;
cmap = [linspace(blue(1),white(1),n/2)', linspace(blue(2),white(2),n/2)', linspace(blue(3),white(3),n/2)';
        linspace(white(1),red(1),n/2)', linspace(white(2),red(2),n/2)', linspace(white(3),red(3),n/2)'];

%
selected_times_ms = [5 5.5 6];
for i = 1:size(selected_times_ms,2) %Time of topoplot (ms)
    selected_time_ms = selected_times_ms(i);
    selected_time = selected_time_ms / 1000;  % Convert from milliseconds to seconds
    
    % Find the closest time point index to the selected time
    [~, idx] = min(abs(avgEP_ts.time - selected_time));
    toi = avgEP_ts.time(idx);
    
    [mxx, idxm] = max(max(abs(avgEP_ts.avg(:, idx))));
    toi_mean_trial = toi(idxm);
    
    cfg = [];
    cfg.comment = 'no'; %'xlim';
    % cfg.commentpos = 'title';
    cfg.xlim = [toi_mean_trial, toi_mean_trial + 0.01 * toi_mean_trial];
    cfg.layout = layout;
    % cfg.marker = 'labels'; %Add electrode names in plot
    cfg.fontsize = 14;
    cfg.zlim = [-2e-3 2e-3]; %Defines color axis
    % cfg.style = 'both';
    figure;
    ft_topoplotER(cfg, avgEP_ts);
    colormap(cmap);

    % colorbar;
    
    time_title=1000*toi_mean_trial
    print(gcf, [filename, '_topo-', num2str(time_title), 'ms.pdf'], '-dpdf', '-r0');
end


% RAW for artefact
selected_times_ms = [0 0.5];
for i = 1:size(selected_times_ms,2) %Time of topoplot (ms)
    selected_time_ms = selected_times_ms(i);
    selected_time = selected_time_ms / 1000;  % Convert from milliseconds to seconds
    
    % Find the closest time point index to the selected time
    [~, idx] = min(abs(avgEP_raw.time - selected_time));
    toi = avgEP_raw.time(idx);
    
    [mxx, idxm] = max(max(abs(avgEP_raw.avg(:, idx))));
    toi_mean_trial = toi(idxm);
    
    cfg = [];
    cfg.comment = 'no'; %'xlim';
    % cfg.commentpos = 'title';
    cfg.xlim = [toi_mean_trial, toi_mean_trial + 0.01 * toi_mean_trial];
    cfg.layout = layout;
    % cfg.marker = 'labels'; %Add electrode names in plot
    cfg.fontsize = 14;
    cfg.zlim = [-2 2]; %Defines color axis
    % cfg.style = 'both';
    figure;
    ft_topoplotER(cfg, avgEP_raw);
    colormap(cmap);

    % colorbar;
    
    time_title=1000*toi_mean_trial
    % title(['par: ', train_names{nTr}, ' at time: ', num2str(time_title), ' ms']);
    print(gcf, [filename, '_topo-', num2str(time_title), 'ms_RAW.pdf'], '-dpdf', '-r0');

    % saveas(gcf,[filename, '_topo-', num2str(time_title), 'ms_RAW.png']) 
end
%% for the colorbar
% RAW for artefact
close all
selected_times_ms = [0 0.5];
for i = 1:size(selected_times_ms,2) %Time of topoplot (ms)
    selected_time_ms = selected_times_ms(i);
    selected_time = selected_time_ms / 1000;  % Convert from milliseconds to seconds
    
    % Find the closest time point index to the selected time
    [~, idx] = min(abs(avgEP_raw.time - selected_time));
    toi = avgEP_raw.time(idx);
    
    [mxx, idxm] = max(max(abs(avgEP_raw.avg(:, idx))));
    toi_mean_trial = toi(idxm);
    
    cfg = [];
    cfg.comment = 'no'; %'xlim';
    % cfg.commentpos = 'title';
    cfg.xlim = [toi_mean_trial, toi_mean_trial + 0.01 * toi_mean_trial];
    cfg.layout = layout;
    % cfg.marker = 'labels'; %Add electrode names in plot
    cfg.fontsize = 50;
    cfg.zlim = [-2 2]; %Defines color axis
    cfg.zlim = [-2 2]; %Defines color axis

    % cfg.style = 'both';
    figure;
    ft_topoplotER(cfg, avgEP_raw);
    colormap(cmap);

    colorbar('FontSize', 30);
    
    time_title=1000*toi_mean_trial
    % title(['par: ', train_names{nTr}, ' at time: ', num2str(time_title), ' ms']);
    
    saveas(gcf,'colorbar_RAW.png') 
end
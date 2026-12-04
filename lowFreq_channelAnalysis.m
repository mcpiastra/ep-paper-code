% mcpiastra, nov 2024

clear; clc; close all;
addpath('path2fieldtrip/')
ft_defaults;
%% read in data: 
filename = 'filename'; 
event  = ft_read_event([filename, '.edf']);     

cfg            = [];
cfg.dataset    = [filename, '.edf'];
cfg.continuous = 'yes';
cfg.channel    = 'all';
data           = ft_preprocessing(cfg);

chan4peaks = data.trial{1}(strcmp(data.label, 'EEG M2-Ref1'),:);
%%
figure, plot(data.time{1},chan4peaks,'linewidth',4)
xlabel('time (s)')
ylabel('mV')
title('M2')
xlim([867.631 868.571])
set(gca,'fontsize', 28) 

%% timefreq plot (opt)
% figure
% pspectrum(data.trial{1}(18,:),data.fsample,'spectrogram','FrequencyLimits',[70 500],'TimeResolution',1);
% h = gca;
% h.XTickLabel = string(h.XTick * 60);
% xlabel('Time (s)');
% % title(['Dataset-', filename])
% clim([-80 -40]);

%% change names of channel labels - checked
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

%% basic preprocessing: reject "artifacts"
cfg        = [];
cfg.metric = 'range';  
cfg.method = 'summary'; % use by default summary method
data       = ft_rejectvisual(cfg,data); 

%%

cfg            = [];
cfg.viewmode   = 'vertical';
% cfg.channel = {'M2','M1','FC3'};
% cfg.channel = {'EEG M1-Ref1'};

ft_databrowser(cfg, data); % M2 is good!
%% is it common avg? which channels are empty?
mm = mean(data.trial{1},2);
find(~mm)

avgref = mean(data.trial{1});
t = data.time{1}(1:100:end);
figure, plot(1e-3*t,avgref(1:100:end)) %not zero, no avg ref
xlabel('time (s)')
ylabel('mV')
ylim([-0.5 0.5])

% change reference to avg
cfg = [];
cfg.reref = 'yes';
cfg.refmethod = 'avg';
cfg.refchannel = 'all';
% cfg.demean        = 'yes';
data = ft_preprocessing(cfg, data);
avgref_yes = mean(data.trial{1});
figure, plot(t,avgref_yes(1:100:end))
xlabel('time (s)')
ylabel('mV')

%% use M2 to define trials
chan4peaks = data.trial{1}(strcmp(data.label, 'M2'),:);
figure, plot(data.time{1},chan4peaks)
xlabel('time (s)')
ylabel('mV')
title('M2')
%% check visually: 670 samples from peak to peak = 167.5 ms
[peaks_all, locs_all] = findpeaks(chan4peaks,'MinPeakDistance',5,'MinPeakHeight',1);
figure, plot(chan4peaks), hold on, plot(locs_all, peaks_all, 'r+') %20Kpeaks


%% all trains separately (manual)

left_c0_low = locs_all > 1276880 & locs_all < 1702190; %590 peaks
left_c0_high = locs_all > 1709520 & locs_all < 2082840; %569 peaks
left_c1_low = locs_all > 2231210 & locs_all < 2494530; %585 peaks
left_c1_high = locs_all > 2517860 & locs_all < 2878510; %559 peaks
left_c2_low = locs_all > 3041950 & locs_all < 3294600 ; %579 peaks
left_c2_high = locs_all > 3305270 & locs_all < 3678580; %552 peaks
left_c3_low = locs_all > 3899760 & locs_all < 4121740; %575 peaks
left_c3_high = locs_all > 4134410 & locs_all < 4498390; %570 peaks
right_c0_low = locs_all > 4661610 & locs_all < 5038260; %591 peaks
right_c0_high = locs_all > 5056260 & locs_all < 5416910; %558 peaks
right_c1_low = locs_all > 5593010 & locs_all < 5839670; %573 peaks
right_c1_high = locs_all > 5847000 & locs_all < 6218310; %477 peaks
right_c2_low = locs_all > 6423480 & locs_all < 6746130; %591 peaks
right_c2_high = locs_all > 6810800 & locs_all < 7122780; %558 peaks
right_c3_low = locs_all > 7358620 & locs_all < 7569270; %573 peaks
right_c3_high = locs_all > 7573270 & locs_all < 7937250; %477 peaks


%% all train names in a string

train_names = {'left_c0_low','left_c0_high','left_c1_low','left_c1_high','left_c2_low','left_c2_high','left_c3_low','left_c3_high','right_c0_low','right_c0_high','right_c1_low','right_c1_high','right_c2_low','right_c2_high','right_c3_low','right_c3_high'};

%% for loop on all trains
for nTr = 1:16
% keep only one train

locs_one = eval(train_names{nTr}); 

locs = locs_all(locs_one);
peaks = peaks_all(locs_one);

msBefore = 10;
msAfter = 150;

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
cfg.preproc.baselinewindow = [-0.010 -0.005]; %this becomes too short?!
cfg.covariance       = 'yes';
avgEP_raw = ft_timelockanalysis(cfg, data_trial);

% global mean field power calculation for visualization purposes

cfg = [];
cfg.method = 'amplitude';
EEG_raw_gmfp = ft_globalmeanfield(cfg, avgEP_raw);
%
figure,
plot(1000*avgEP_raw.time,1000*avgEP_raw.avg,'color',[0,0,0.5]);
hold on;
plot(1000*avgEP_raw.time,1000*EEG_raw_gmfp.avg,'color',[1,0,0],'linewidth',3);
xlabel('time(ms)'), ylabel('uV')
ylim([-5 10])
xlim([-20 160])
saveas(gcf,['data_avg_raw_', train_names{nTr}, '.png'])

gmfp_raw_avg(nTr,:) = EEG_raw_gmfp.avg;

% save dataset 
save(['data_avg_raw_', train_names{nTr}], 'avgEP_raw');

% template subtraction %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% second bit
sig = avgEP_raw.avg;
chan2an =  {'M1','M2'}; 

idx_mast = find(ismember(avgEP_raw.label, chan2an) > 0);
avg_mast = mean(sig(idx_mast,:));

[~, minmin] = min(avg_mast);
start_templ = minmin + 1;
template = avg_mast(start_templ:end);


% relative error
template_m = repmat(template, size(sig,1),1);
err_rel_m = (template_m - sig(:,start_templ:end))./template_m;

re_avg = mean(err_rel_m(:,1:5),2); 

fitted_templ = (1-re_avg).*template_m;
sig_free = sig(:,start_templ:end) - fitted_templ;

% first bit: interpolate

x = [avgEP_raw.time(1), avgEP_raw.time(start_templ)];
xq = avgEP_raw.time(1):2.5000e-04:avgEP_raw.time(start_templ);
sig_int = zeros(size(sig,1),start_templ);
avg_sig_free = mean(sig_free,2);
for i=1:size(sig,1)
    % v = [sig_free(i,1), sig_free(i,start_templ+1)];
    v = [0, avg_sig_free(i)];
    sig_int(i,:) = interp1(x,v,xq);
end


close all
sig_free_all = sig;
sig_free_all(:,1:start_templ) = sig_int;
sig_free_all(:,start_templ+1:end) = sig_free(:,2:end); % I write on the sig_free with the sig_int

avgEP_ts = avgEP_raw;
avgEP_ts.avg = sig_free_all;

save(['data_avg_ts_', train_names{nTr}], 'avgEP_ts');

cfg = [];
cfg.method = 'amplitude';
EEG_free_gmfp = ft_globalmeanfield(cfg, avgEP_ts);

figure,
plot(1000*avgEP_ts.time,1000*avgEP_ts.avg,'color',[0,0,0.5]);
hold on;
plot(1000*avgEP_ts.time,1000*EEG_free_gmfp.avg,'color',[1,0,0],'linewidth',3);
xlabel('time(ms)'), ylabel('uV')
ylim([-5 10])
xlim([-20 160])

savefig(['data_avg_ts_', train_names{nTr}, '.fig'])
saveas(gcf,['data_avg_ts_', train_names{nTr}, '.png'])

gmfp_free_avg(nTr,:) = EEG_free_gmfp.avg;

end

%
save gmfp_raw_avg_data gmfp_raw_avg
save gmfp_free_avg_data gmfp_free_avg

%% visualization:

% load again in case it is necessary
cd /home/mariacarla/ownCloud/Documents/twente_science/dbs-eeg/paper/DBS008/swapChan/

load('gmfp_free_avg_data.mat')
load('data_avg_ts_right_c3_low.mat') %load only for time
%

f_size = 8;
line_w = 1;

% Define colors as RGB triplets
alpha = 0.3;

orange = ([237,147,37]/256)*(1-alpha)+alpha; 
magenta= ([190,31,69]/256)*(1-alpha)+alpha; 
teal= ([63,159,157]/256)*(1-alpha)+alpha; 
purple= ([87,35,101]/256)*(1-alpha)+alpha; 
%
close all

figure, 
set(gcf, 'WindowState', 'maximized');
hold on;

t = tiledlayout(2,2);

% tile 1
nexttile

h = plot(1000*avgEP_ts.time, 1000*gmfp_free_avg(1:2:8,:), 'LineWidth', line_w);
set(h(1), 'Color', orange);
set(h(2), 'Color', magenta);
set(h(3), 'Color', teal);
set(h(4), 'Color', purple);

ylim([0 7.6])
xlim([-20 160])
ylabel('GMFP (\muV)')
set(gca,'XTickLabel',[]);
set(gca,'fontsize', f_size) 



% tile 3
nexttile
h = plot(1000*avgEP_ts.time, 1000*gmfp_free_avg(9:2:end,:),'linewidth',line_w);
set(h(1), 'Color', orange);
set(h(2), 'Color', magenta);
set(h(3), 'Color', teal);
set(h(4), 'Color', purple);

ylim([0 7.6])
xlim([-20 160])
set(gca,'XTickLabel',[]);
set(gca,'YTickLabel',[]);
set(gca,'fontsize', f_size) 


% tile 2
nexttile
h = plot(1000*avgEP_ts.time, 1000*gmfp_free_avg(2:2:8,:),'linewidth',line_w);
set(h(1), 'Color', orange);
set(h(2), 'Color', magenta);
set(h(3), 'Color', teal);
set(h(4), 'Color', purple);

ylim([0 7.6])
xlim([-20 160])
xticks(0:20:140)

ylabel('GMFP (\muV)')
xlabel('Time (ms)')
set(gca,'fontsize', f_size) 


% tile 4
nexttile
h = plot(1000*avgEP_ts.time, 1000*gmfp_free_avg(10:2:end,:),'linewidth',line_w);
set(h(1), 'Color', orange);
set(h(2), 'Color', magenta);
set(h(3), 'Color', teal);
set(h(4), 'Color', purple);

ylim([0 7.6])
xlim([-20 160])
xlabel('Time (ms)')
xticks(0:20:140)

set(gca,'YTickLabel',[]);
set(gca,'fontsize', f_size) 

t.Padding = 'none';
t.TileSpacing = 'none';

% save this as pdf for the paper

% --- Target size: a bit less than half A4 width ---
width_cm  = 9;  % ~92 mm

fig = gcf;
set(fig, 'Units', 'centimeters');
pos = get(fig, 'Position');
current_aspect = pos(3) / pos(4);
height_cm = width_cm / current_aspect;

set(fig, 'Position', [pos(1:2), width_cm, height_cm]);

set(fig, 'PaperUnits', 'centimeters');
set(fig, 'PaperSize', [width_cm + 0.1, height_cm+0.2]);
set(fig, 'PaperPositionMode', 'manual');
set(fig, 'PaperPosition', [0 0.1 width_cm height_cm]);

print(fig, 'DBS008_gmfp.pdf', '-dpdf', '-r300');

% mcpiastra, dec 2024
% compute dipolefit
% example for patient 8 (DBS008)

clear; clc; close all;
addpath('path2fieldtrip/')
ft_defaults;

%% 
load DBS008_hm.mat
load DBS008_leadfield.mat
load DBS008_elec_native.mat

%% dipfit

dip = 0:150;

dipFit = cell(8, 151); 

tic
for cntN = 1:8
    
    if cntN == 1
        load('../data_avg_ts_left_c0_high.mat')  % choose the data 
        % dip= [5.25, 8.5, 11, 25, 50, 74]; %         left_C0_high
        
    elseif cntN == 2
        load('../data_avg_ts_left_c1_high.mat')  % choose the data 
        % dip= [5.25, 8.5, 14.25, 25, 50, 74]; %         left_C1_high

    elseif cntN == 3
        load('../data_avg_ts_left_c2_high.mat')  % choose the data 
     % dip= [5.25, 9.5, 13.5, 25, 45, 72]; %         left_C2_high

    elseif cntN == 4
        load('../data_avg_ts_left_c3_high.mat')  % choose the data 
        % dip= [5.25, 8.5, 11.75, 20, 36, 65]; %         left_C3_high
    elseif cntN == 5
        load('../data_avg_ts_right_c0_high.mat')  % choose the data 
        % dip= [5.25, 8.5, 14.25, 25, 50, 74]; %         left_C1_high

    elseif cntN == 6
        load('../data_avg_ts_right_c1_high.mat')  % choose the data 
     % dip= [5.25, 9.5, 13.5, 25, 45, 72]; %         left_C2_high

    elseif cntN == 7
        load('../data_avg_ts_right_c2_high.mat')  % choose the data 
        % dip= [5.25, 8.5, 11.75, 20, 36, 65]; %         left_C3_high
    elseif cntN == 8
        load('../data_avg_ts_right_c3_high.mat')  % choose the data 
        % dip= [5.25, 8.5, 11.75, 20, 36, 65]; %         left_C3_high
    end 
    
    
    % Dipole fitting for specific timepoints
    
    for ii = 1:length(dip)
        cfg_dipfit = [];
        cfg_dipfit.numdipoles = 1;
        cfg_dipfit.headmodel = []; % Must be empty as specified
        cfg_dipfit.sourcemodel = DBS008_leadfield;
        cfg_dipfit.gridsearch = 'yes';
        cfg_dipfit.nonlinear = 'no';
        cfg_dipfit.elec = DBS008_elec_native;
        cfg_dipfit.latency = dip(ii) / 1000; 
        cfg_dipfit.channel = 'eeg';
        cfg_dipfit.unit = 'mm';
        cfg_dipfit.reducerank = 'no';
    
        source_eeg = ft_dipolefitting(cfg_dipfit, avgEP_ts);
        dipFit{cntN,ii} = source_eeg;
    end
    
end
toc

% Elapsed time is 8476.545708 seconds.
% Elapsed time is 18776.476520 seconds. with two settings

save DBS008_dipFit.mat dipFit -v7.3
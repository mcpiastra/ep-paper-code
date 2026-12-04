%% visualize dipoles in mesh/atlas

clear; clc; close all;
addpath('path2fieldtrip/')
ft_defaults;

addpath('path2SimNIBS-4.1/matlab_tools/')
unsetenv('LD_LIBRARY_PATH') %from here: https://github.com/simnibs/simnibs/issues/140

%% load dipole fit result per patient
tic
load('../DBS008_dipFit.mat')


%% so far all contacts and all (selected) timepoints 
x_c0_set1 = 46;
x_c1_set1 = 41;
x_c2_set1 = [45,49];
x_c3_set1 = 0;

x_c0_set2 = [71,128];
x_c1_set2 = 68;
x_c2_set2 = [21,69,101];
x_c3_set2 = [25,76,105,119];

setupDBS = [];
setupDBS.contacts1 = 1:3;
setupDBS.timepoints1 = {x_c0_set1, x_c1_set1, x_c2_set1};
setupDBS.contacts2 = 5:8;
setupDBS.timepoints2 = {x_c0_set2, x_c1_set2, x_c2_set2, x_c3_set2 };

%% Load data
atlas = ft_read_atlas('path2fieldtrip/template/atlas/brainnetome/BNA_MPM_thr25_1.25mm.nii');
atlas.coordsys = 'mni'; 

%% Create surface mesh of all Brainnetome labels (whole cortex)
cfg            = [];
cfg.atlas      = atlas;
cfg.roi        = atlas.tissuelabel; % select labels
mask = ft_volumelookup(cfg, atlas);
 
% Convert the mask to the same type as atlas.tissue
mask = cast(mask, 'like', atlas.tissue);

atlas_masked = atlas;
atlas_masked.tissue = atlas.tissue .* mask;  % apply the mask 

seg = keepfields(atlas, {'dim', 'unit','coordsys','transform'});
seg.brain = mask;

cfg             = [];
cfg.method      = 'iso2mesh';
cfg.radbound    = 2;
cfg.maxsurf     = 0;
cfg.tissue      = 'brain';
cfg.numvertices = 10000;
cfg.smooth      = 3;
cfg.spmversion  = 'spm12';
whole_brain_mesh = ft_prepare_mesh(cfg, seg);

%% Create meshes only of dipole atlas patch
dip1 = dipFit; 

selected_label_meshes = cell(size(dip1));  

for n = 1:size(setupDBS.contacts2,2) %num contacts
    for i = setupDBS.contacts2(n)   %% CHANGE
        for j = setupDBS.timepoints2{n}%% CHANGE
            dipole_pos_subject = dip1{i, j}.dip.pos;
    %       Choose the right patient data folder 
            dipole_pos_mni = subject2mni_coords(dipole_pos_subject, '../m2m_DBS008_sform');

    % Transform coordinates to MNI space
            dip1{i, j}.dip.pos_mni = dipole_pos_mni;

            % Get the corresponding Brainnetome label
            dipole_voxel = ft_warp_apply(inv(atlas.transform), dipole_pos_mni, 'homogenous');
            dipole_voxel = round(dipole_voxel(1:3));  % Convert to voxel coordinates

            if all(dipole_voxel > 0) && all(dipole_voxel <= atlas.dim)
                label_index = atlas.tissue(dipole_voxel(1), dipole_voxel(2), dipole_voxel(3));

                if label_index > 0 && label_index <= length(atlas.tissuelabel)
                    label_name = atlas.tissuelabel{label_index};
                    disp(['Dipole at (contact point ', num2str(i), ', timepoint ', num2str(j), ') located in: ', label_name]);

                    % Prepare mesh for the corresponding label
                    cfg = [];
                    cfg.atlas = atlas;
                    cfg.roi = {label_name};
                    mask_rha = ft_volumelookup(cfg, atlas);

                    seg = keepfields(atlas, {'dim', 'unit', 'coordsys', 'transform'});
                    seg.brain = mask_rha;

                    cfg_mesh = [];
                    cfg_mesh.method = 'iso2mesh';
                    cfg_mesh.radbound = 2;
                    cfg_mesh.maxsurf = 0;
                    cfg_mesh.tissue = 'brain';
                    cfg_mesh.numvertices = 10000;
                    cfg_mesh.smooth = 3;
                    cfg_mesh.spmversion = 'spm12';

                    label_mesh = ft_prepare_mesh(cfg_mesh, seg);
                    selected_label_meshes{i, j} = label_mesh;
                end
            end
        end
    end
end

%% Visualization of Dipoles and Brainnetome Atlas with Shading for Timepoints or Contact Points

close all

alpha = 0.2;

orange = ([237,147,37]/256)*(1-alpha)+alpha; 
magenta= ([190,31,69]/256)*(1-alpha)+alpha; 
purple= ([87,35,101]/256)*(1-alpha)+alpha; 
teal= ([63,159,157]/256)*(1-alpha)+alpha; 
base_colors = {orange, magenta, teal, purple}; 

figure;
set(gcf, 'WindowState', 'maximized');
hold on;


% Plot whole brain mesh
ft_plot_mesh(whole_brain_mesh, 'edgecolor', 'none', 'facecolor', [0.5 0.5 0.5], 'facealpha', 0.05);

color_idx = 1;  

% Plot the dipole location meshes (Brainnetome labels)
for n = 1:size(setupDBS.contacts2,2) %num contacts
    for i = setupDBS.contacts2(n) %% CHANGE
        colorNum = 1;
        for j = setupDBS.timepoints2{n}%% CHANGE
            if ~isempty(selected_label_meshes{i, j})
                ft_plot_mesh(selected_label_meshes{i, j}, 'edgecolor', 'none', 'facecolor', [0.5 0.5 0.5], 'facealpha', 0.25); 
            end
                color_idx = color_idx + 1;  

                %plot the dipole
                base_color = base_colors{n};
                % lighter_color = base_color * shade_factor + [1 1 1] * (1 - shade_factor); 
                alphaValue = 1; % -colorNum*0.2;
                dip_pos_mni = dip1{i, j}.dip.pos_mni;
                dip_mom = dip1{i, j}.dip.mom;
                
                % Plot dipoles with lighter color for later contact points (in column mode)
                ft_plot_dipole(dip_pos_mni, dip_mom, 'color', base_color, 'unit', 'mm','alpha',alphaValue);
                colorNum = colorNum + 1;
            
        end
    end
end

axis tight;
axis off;
hold off;

saveas(gcf,'DBS008_setting2_dipoles.png')   
view([1 0 0]);
saveas(gcf,'DBS008_setting2_dipoles_yz.png') 
toc
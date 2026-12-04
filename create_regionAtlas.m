%% create and visualize a lobe mask
% mcpiastra, 2026

clear; clc; close all;
addpath('/home/mariacarla/Documents/fieldtrip/')
ft_defaults;

%% Load data
atlas = ft_read_atlas('path2fieldtrip/template/atlas/brainnetome/BNA_MPM_thr25_1.25mm.nii');
atlas.coordsys = 'mni'; 

imagesc(atlas.tissue(:,:,68))

%% merge atlas - lobes

% Initialize lobe mask
lobe_mask = zeros(size(atlas.tissue));

% Define lobe indices based on label names
frontal_left_idx = [1:2:64, 67];
frontal_right_idx = [2:2:64, 68];

parietal_left_idx = [65,125:2:162];
parietal_right_idx = [66,126:2:162];

temporal_left_idx = [69:2:124, 211:2:218];
temporal_right_idx = [70:2:124, 212:2:218];

insular_left_idx = 163:2:174;
insular_right_idx = 164:2:174;

limbic_left_idx = 175:2:188;
limbic_right_idx = 176:2:188;

occipital_left_idx = 189:2:210;
occipital_right_idx = 190:2:210;

subcortical_left_idx = 219:2:246;
subcortical_right_idx = 220:2:246;


for i = 1:numel(frontal_left_idx)
    lobe_mask(atlas.tissue == frontal_left_idx(i)) = 1;
end
for i = 1:numel(frontal_right_idx)
    lobe_mask(atlas.tissue == frontal_right_idx(i)) = 2;
end
for i = 1:numel(parietal_left_idx)
    lobe_mask(atlas.tissue == parietal_left_idx(i)) = 3;
end
for i = 1:numel(parietal_right_idx)
    lobe_mask(atlas.tissue == parietal_right_idx(i)) = 4;
end
for i = 1:numel(temporal_left_idx)
    lobe_mask(atlas.tissue == temporal_left_idx(i)) = 5;
end
for i = 1:numel(temporal_right_idx)
    lobe_mask(atlas.tissue == temporal_right_idx(i)) = 6;
end
for i = 1:numel(occipital_left_idx)
    lobe_mask(atlas.tissue == occipital_left_idx(i)) = 7;
end
for i = 1:numel(occipital_right_idx)
    lobe_mask(atlas.tissue == occipital_right_idx(i)) = 8;
end
for i = 1:numel(insular_left_idx)
    lobe_mask(atlas.tissue == insular_left_idx(i)) = 9;
end
for i = 1:numel(insular_right_idx)
    lobe_mask(atlas.tissue == insular_right_idx(i)) = 10;
end
for i = 1:numel(limbic_left_idx)
    lobe_mask(atlas.tissue == limbic_left_idx(i)) = 11;
end
for i = 1:numel(limbic_right_idx)
    lobe_mask(atlas.tissue == limbic_right_idx(i)) = 12;
end
for i = 1:numel(subcortical_left_idx)
    lobe_mask(atlas.tissue == subcortical_left_idx(i)) = 13;
end
for i = 1:numel(subcortical_right_idx)
    lobe_mask(atlas.tissue == subcortical_right_idx(i)) = 14;
end


figure, imagesc(lobe_mask(:,:,68))
%%

lobe_atlas = keepfields(atlas, {'dim', 'unit', 'coordsys', 'transform'});
lobe_atlas.tissue = lobe_mask;
lobe_atlas.tissuelabel = {'Frontal Left','Frontal Right', 'Parietal Left','Parietal Right', 'Temporal Left', 'Temporal Right','Occipital Left','Occipital Right','Insular Left', 'Insular Right','Limbic Left', 'Limbic Right','Subcortical Left', 'Subcortical Right'};
%% create a mesh for each patch and visualize it
alpha = 0.2;

orange = ([237,147,37]/256)*(1-alpha)+alpha; 
magenta= ([190,31,69]/256)*(1-alpha)+alpha; 
purple= ([87,35,101]/256)*(1-alpha)+alpha; 
teal= ([63,159,157]/256)*(1-alpha)+alpha; 
blue = ([7 87 152]/256)*(1-alpha)+alpha; 
corn = ([255 243 128]/256)*(1-alpha)+alpha; 
green = ([0 128 0]/256)*(1-alpha)+alpha; 
base_colors = {orange, orange, magenta, magenta, teal, teal, purple,purple, corn,corn,blue,blue,green,green}; 

close all
figure
for i = 1:size(unique(lobe_mask),1)-1
    label_name = lobe_atlas.tissuelabel{i};

    % Prepare mesh for the corresponding label
    cfg = [];
    cfg.atlas = lobe_atlas;
    cfg.roi = {label_name};
    mask_rha = ft_volumelookup(cfg, lobe_atlas);

    seg = keepfields(lobe_atlas, {'dim', 'unit', 'coordsys', 'transform'});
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
    % figure

    ft_plot_mesh(label_mesh, 'edgecolor', 'none', 'facecolor', base_colors{i}, 'facealpha', 0.25);
end
%%
save lobe_atlas lobe_atlas
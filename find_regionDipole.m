%% visualize dipoles in mesh/atlas
% mcpiastra, may 2025
% example for patient 8 (DBS008)

clear; clc; close all;
addpath('path2fieldtrip/')
ft_defaults;

addpath('path2SimNIBS-4.1/matlab_tools/')
unsetenv('LD_LIBRARY_PATH') %from here: https://github.com/simnibs/simnibs/issues/140

%% load dipole fit result per patient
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

%% Load atlas brainnetome and lobe atlas
atlas = ft_read_atlas('path2fieldtrip/template/atlas/brainnetome/BNA_MPM_thr25_1.25mm.nii');
atlas.coordsys = 'mni'; 

load lobe_atlas.mat
%%
binaryMask = atlas.tissue>0;
[idx_x, idx_y, idx_z] = ind2sub(size(binaryMask), find(binaryMask));
ones_coords = [idx_x, idx_y, idx_z];
%% find the lobe for each dipole
% select right data
dip1 = dipFit; 

label_name_brainnetome = cell(size(dip1));  
label_name_lobe = cell(size(dip1));  

min_dist = zeros(2);

for n = 1:4 %num contacts
    for i = setupDBS.contacts2(n)   %% CHANGE  
        for j = setupDBS.timepoints2{n} %% CHANGE  
            dipole_pos_subject = dip1{i, j}.dip.pos;
            i,j
    %       Choose the right patient data folder 
            dipole_pos_mni = subject2mni_coords(dipole_pos_subject, '../m2m_DBS008_sform');

    % Transform coordinates to MNI space
            dip1{i, j}.dip.pos_mni = dipole_pos_mni;

            % Get the corresponding Brainnetome label
            dipole_voxel = ft_warp_apply(inv(atlas.transform), dipole_pos_mni, 'homogenous');
            dipole_voxel = round(dipole_voxel(1:3));  % Convert to voxel coordinates

            % if all(dipole_voxel > 0) && all(dipole_voxel <= atlas.dim)
                label_index_brainnetome = atlas.tissue(dipole_voxel(1), dipole_voxel(2), dipole_voxel(3));
                label_index_lobe = lobe_atlas.tissue(dipole_voxel(1), dipole_voxel(2), dipole_voxel(3));

                if label_index_brainnetome > 0 && label_index_brainnetome <= length(atlas.tissuelabel)
                    label_name_brainnetome{i, j} = atlas.tissuelabel{label_index_brainnetome};
                    disp(['Dipole at (contact point ', num2str(i), ', timepoint ', num2str(j), ') located in: ', label_name_brainnetome{i, j} , ' of brainnetome']);
                    label_name_lobe{i, j} = lobe_atlas.tissuelabel{label_index_lobe};
                    disp(['Dipole at (contact point ', num2str(i), ', timepoint ', num2str(j), ') located in: ', label_name_lobe{i, j}, ' of atlas lobe']);   
                else
                    distances = sqrt(sum((ones_coords - dipole_voxel).^2, 2));
                    [min_distance, min_idx] = min(distances);
                    min_dist(i,j) = min_distance;
                    closest_voxel = ones_coords(min_idx, :);
                    
                    label_index_brainnetome = atlas.tissue(closest_voxel(1), closest_voxel(2), closest_voxel(3));
                    label_name_brainnetome{i, j} = atlas.tissuelabel{label_index_brainnetome};
                    disp(['Dipole at (contact point ', num2str(i), ', timepoint ', num2str(j), ') located in: ', label_name_brainnetome{i, j} , ' of brainnetome']);

                    label_index_lobe = lobe_atlas.tissue(closest_voxel(1), closest_voxel(2), closest_voxel(3));
                    label_name_lobe{i, j} = lobe_atlas.tissuelabel{label_index_lobe};
                    disp(['Dipole at (contact point ', num2str(i), ', timepoint ', num2str(j), ') located in: ', label_name_lobe{i, j}, ' of atlas lobe']); 

                    % cnt = cnt+1;
                end
            % end
        end
    end
end


max(max(min_dist))
figure, imagesc(min_dist)
figure, plot(min_dist(min_dist>0),'*')

%% count the repetition per contact or in one contact
dipoles_lobes = [];
dipoles_lobes.labels = lobe_atlas.tissuelabel;
dipoles_lobes.count = zeros(4,size(lobe_atlas.tissuelabel,2));
for row = 1:8 %5:8 %1:4
    currentRow = label_name_lobe(row, :); % Extract the current row
    strRow = cellfun(@string, currentRow, 'UniformOutput', false);
    strRow = [strRow{:}]; % Convert cell array to string array
    uniqueStrings = unique(strRow, 'stable');
    counts = arrayfun(@(x) sum(strRow == x), uniqueStrings);
    % Display or store results as needed
   
    disp(['Contact ', num2str(row)-1, ':']);
    for i = 1:length(uniqueStrings)
        fprintf('  %s: %d\n', uniqueStrings{i}, counts(i));
        dipoles_lobes.count(row, strcmp(lobe_atlas.tissuelabel, uniqueStrings{i})) = counts(i);
    end
end

dipoles_lobes.countNewOrder = dipoles_lobes.count(:, [1:2:end, 2:2:end]);
lobe_atlas.tissuelabelNewOrder = lobe_atlas.tissuelabel(:, [1:2:end, 2:2:end]);

%% visualize

figure, imagesc(dipoles_lobes.countNewOrder(5:8,:))
xticks(1:14);                % Set the positions of the ticks
xticklabels(lobe_atlas.tissuelabelNewOrder);    % Set the labels as strings
yticks(1:4);                % Set the positions of the ticks
yticklabels({'C0','C1','C2','C3'});    % Set the labels as strings
n = 256; % Number of colors in the colormap
% Create a colormap from white [1 1 1] to blue [0 0 1]
cmap = [linspace(1,0,n)', linspace(1,0,n)', ones(n,1)];
colormap(cmap);
colorbar;
% saveas(gcf,'../DBS008_mapLobes2hemi_set2.png') %% CHANGE  


n = 256; % Number of colors in the colormap
% Create a colormap from white [1 1 1] to blue [0 0 1]
% cmap1 = [linspace(1,0,n)', linspace(1,0,n)', ones(n,1)];
cmap1 = [linspace(1,0,n)', linspace(1,0.5,n)', ones(n,1)];
cmap2 = [ones(n,1), linspace(1,0.5,n)', linspace(1,0,n)'];
% close all

figure, imagesc(dipoles_lobes.countNewOrder(5:8,1:7))
xticks(1:14);                % Set the positions of the ticks
xticklabels(lobe_atlas.tissuelabelNewOrder(:,1:7));    % Set the labels as strings
yticks(1:4);                % Set the positions of the ticks
yticklabels({'C0','C1','C2','C3'});    % Set the labels as strings
colormap(cmap1);
colorbar;
clim([0 3])

saveas(gcf,'../DBS008_mapLobesLeftHemi_set2.png')  


figure, imagesc(dipoles_lobes.countNewOrder(5:8,8:end))
xticks(1:14);                % Set the positions of the ticks
xticklabels(lobe_atlas.tissuelabelNewOrder(:,8:end));    % Set the labels as strings
yticks(1:4);                % Set the positions of the ticks
yticklabels({'C0','C1','C2','C3'});    % Set the labels as strings
colormap(cmap2);
colorbar;

clim([0 3])
% saveas(gcf,'../DBS008_mapLobesRightHemi_set2.png')  

%% new fig in one panel

figure, 
n = 256; % Number of colors in the colormap
cmap1 = [linspace(1,0,n)', linspace(1,0.5,n)', ones(n,1)];
cmap2 = [ones(n,1), linspace(1,0.5,n)', linspace(1,0,n)'];

t = tiledlayout(1,2);


% tile 1
ax3 = nexttile;

imagesc(dipoles_lobes.countNewOrder(5:8,1:7))
colormap(ax3, cmap2);
clim([0 3])


yticks(1:4);                
yticklabels({'C0','C1','C2','C3'});

xticks(1:7);                
xticklabels({'F','P','T','O','I','L','S'}); 

set(gca,'fontsize', 9) 

% tile 2
ax4 = nexttile;
imagesc(dipoles_lobes.countNewOrder(5:8,8:end))
colormap(ax4,cmap1);
clim([0 3])

xticks(1:7);                
xticklabels({'F','P','T','O','I','L','S'});   
set(gca,'fontsize', 9) 
set(gca,'YTickLabel',[]);

t.Padding = 'none';
t.TileSpacing = 'none';

% saveas(gcf,'../DBS008_mapLobes_oneGo.png')  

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

print(fig, 'DBS008_mapLobes_oneGo.pdf', '-dpdf', '-r300');


%%
countDBS008 = dipoles_lobes.countNewOrder(5:8,1:7);
figure, imagesc(countDBS008)
save countDBS008 countDBS008
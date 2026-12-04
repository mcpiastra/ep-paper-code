% mcpiastra, august 2024, edited in nov 2024
% compute headmodel + tm + leadfield 
% example for patient 8 (DBS008)

clear; clc; close all;
addpath('path2fieldtrip/') 
ft_defaults;
%% mesh

addpath('path2fieldtrip/external/simnibs/')
% Load mesh
mesh = mesh_load_gmsh4('../DBS008_sform.msh');
% Rewrite to fieldtrip format
mesh4ft = []; 
mesh4ft.pos = mesh.nodes; 
mesh4ft.tet = mesh.tetrahedra;
mesh4ft.tet(:,3) = mesh.tetrahedra(:,4); 
mesh4ft.tet(:,4) = mesh.tetrahedra(:,3); 
mesh4ft.tissue = mesh.tetrahedron_regions; 
mesh4ft.unit = 'mm'; 
mesh4ft.coordsys = 'spm';
mesh4ft.tissuelabel = {'white', 'gray', 'csf', 'holes', 'scalp', 'eyeballs', 'compactbone', 'spongybone', ...
    'blood', 'muscle'}';

%% headmodel
tic
cfg = [];
cfg.method = 'simbio';
cfg.conductivity = [0.126, 0.275, 1.654, 1e-10, 0.465, 0.5, 0.008, 0.025, 0.6, 0.16]; % taken from simnibs resources, S/m
cfg.tissuelabel =  {'white', 'gray', 'csf', 'holes', 'scalp', 'eyeballs', 'compactbone', 'spongybone', 'blood', 'muscle'}';
headmodel = ft_prepare_headmodel(cfg, mesh4ft);
toc %82.5 sec
%%
DBS008_hm = headmodel;
save DBS008_hm DBS008_hm -v7.3
%% elec and sources
load('DBS008_elec_native.mat') % modify the pos, keep the struct
load('DBS008_sources.mat') % modify the pos, keep the struct


% compute the transfer matrix
tic
[DBS008_tm, DBS008_elec_native] = ft_prepare_vol_sens(DBS008_hm, DBS008_elec_native);
save DBS008_tm DBS008_tm -v7.3
toc %Elapsed time is 4994.842538 seconds.


%% compute the leadfield

sources = [];
sources.pos = centroids_gray(1:3:end,:);

tic
cfg = [];
cfg.sourcemodel = sources;
cfg.headmodel= DBS008_tm;
cfg.elec = DBS008_elec_native;
cfg.reducerank = 3;
DBS008_leadfield = ft_prepare_leadfield(cfg);
toc

save DBS008_leadfield DBS008_leadfield -v7.3

% using electrodes specified in the configuration
% reducing tetraheders to 95814 triangles
% creating sourcemodel based on user specified dipole positions
% using electrodes specified in the configuration
% pruning headmodel volume elements from 4213784 to 1156219 (27%)
% pruning dipole positions from 385407 to 385407 (100%)
% 377180 dipoles inside, 8227 dipoles outside brain
% the call to "ft_prepare_sourcemodel" took 67 seconds and required the additional allocation of an estimated 710 MB
% computing leadfield
% computing leadfield 377180/377180
% 
% the call to "ft_prepare_leadfield" took 50571 seconds and required the additional allocation of an estimated 1124 MB
% Elapsed time is 50571.305347 seconds.
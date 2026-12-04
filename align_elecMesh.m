% mcpiastra, nov 2024
% example for patient 16 (DBS016)

clear; clc; close all;
addpath('path2fieldtrip/')
ft_defaults;
%% load the mesh
addpath('path2fieldtrip/external/simnibs/')
mesh = mesh_load_gmsh4('../m2m_DBS016/DBS016.msh');
%% load elec
load DBS016_elec.mat
elec= elec_moved;
%% surf mesh
mesh4ft = []; 
mesh4ft.pos = mesh.nodes; 
mesh4ft.tri = mesh.triangles;
mesh4ft.tissue = mesh.triangle_regions; 
mesh4ft.unit = 'mm'; 
mesh4ft.coordsys = 'spm';
mesh4ft.tissuelabel = {'white', 'gray', 'csf', 'holes','scalp', 'eyeballs', 'compactbone', 'spongybone', ...
    'blood', 'muscle'}';

%% manual
cfg = [];
cfg.method = 'headshape';
cfg.channel = {'nas', 'lpa', 'rpa'};
fiducials = ft_electrodeplacement(cfg, mesh4ft);

%%

cfg = [];
cfg.method        = 'fiducial';
cfg.coordsys      = 'ctf';
cfg.fiducial.nas  = fiducials.elecpos(1,:); %position of NAS
cfg.fiducial.lpa  = fiducials.elecpos(2,:); %position of LPA
cfg.fiducial.rpa  = fiducials.elecpos(3,:); %position of RPA
alignedMesh = ft_meshrealign(cfg, mesh4ft);

%
figure, ft_plot_mesh(alignedMesh, 'axes', true)

%%
figure
ft_plot_headshape(alignedMesh)
ft_plot_sens(elec, 'label', 'on', 'fontsize', 15, 'elecshape', 'disc', 'elecsize', 10)
view(-90,90)
%% manual
cfg = [];
cfg.method    = 'interactive';
cfg.elec      = elec;
cfg.headshape = alignedMesh;
elec_new = ft_electroderealign(cfg);

%% transform in native space
cd 'path2fieldtrip/private/'

inv_tra = ft_inv(alignedMesh.cfg.transform);
%%
elec_native = ft_transform_geometry(inv_tra, elec_new);
%%
figure
ft_plot_headshape(mesh4ft)
ft_plot_sens(elec_native, 'label', 'on', 'fontsize', 15, 'elecshape', 'disc', 'elecsize', 10)

view(0,90)

%%

DBS016_elec_native = elec_native;
save DBS016_elec_native DBS016_elec_native
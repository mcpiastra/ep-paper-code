MATLAB example scripts based on FieldTrip and SimNIBS functions. 

Channel-level analysis (described in "2.2. ANT-DBS evoked potentials at channel level"):
- high-frequency stimulation: highFreq_channelAnalysis.m (for Fig.2) 
- low-frequency stimulation: lowFreq_channelAnalysis.m (for Fig.3)	

Source-level analysis for low-frequency stimulation (described in "2.3. ANT-DBS evoked potentials at source level"):
- electrode-mesh alignment: align_elecMesh.m
- forward model computation: forward.m
- inverse model estimation: inverse.m; visualization of the corresponding Brainnetome patch (visualize_dipolePatch.m, for Fig.4-5)
- region-level analysis: create a region-atlas (create_regionAtlas.m); find the region of each dipole (find_regionDipole.m) - for Fig.6

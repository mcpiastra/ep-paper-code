MATLAB example scripts. 

Channel-level analysis (described in "2.2. ANT-DBS evoked potentials at channel level"):
- high-frequency stimulation: highFreq_channelAnalysis.m (for Fig.2) 
- low-frequency stimulation: lowFreq_channelAnalysis.m (for Fig.3)	

Source-level analysis for low-frequency stimulation (described in "2.3. ANT-DBS evoked potentials at source level"):
- electrode-mesh alignment: align_elecMesh.m
- forward model computation: forward.m
- inverse model estimation: inverse.m; visualization of the corresponding Brainnetome patch (visualize_dipolePatch.m, for Fig.4-5)
- region-level analysis: create a region-atlas (create_regionAtlas.m); find the region of each dipole (find_regionDipole.m) - for Fig.6
## License

This repository is licensed under the GNU General Public License v3.0 or later  
(GPL-3.0-or-later). See [LICENSE](LICENSE) for details.

This repository includes or adapts code from:
- SimNIBS, licensed under GPL-3.0: https://github.com/simnibs/simnibs
- FieldTrip, licensed under GPL-3.0: https://github.com/fieldtrip/fieldtrip

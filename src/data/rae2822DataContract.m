function contract = rae2822DataContract()
%RAE2822DATACONTRACT Source, units, grid, and raw-field interpretation.
%
% Catalani et al.'s distributed arrays retain their original Vx and Vy
% names. Direct far-field checks against Alpha and Vinf show that the
% physical Cartesian components in these files are
%
%   physical u_x = raw Vy
%   physical u_y = raw Vx.
%
% The adapter is deliberately confined to the RAE2822 ingestion boundary.

contract = struct();
contract.name = "Catalani RAE2822 database";
contract.creator = "Giovanni Catalani";
contract.version = uint32(1);
contract.source_record = "https://zenodo.org/records/12700680";
contract.source_article_doi = "10.1016/j.compfluid.2022.105759";
contract.archive_url = ...
    "https://zenodo.org/records/12700680/files/data.zip?download=1";
contract.archive_md5 = "3a95e039053e7cb4d49776b8f3ab012c";
contract.archive_size_bytes_approximate = uint64(2600000000);
contract.minimum_preparation_free_space_bytes = uint64(12000000000);
contract.license = "CC BY 4.0";
contract.coordinate_units_raw = "m";
contract.velocity_units = "m/s";
contract.pressure_units = "Pa";
contract.mach_units = "dimensionless";
contract.angle_units = "degree";
contract.freestream_speed_field = "Vinf";
contract.raw_x_velocity_field = "Vy";
contract.raw_y_velocity_field = "Vx";
contract.mapping_id = "catalani_raw_Vy_to_ux__raw_Vx_to_uy";
contract.cartesian_layout = ...
    "ndgrid(x,y): array dimension 1 is x and dimension 2 is y";
contract.cache_schema_version = uint32(2);
end

function [velocity_x, velocity_y, contract] = adaptRAE2822Velocity(raw_Vx, raw_Vy)
%ADAPTRAE2822VELOCITY Map preserved Catalani fields to physical components.
%
% The returned arrays have conventional physical meanings. The input arrays
% are not modified:
%   velocity_x = raw Vy
%   velocity_y = raw Vx

if ~isequal(size(raw_Vx), size(raw_Vy))
    error("RAE2822:VelocityShapeMismatch", ...
        "Raw Vx and Vy arrays must have identical sizes.");
end

velocity_x = raw_Vy;
velocity_y = raw_Vx;
contract = rae2822DataContract();
end

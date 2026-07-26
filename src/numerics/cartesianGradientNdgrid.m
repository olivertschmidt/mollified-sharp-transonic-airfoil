function [dfdx, dfdy] = cartesianGradientNdgrid(field, dx, dy)
%CARTESIANGRADIENTNDGRID Gradient for arrays formed by ndgrid(x,y).
%
% For F(i,j)=F(x_i,y_j), MATLAB differentiates across columns for its first
% output and across rows for its second output. Naming the returned
% derivatives here prevents coordinate-order mistakes at call sites.

[dfdy, dfdx] = gradient(field, dy, dx);
end

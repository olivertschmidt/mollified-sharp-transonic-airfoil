function testCartesianGradient()
%TESTCARTESIANGRADIENT Verify the ndgrid coordinate convention explicitly.

x = linspace(-0.5, 1.5, 81);
y = linspace(-1, 1, 63);
[X, Y] = ndgrid(x, y);
dx = x(2) - x(1);
dy = y(2) - y(1);

[dfdx, dfdy] = cartesianGradientNdgrid(2 * X - 3 * Y, dx, dy);
assert(max(abs(dfdx(:) - 2)) < 1e-11);
assert(max(abs(dfdy(:) + 3)) < 1e-11);
end

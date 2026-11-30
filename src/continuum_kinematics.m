function kin = continuum_kinematics(theta, params)
%CONTINUUM_KINEMATICS Constant-curvature continuum wrist approximation.

L = params.continuum.length;

if abs(theta) < 1e-6
    curvature = 0;
    x = 0;
    y = L;
else
    curvature = theta / L;
    radius = 1 / curvature;
    x = radius * (1 - cos(theta));
    y = radius * sin(theta);
end

kin.curvature = curvature;
kin.x = x;
kin.y = y;
kin.theta = theta;
end


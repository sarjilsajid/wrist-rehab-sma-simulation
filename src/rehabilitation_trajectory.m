function thetaDesired = rehabilitation_trajectory(t, movement)
%REHABILITATION_TRAJECTORY Smooth sinusoidal rehabilitation trajectory.

amp = deg2rad(movement.amplitudeDeg);
offset = deg2rad(movement.offsetDeg);
freq = movement.frequencyHz;

% Smooth start avoids an unrealistic initial step input.
ramp = min(t / 1.0, 1.0);
thetaDesired = offset + ramp .* amp .* sin(2*pi*freq*t);
end


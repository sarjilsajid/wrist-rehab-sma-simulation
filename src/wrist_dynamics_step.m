function [thetaNext, thetaDotNext] = wrist_dynamics_step(theta, thetaDot, totalTorque, params, Ts)
%WRIST_DYNAMICS_STEP Euler integration of second-order wrist dynamics.

J = params.wrist.inertia;
B = params.wrist.damping;
K = params.wrist.stiffness;

thetaDDot = (totalTorque - B*thetaDot - K*theta) / J;

thetaDotNext = thetaDot + Ts * thetaDDot;
thetaNext = theta + Ts * thetaDotNext;

limit = deg2rad(params.wrist.maxAngleDeg);
thetaNext = max(min(thetaNext, limit), -limit);
end


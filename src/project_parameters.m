function params = project_parameters()
%PROJECT_PARAMETERS Defines all model, controller, and simulation constants.

params.simulation.Ts = 0.001;
params.simulation.Tfinal = 10.0;
params.simulation.time = 0:params.simulation.Ts:params.simulation.Tfinal;

% Wrist dynamic model: J*theta_ddot + B*theta_dot + K*theta = torques
params.wrist.inertia = 0.015;          % kg.m^2
params.wrist.damping = 0.080;          % N.m.s/rad
params.wrist.stiffness = 0.350;        % N.m/rad
params.wrist.loadTorque = 0.015;       % N.m
params.wrist.maxAngleDeg = 35;         % safety range used for reporting

% Soft continuum geometry
params.continuum.length = 0.080;       % m
params.continuum.neutralRadius = 0.018;% m

% SMA actuator model
params.sma.length = 0.080;             % m
params.sma.maxStrain = 0.040;          % 4 percent recoverable strain
params.sma.stiffness = 120.0;          % N/m simplified equivalent stiffness
params.sma.momentArm = 0.025;          % m
params.sma.martensiteStart = 35;       % deg C
params.sma.austeniteFinish = 70;       % deg C
params.sma.minTemperature = 25;        % deg C
params.sma.maxTemperature = 85;        % deg C
params.sma.thermalTimeConstant = 0.65; % s

% Assist-as-needed controller
params.controller.Kp = 2.60;
params.controller.Ki = 0.35;
params.controller.Kd = 0.075;
params.controller.minAssistGain = 0.05;
params.controller.maxAssistGain = 1.00;
params.controller.errorThreshold = deg2rad(1.5);
params.controller.integralLimit = deg2rad(20);
params.controller.torqueLimit = 0.22;  % N.m

% Four required rehabilitation movements
params.movements(1) = make_movement("Flexion", 25, 0.20, 0);
params.movements(2) = make_movement("Extension", -25, 0.20, 0);
params.movements(3) = make_movement("Radial deviation", 18, 0.18, 0);
params.movements(4) = make_movement("Ulnar deviation", -18, 0.18, 0);
end

function movement = make_movement(name, amplitudeDeg, frequencyHz, offsetDeg)
movement.name = name;
movement.amplitudeDeg = amplitudeDeg;
movement.frequencyHz = frequencyHz;
movement.offsetDeg = offsetDeg;
end


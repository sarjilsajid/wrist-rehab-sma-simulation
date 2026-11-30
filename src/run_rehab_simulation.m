function sim = run_rehab_simulation(params, movement, scenario)
%RUN_REHAB_SIMULATION Runs one closed-loop rehabilitation simulation.

t = params.simulation.time;
Ts = params.simulation.Ts;
n = numel(t);

thetaDesired = rehabilitation_trajectory(t, movement);
thetaActual = zeros(1, n);
thetaDot = zeros(1, n);

assistTorque = zeros(1, n);
patientTorque = zeros(1, n);
smaForce = zeros(1, n);
smaDisplacement = zeros(1, n);
smaTemperature = zeros(1, n);
assistGain = zeros(1, n);
curvature = zeros(1, n);
tipX = zeros(1, n);
tipY = zeros(1, n);

controllerState.integralError = 0;
controllerState.previousError = 0;
smaState.temperature = params.sma.minTemperature;

for k = 2:n
    currentTime = t(k);
    desired = thetaDesired(k);
    actual = thetaActual(k - 1);
    actualDot = thetaDot(k - 1);

    [patientTorque(k), patientInfo] = patient_model( ...
        currentTime, desired, actual, scenario, params);

    [assistTorque(k), controllerState, controlInfo] = aan_controller( ...
        desired, actual, actualDot, patientInfo.contribution, ...
        controllerState, params, Ts);

    [smaOutput, smaState] = sma_actuator_model(assistTorque(k), smaState, params, Ts);
    smaForce(k) = smaOutput.force;
    smaDisplacement(k) = smaOutput.displacement;
    smaTemperature(k) = smaOutput.temperature;
    assistGain(k) = controlInfo.assistGain;

    totalTorque = smaOutput.torque + patientTorque(k) - params.wrist.loadTorque;
    [thetaActual(k), thetaDot(k)] = wrist_dynamics_step( ...
        actual, actualDot, totalTorque, params, Ts);

    kin = continuum_kinematics(thetaActual(k), params);
    curvature(k) = kin.curvature;
    tipX(k) = kin.x;
    tipY(k) = kin.y;
end

sim.t = t(:);
sim.thetaDesired = thetaDesired(:);
sim.thetaActual = thetaActual(:);
sim.trackingError = thetaDesired(:) - thetaActual(:);
sim.assistTorque = assistTorque(:);
sim.patientTorque = patientTorque(:);
sim.smaForce = smaForce(:);
sim.smaDisplacement = smaDisplacement(:);
sim.smaTemperature = smaTemperature(:);
sim.assistGain = assistGain(:);
sim.curvature = curvature(:);
sim.tipX = tipX(:);
sim.tipY = tipY(:);
end


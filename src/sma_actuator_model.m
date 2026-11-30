function [output, state] = sma_actuator_model(commandTorque, state, params, Ts)
%SMA_ACTUATOR_MODEL Simplified thermo-mechanical SMA actuator response.

requiredForce = abs(commandTorque) / max(params.sma.momentArm, eps);
requiredDisplacement = requiredForce / params.sma.stiffness;
requiredStrain = min(requiredDisplacement / params.sma.length, params.sma.maxStrain);

phaseDemand = requiredStrain / params.sma.maxStrain;
targetTemperature = params.sma.minTemperature ...
    + phaseDemand * (params.sma.maxTemperature - params.sma.minTemperature);

temperatureRate = (targetTemperature - state.temperature) / params.sma.thermalTimeConstant;
state.temperature = state.temperature + Ts * temperatureRate;
state.temperature = max(min(state.temperature, params.sma.maxTemperature), params.sma.minTemperature);

phaseFraction = transformation_fraction(state.temperature, params);
displacement = params.sma.length * params.sma.maxStrain * phaseFraction;
force = params.sma.stiffness * displacement;
torqueMagnitude = force * params.sma.momentArm;
torque = sign(commandTorque) * min(torqueMagnitude, abs(commandTorque));

output.temperature = state.temperature;
output.phaseFraction = phaseFraction;
output.displacement = displacement;
output.force = force;
output.torque = torque;
end

function xi = transformation_fraction(temperature, params)
Ms = params.sma.martensiteStart;
Af = params.sma.austeniteFinish;
xi = (temperature - Ms) / (Af - Ms);
xi = max(min(xi, 1.0), 0.0);
xi = 0.5 - 0.5*cos(pi*xi);
end


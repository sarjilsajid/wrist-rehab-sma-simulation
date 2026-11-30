function [assistTorque, state, info] = aan_controller(desired, actual, actualDot, patientContribution, state, params, Ts)
%AAN_CONTROLLER Adaptive Assist-as-Needed controller.

error = desired - actual;
errorDot = -actualDot;

state.integralError = state.integralError + error * Ts;
state.integralError = max(min(state.integralError, ...
    params.controller.integralLimit), -params.controller.integralLimit);

pidTorque = params.controller.Kp * error ...
    + params.controller.Ki * state.integralError ...
    + params.controller.Kd * errorDot;

errorRatio = min(abs(error) / params.controller.errorThreshold, 1.0);
needFromImpairment = 1.0 - patientContribution;
assistGain = params.controller.minAssistGain ...
    + (params.controller.maxAssistGain - params.controller.minAssistGain) ...
    * max(errorRatio, needFromImpairment);

assistTorque = assistGain * pidTorque;
assistTorque = max(min(assistTorque, params.controller.torqueLimit), ...
    -params.controller.torqueLimit);

state.previousError = error;

info.error = error;
info.assistGain = assistGain;
info.pidTorque = pidTorque;
end


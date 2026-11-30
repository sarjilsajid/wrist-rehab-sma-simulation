function metrics = calculate_metrics(t, thetaDesired, thetaActual, assistTorque)
%CALCULATE_METRICS Computes practical rehabilitation performance metrics.

error = thetaDesired - thetaActual;
errorDeg = rad2deg(error);
desiredDeg = rad2deg(thetaDesired);
actualDeg = rad2deg(thetaActual);

metrics.RMSE_deg = sqrt(mean(errorDeg.^2));
metrics.SteadyStateError_deg = abs(errorDeg(end));
metrics.MaxOvershoot_deg = calculate_overshoot(desiredDeg, actualDeg);
metrics.SettlingTime_s = calculate_settling_time(t, errorDeg, 2.0);
metrics.ResponseTime_s = calculate_response_time(t, desiredDeg, actualDeg);
metrics.PeakAssistTorque_Nm = max(abs(assistTorque));
end

function overshoot = calculate_overshoot(desiredDeg, actualDeg)
targetPeak = max(abs(desiredDeg));
actualPeak = max(abs(actualDeg));
overshoot = max(actualPeak - targetPeak, 0);
end

function settlingTime = calculate_settling_time(t, errorDeg, toleranceDeg)
settlingTime = t(end);
for k = 1:numel(t)
    if all(abs(errorDeg(k:end)) <= toleranceDeg)
        settlingTime = t(k);
        return;
    end
end
end

function responseTime = calculate_response_time(t, desiredDeg, actualDeg)
target = 0.10 * max(abs(desiredDeg));
idx = find(abs(actualDeg) >= target, 1, "first");
if isempty(idx)
    responseTime = NaN;
else
    responseTime = t(idx);
end
end


function [torque, info] = patient_model(t, desiredAngle, actualAngle, scenario, params)
%PATIENT_MODEL Simulates voluntary muscle contribution under impairment.

contribution = scenario.patientContribution;
delayEffect = exp(-scenario.voluntaryDelay * t);
trackingDemand = desiredAngle - actualAngle;

voluntaryStiffness = contribution * params.wrist.stiffness;
voluntaryDamping = contribution * params.wrist.damping * 0.40;

disturbance = scenario.disturbanceScale * 0.004 * sin(2*pi*0.9*t);
torque = voluntaryStiffness * trackingDemand * delayEffect ...
    - voluntaryDamping * actualAngle + disturbance;

info.contribution = contribution;
info.disturbance = disturbance;
end


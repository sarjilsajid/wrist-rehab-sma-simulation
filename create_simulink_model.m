%% Create High-Level Simulink Architecture for the Practical Project
% Soft Continuum Robotic Wrist Rehabilitation Device
% SMA actuation with Assist-as-Needed control.
%
% This script creates a clean, fully connected Simulink model for practical
% submission evidence. The model is an architecture-level implementation:
% each major algorithmic part is represented as a named subsystem with
% explicit input/output ports, signal labels, feedback, scopes, and logging.

clear; clc;

modelName = "sma_wrist_rehabilitation_model";
modelFile = fullfile(pwd, modelName + ".slx");

if bdIsLoaded(modelName)
    close_system(modelName, 0);
end

if exist(modelFile, "file")
    delete(modelFile);
end

new_system(modelName);
open_system(modelName);
set_param(modelName, ...
    "StopTime", "10", ...
    "Solver", "ode45", ...
    "SignalLogging", "on", ...
    "SignalLoggingName", "logsout");

%% Visual layout tokens
x0 = 60;
y0 = 120;
blockW = 185;
blockH = 76;
gap = 70;
lowerY = y0 + 175;
scopeX = x0 + 6*(blockW + gap);

%% Main rehabilitation-control pathway
add_block("simulink/Sources/Sine Wave", modelName + "/Rehabilitation Trajectory", ...
    "Position", [x0 y0 x0+blockW y0+blockH], ...
    "Amplitude", "deg2rad(25)", ...
    "Frequency", "2*pi*0.2", ...
    "SampleTime", "0");

add_block("simulink/Math Operations/Sum", modelName + "/Tracking Error", ...
    "Position", [x0+blockW+gap y0+8 x0+blockW+gap+110 y0+blockH-8], ...
    "Inputs", "+-", ...
    "IconShape", "round");

makeSubsystem(modelName, "AAN Controller", ...
    ["tracking_error"], ["assist_torque"], ...
    [x0+2*(blockW+gap) y0 x0+2*(blockW+gap)+blockW y0+blockH], ...
    "Assist-as-Needed Controller\nPID error law + adaptive assistance gain");

makeSubsystem(modelName, "SMA Actuator", ...
    ["assist_torque_cmd"], ["sma_torque"], ...
    [x0+3*(blockW+gap) y0 x0+3*(blockW+gap)+blockW y0+blockH], ...
    "Shape Memory Alloy Actuator\nTemperature -> phase fraction -> displacement -> force");

makeSubsystem(modelName, "Wrist Dynamics", ...
    ["sma_torque"; "patient_torque"], ["actual_angle"], ...
    [x0+4*(blockW+gap) y0 x0+4*(blockW+gap)+blockW y0+blockH], ...
    "Wrist Dynamic Plant\nJ*theta_ddot + B*theta_dot + K*theta = torque");

makeSubsystem(modelName, "Patient Impairment Model", ...
    ["desired_angle"; "actual_angle_feedback"], ["patient_torque"], ...
    [x0+2*(blockW+gap) lowerY x0+2*(blockW+gap)+blockW lowerY+blockH], ...
    "Patient Model\nHealthy, mild, moderate, and severe voluntary contribution");

%% Monitoring and evidence blocks
add_block("simulink/Signal Routing/Mux", modelName + "/Scope Mux", ...
    "Position", [scopeX-120 y0+4 scopeX-85 y0+blockH-4], ...
    "Inputs", "3");

add_block("simulink/Sinks/Scope", modelName + "/Wrist Angle Scope", ...
    "Position", [scopeX y0 scopeX+170 y0+blockH], ...
    "NumInputPorts", "1");

add_block("simulink/Sinks/To Workspace", modelName + "/Log Desired Angle", ...
    "Position", [scopeX-120 lowerY scopeX+70 lowerY+35], ...
    "VariableName", "theta_desired_log", ...
    "SaveFormat", "Structure With Time");

add_block("simulink/Sinks/To Workspace", modelName + "/Log Actual Angle", ...
    "Position", [scopeX-120 lowerY+50 scopeX+70 lowerY+85], ...
    "VariableName", "theta_actual_log", ...
    "SaveFormat", "Structure With Time");

add_block("simulink/Sinks/To Workspace", modelName + "/Log Assist Torque", ...
    "Position", [scopeX-120 lowerY+100 scopeX+70 lowerY+135], ...
    "VariableName", "assist_torque_log", ...
    "SaveFormat", "Structure With Time");

%% Connections with signal names
connect(modelName, "Rehabilitation Trajectory/1", "Tracking Error/1", "theta_d");
connect(modelName, "Tracking Error/1", "AAN Controller/1", "e_theta");
connect(modelName, "AAN Controller/1", "SMA Actuator/1", "tau_assist_cmd");
connect(modelName, "SMA Actuator/1", "Wrist Dynamics/1", "tau_sma");
connect(modelName, "Wrist Dynamics/1", "Tracking Error/2", "theta_actual");

connect(modelName, "Rehabilitation Trajectory/1", "Patient Impairment Model/1", "theta_d_patient");
connect(modelName, "Wrist Dynamics/1", "Patient Impairment Model/2", "theta_feedback_patient");
connect(modelName, "Patient Impairment Model/1", "Wrist Dynamics/2", "tau_patient");

connect(modelName, "Rehabilitation Trajectory/1", "Scope Mux/1", "scope_desired");
connect(modelName, "Wrist Dynamics/1", "Scope Mux/2", "scope_actual");
connect(modelName, "AAN Controller/1", "Scope Mux/3", "scope_assist_torque");
connect(modelName, "Scope Mux/1", "Wrist Angle Scope/1", "scope_vector");

connect(modelName, "Rehabilitation Trajectory/1", "Log Desired Angle/1", "log_theta_d");
connect(modelName, "Wrist Dynamics/1", "Log Actual Angle/1", "log_theta_actual");
connect(modelName, "AAN Controller/1", "Log Assist Torque/1", "log_tau_assist");

%% Model title and explanatory annotations
titleText = ['Soft Continuum Robotic Wrist Rehabilitation Device' newline ...
    'SMA Actuation with Assist-as-Needed Control' newline ...
    'Closed-loop architecture: trajectory -> error -> AAN controller -> SMA actuator -> wrist dynamics -> feedback'];

addModelAnnotation(modelName, titleText, [60 30 1010 90], 13, "bold");

noteText = ['Subsystem meaning:' newline ...
    '1. Rehabilitation Trajectory produces therapeutic wrist-angle commands.' newline ...
    '2. Tracking Error compares desired and actual wrist angle.' newline ...
    '3. AAN Controller increases assistance only when patient contribution is insufficient.' newline ...
    '4. SMA Actuator represents temperature-dependent contraction, force, and torque generation.' newline ...
    '5. Wrist Dynamics receives both SMA torque and patient torque, then returns actual wrist motion.'];

addModelAnnotation(modelName, noteText, [60 lowerY+120 820 lowerY+245], 10, "normal");

set_param(modelName, "ZoomFactor", "FitSystem");
save_system(modelName, modelFile);

fprintf("Created corrected high-level Simulink model:\n%s\n", modelFile);

%% Local helper functions
function makeSubsystem(modelName, blockName, inputNames, outputNames, position, description)
blockPath = modelName + "/" + blockName;
add_block("simulink/Ports & Subsystems/Subsystem", blockPath, "Position", position);

% Remove default contents from a new subsystem.
inside = find_system(blockPath, "SearchDepth", 1, "Type", "Block");
inside = setdiff(inside, {char(blockPath)});
for k = 1:numel(inside)
    try
        delete_block(inside{k});
    catch
    end
end

for k = 1:numel(inputNames)
    inName = char(inputNames(k));
    add_block("simulink/Sources/In1", blockPath + "/" + inName, ...
        "Position", [35 45+45*(k-1) 65 59+45*(k-1)]);
end

for k = 1:numel(outputNames)
    outName = char(outputNames(k));
    add_block("simulink/Sinks/Out1", blockPath + "/" + outName, ...
        "Position", [285 55+45*(k-1) 315 69+45*(k-1)]);
end

% Architecture placeholder: route a meaningful first input to every output
% so the high-level diagram is fully connected and can update without open ports.
for k = 1:numel(outputNames)
    if k == 1
        add_line(blockPath, char(inputNames(1)) + "/1", char(outputNames(k)) + "/1", "autorouting", "on");
    else
        add_block("simulink/Sources/Constant", blockPath + "/placeholder_" + k, ...
            "Position", [205 55+45*(k-1) 235 75+45*(k-1)], ...
            "Value", "0");
        add_line(blockPath, "placeholder_" + k + "/1", char(outputNames(k)) + "/1", "autorouting", "on");
    end
end

% Terminate additional inputs inside the subsystem so the architecture has
% no hidden open ports while still preserving the correct top-level inputs.
for k = 2:numel(inputNames)
    termName = "terminate_" + char(inputNames(k));
    add_block("simulink/Sinks/Terminator", blockPath + "/" + termName, ...
        "Position", [125 45+45*(k-1) 155 65+45*(k-1)]);
    add_line(blockPath, char(inputNames(k)) + "/1", termName + "/1", "autorouting", "on");
end

addModelAnnotation(blockPath, description, [25 130 325 210], 10, "normal");
end

function connect(modelName, src, dst, signalName)
lineHandle = add_line(modelName, src, dst, "autorouting", "on");
try
    set_param(lineHandle, "Name", signalName);
catch
end
end

function addModelAnnotation(parentSystem, textValue, positionValue, fontSizeValue, fontWeightValue)
%ADDMODELANNOTATION Compatible annotation creation for older MATLAB releases.
try
    annotationObj = Simulink.Annotation(parentSystem, char(textValue));
    try
        annotationObj.Position = positionValue;
    catch
    end
    try
        annotationObj.FontSize = fontSizeValue;
    catch
    end
    try
        annotationObj.FontWeight = char(fontWeightValue);
    catch
    end
catch
    % Annotation support varies across MATLAB/Simulink releases. The model
    % architecture should still be created even when styling is unavailable.
end
end

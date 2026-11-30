function plot_all_results(simulationStore, allResults, projectRoot)
%PLOT_ALL_RESULTS Creates all figures required for practical evidence.

figDir = fullfile(projectRoot, "results", "figures");

for k = 1:numel(simulationStore)
    sim = simulationStore(k).data;
    movement = matlab.lang.makeValidName(simulationStore(k).movement);
    scenario = matlab.lang.makeValidName(simulationStore(k).scenario);
    baseName = sprintf("%02d_%s_%s", k, movement, scenario);

    fig = figure("Visible", "off", "Color", "w");
    tiledlayout(3, 1, "Padding", "compact", "TileSpacing", "compact");

    nexttile;
    plot(sim.t, rad2deg(sim.thetaDesired), "k--", "LineWidth", 1.2); hold on;
    plot(sim.t, rad2deg(sim.thetaActual), "b", "LineWidth", 1.2);
    grid on; ylabel("Angle (deg)");
    title(strrep(sprintf("%s - %s", simulationStore(k).movement, simulationStore(k).scenario), "_", " "));
    legend("Desired", "Actual", "Location", "best");

    nexttile;
    plot(sim.t, rad2deg(sim.trackingError), "r", "LineWidth", 1.1);
    grid on; ylabel("Error (deg)");

    nexttile;
    plot(sim.t, sim.assistTorque, "m", "LineWidth", 1.1); hold on;
    plot(sim.t, sim.patientTorque, "g", "LineWidth", 1.1);
    grid on; ylabel("Torque (N.m)"); xlabel("Time (s)");
    legend("Assist torque", "Patient torque", "Location", "best");

    save_figure(fig, fullfile(figDir, baseName + "_tracking.png"));
    close(fig);

    fig = figure("Visible", "off", "Color", "w");
    tiledlayout(3, 1, "Padding", "compact", "TileSpacing", "compact");

    nexttile;
    plot(sim.t, sim.smaTemperature, "LineWidth", 1.1);
    grid on; ylabel("Temperature (deg C)");
    title("SMA actuator response");

    nexttile;
    plot(sim.t, 1000*sim.smaDisplacement, "LineWidth", 1.1);
    grid on; ylabel("Displacement (mm)");

    nexttile;
    plot(sim.t, sim.smaForce, "LineWidth", 1.1);
    grid on; ylabel("Force (N)"); xlabel("Time (s)");

    save_figure(fig, fullfile(figDir, baseName + "_sma.png"));
    close(fig);
end

fig = figure("Visible", "off", "Color", "w");
[caseLabels, rmseValues] = get_summary_columns(allResults);
bar(1:numel(rmseValues), rmseValues);
grid on;
ylabel("RMSE (deg)");
title("Tracking Error Comparison Across Patient Conditions");
xticks(1:numel(rmseValues));
xticklabels(caseLabels);
xtickangle(45);
save_figure(fig, fullfile(figDir, "summary_rmse_comparison.png"));
close(fig);
end

function [caseLabels, rmseValues] = get_summary_columns(allResults)
%GET_SUMMARY_COLUMNS Supports both newer and older MATLAB table naming rules.

names = allResults.Properties.VariableNames;

movementIdx = find(strcmp(names, "Movement"), 1);
conditionIdx = find(strcmp(names, "PatientCondition"), 1);
rmseIdx = find(strcmp(names, "RMSE_deg"), 1);

if isempty(movementIdx)
    movementIdx = 2;
end
if isempty(conditionIdx)
    conditionIdx = 3;
end
if isempty(rmseIdx)
    rmseIdx = 4;
end

movement = allResults{:, movementIdx};
patientCondition = allResults{:, conditionIdx};
rmseValues = allResults{:, rmseIdx};

if iscell(movement)
    movement = string(movement);
end
if iscell(patientCondition)
    patientCondition = string(patientCondition);
end

caseLabels = string(movement) + " - " + string(patientCondition);
end

function save_figure(fig, path)
if exist("exportgraphics", "file") == 2
    exportgraphics(fig, path, "Resolution", 300);
else
    saveas(fig, path);
end
end

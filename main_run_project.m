%% Soft Continuum Robotic Wrist Rehabilitation Device
% Shape Memory Alloy Actuation with Assist-as-Needed Control
% Full practical simulation project.
%
% Run this file from the project root folder.

clear; clc; close all;

projectRoot = fileparts(mfilename("fullpath"));
addpath(fullfile(projectRoot, "src"));

params = project_parameters();
scenarios = define_scenarios();

if ~exist(fullfile(projectRoot, "results", "figures"), "dir")
    mkdir(fullfile(projectRoot, "results", "figures"));
end
if ~exist(fullfile(projectRoot, "results", "tables"), "dir")
    mkdir(fullfile(projectRoot, "results", "tables"));
end

allResults = table();
simulationStore = struct();

fprintf("Running SMA wrist rehabilitation practical simulations...\n");

caseId = 1;
for m = 1:numel(params.movements)
    movementName = params.movements(m).name;
    for s = 1:numel(scenarios)
        scenario = scenarios(s);
        fprintf("Case %02d: %s | %s\n", caseId, movementName, scenario.name);

        sim = run_rehab_simulation(params, params.movements(m), scenario);
        metrics = calculate_metrics(sim.t, sim.thetaDesired, sim.thetaActual, sim.assistTorque);

        simulationStore(caseId).movement = movementName;
        simulationStore(caseId).scenario = scenario.name;
        simulationStore(caseId).data = sim;
        simulationStore(caseId).metrics = metrics;

        newRow = table( ...
            caseId, string(movementName), string(scenario.name), ...
            metrics.RMSE_deg, metrics.SteadyStateError_deg, ...
            metrics.MaxOvershoot_deg, metrics.SettlingTime_s, ...
            metrics.ResponseTime_s, metrics.PeakAssistTorque_Nm, ...
            "VariableNames", ["CaseID","Movement","PatientCondition", ...
            "RMSE_deg","SteadyStateError_deg","MaxOvershoot_deg", ...
            "SettlingTime_s","ResponseTime_s","PeakAssistTorque_Nm"]);

        allResults = [allResults; newRow]; %#ok<AGROW>
        caseId = caseId + 1;
    end
end

resultsPath = fullfile(projectRoot, "results", "tables", "rehabilitation_metrics.csv");
writetable(allResults, resultsPath);

save(fullfile(projectRoot, "results", "simulation_store.mat"), ...
    "simulationStore", "allResults", "params");

plot_all_results(simulationStore, allResults, projectRoot);

disp(" ");
disp("Simulation completed successfully.");
disp("Metrics saved to:");
disp(resultsPath);
disp("Figures saved to results/figures.");


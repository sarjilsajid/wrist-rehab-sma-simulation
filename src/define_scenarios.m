function scenarios = define_scenarios()
%DEFINE_SCENARIOS Patient impairment conditions used in the practical tests.

scenarios(1).name = "Healthy";
scenarios(1).patientContribution = 0.95;
scenarios(1).voluntaryDelay = 0.03;
scenarios(1).disturbanceScale = 0.15;

scenarios(2).name = "Mild impairment";
scenarios(2).patientContribution = 0.72;
scenarios(2).voluntaryDelay = 0.06;
scenarios(2).disturbanceScale = 0.25;

scenarios(3).name = "Moderate impairment";
scenarios(3).patientContribution = 0.48;
scenarios(3).voluntaryDelay = 0.10;
scenarios(3).disturbanceScale = 0.40;

scenarios(4).name = "Severe impairment";
scenarios(4).patientContribution = 0.20;
scenarios(4).voluntaryDelay = 0.16;
scenarios(4).disturbanceScale = 0.60;
end


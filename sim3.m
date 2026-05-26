%% Simulation 3: Low-Power Sleep-Based Operation
% ESP32-C3 vs nRF52840
% One packet transmitted every 300 seconds
% Logarithmic plots/graphs

clear; clc; close all;

%% General simulation parameters

batteryCapacity_mAh = 1000;      % Battery capacity
supplyVoltage_V = 3.3;           % Supply voltage

simulationDays = 30;             
simulationHours = simulationDays * 24;

txInterval_s = 300;              % Transmission interval
txDuration_s = 0.1;              % Transmission duration per packet
sleepDuration_s = txInterval_s - txDuration_s;

numTransmissions = simulationHours * 3600 / txInterval_s;

%% Device parameters

devices = ["ESP32-C3", "nRF52840"];

% Current values in mA
txCurrent_mA = [335, 5.3];          % ESP32-C3 Wi-Fi TX, nRF52840 BLE TX
sleepCurrent_mA = [0.005, 0.0015];  % Deep sleep current

%% Calculations

cycleTime_s = txInterval_s;

avgCurrent_mA = (txCurrent_mA .* txDuration_s + ...
                 sleepCurrent_mA .* sleepDuration_s) ./ cycleTime_s;

consumedCapacity_mAh = avgCurrent_mA * simulationHours;

remainingCapacity_mAh = batteryCapacity_mAh - consumedCapacity_mAh;
remainingCapacity_mAh(remainingCapacity_mAh < 0) = 0;

remainingBattery_percent = (remainingCapacity_mAh / batteryCapacity_mAh) * 100;

batteryLifetime_h = batteryCapacity_mAh ./ avgCurrent_mA;
batteryLifetime_days = batteryLifetime_h / 24;

energyConsumed_mWh = consumedCapacity_mAh * supplyVoltage_V;
energyPerTransmission_mWh = energyConsumed_mWh / numTransmissions;

%% Display results, console logg

fprintf('===== Simulation 3: Low-Power Sleep-Based Operation =====\n');
fprintf('Simulation duration: %.0f days / %.0f hours\n', simulationDays, simulationHours);
fprintf('Transmission interval: %.1f s\n', txInterval_s);
fprintf('Transmission duration: %.1f s\n', txDuration_s);
fprintf('Sleep duration per cycle: %.1f s\n', sleepDuration_s);
fprintf('Total transmissions: %.0f\n\n', numTransmissions);

for i = 1:length(devices)
    fprintf('--- %s ---\n', devices(i));
    fprintf('Average current: %.6f mA\n', avgCurrent_mA(i));
    fprintf('Consumed capacity after %.0f days: %.6f mAh\n', ...
        simulationDays, consumedCapacity_mAh(i));
    fprintf('Remaining battery: %.4f %%\n', remainingBattery_percent(i));
    fprintf('Estimated battery lifetime: %.2f h / %.2f days\n', ...
        batteryLifetime_h(i), batteryLifetime_days(i));
    fprintf('Energy consumed: %.6f mWh\n', energyConsumed_mWh(i));
    fprintf('Energy per transmission: %.8f mWh\n\n', energyPerTransmission_mWh(i));
end

%% Results table

resultsTable = table(devices', txCurrent_mA', sleepCurrent_mA', avgCurrent_mA', ...
    consumedCapacity_mAh', remainingBattery_percent', batteryLifetime_h', ...
    batteryLifetime_days', energyConsumed_mWh', energyPerTransmission_mWh', ...
    'VariableNames', {'Device', 'TxCurrent_mA', 'SleepCurrent_mA', ...
    'AverageCurrent_mA', 'ConsumedCapacity_mAh', 'RemainingBattery_percent', ...
    'BatteryLifetime_h', 'BatteryLifetime_days', 'EnergyConsumed_mWh', ...
    'EnergyPerTransmission_mWh'});

disp(resultsTable);

writetable(resultsTable, 'simulation3_low_power_sleep_results.csv');

%% Time vector for battery evolution (30 days)

time_days = linspace(0, simulationDays, 500);

batteryPercentOverTime = zeros(length(devices), length(time_days));

for i = 1:length(devices)
    consumedOverTime_mAh = avgCurrent_mA(i) .* (time_days * 24);
    remainingOverTime_percent = 100 - ...
        (consumedOverTime_mAh / batteryCapacity_mAh) * 100;
    remainingOverTime_percent(remainingOverTime_percent < 0) = 0;
    batteryPercentOverTime(i, :) = remainingOverTime_percent;
end

%% Plot 1: Battery percentage over 30 days

figure;
plot(time_days, batteryPercentOverTime(1, :), 'LineWidth', 2);
hold on;
plot(time_days, batteryPercentOverTime(2, :), 'LineWidth', 2);
xlabel('Time (days)');
ylabel('Remaining Battery (%)');
title('Battery Percentage Over Time - Low-Power Sleep Operation');
legend(devices, 'Location', 'best');
grid on;

%% Plot 2: Average current comparison with value labels

figure;
bar(avgCurrent_mA);
set(gca, 'XTickLabel', devices);
ylabel('Average Current (mA)');
title('Average Current Consumption - Low-Power Sleep Operation');
grid on;

for i = 1:length(avgCurrent_mA)
    text(i, avgCurrent_mA(i), sprintf('%.6f mA', avgCurrent_mA(i)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom');
end

%% Plot 3: Average current comparison, logarithmic scale

figure;
bar(avgCurrent_mA);
set(gca, 'XTickLabel', devices);
set(gca, 'YScale', 'log');
ylabel('Average Current (mA) - Log Scale');
title('Average Current Consumption - Low-Power Sleep Operation (Log Scale)');
grid on;

for i = 1:length(avgCurrent_mA)
    text(i, avgCurrent_mA(i), sprintf('%.6f', avgCurrent_mA(i)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom');
end

%% Plot 4: Estimated battery lifetime

figure;
bar(batteryLifetime_days);
set(gca, 'XTickLabel', devices);
ylabel('Estimated Battery Lifetime (days)');
title('Estimated Battery Lifetime - Low-Power Sleep Operation');
grid on;

for i = 1:length(batteryLifetime_days)
    text(i, batteryLifetime_days(i), sprintf('%.1f days', batteryLifetime_days(i)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom');
end

%% Plot 5: Estimated battery lifetime, logarithmic scale

figure;
bar(batteryLifetime_days);
set(gca, 'XTickLabel', devices);
set(gca, 'YScale', 'log');
ylabel('Estimated Battery Lifetime (days) - Log Scale');
title('Estimated Battery Lifetime - Low-Power Sleep Operation (Log Scale)');
grid on;

for i = 1:length(batteryLifetime_days)
    text(i, batteryLifetime_days(i), sprintf('%.1f', batteryLifetime_days(i)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom');
end

%% Plot 6: Total energy consumed

figure;
bar(energyConsumed_mWh);
set(gca, 'XTickLabel', devices);
ylabel('Energy Consumed (mWh)');
title('Total Energy Consumed After 30 Days');
grid on;

for i = 1:length(energyConsumed_mWh)
    text(i, energyConsumed_mWh(i), sprintf('%.4f mWh', energyConsumed_mWh(i)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom');
end

%% Plot 7: Total energy consumed, logarithmic scale

figure;
bar(energyConsumed_mWh);
set(gca, 'XTickLabel', devices);
set(gca, 'YScale', 'log');
ylabel('Energy Consumed (mWh) - Log Scale');
title('Total Energy Consumed After 30 Days (Log Scale)');
grid on;

for i = 1:length(energyConsumed_mWh)
    text(i, energyConsumed_mWh(i), sprintf('%.4f', energyConsumed_mWh(i)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom');
end

%% Plot 8: Energy per transmission

figure;
bar(energyPerTransmission_mWh);
set(gca, 'XTickLabel', devices);
ylabel('Energy per Transmission (mWh)');
title('Energy per Transmission - Low-Power Sleep Operation');
grid on;

for i = 1:length(energyPerTransmission_mWh)
    text(i, energyPerTransmission_mWh(i), sprintf('%.8f', energyPerTransmission_mWh(i)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom');
end

%% Scenario comparison
% Compare average current across all three simulations
% Simulation 1: 1 s interval
% Simulation 2: 60 s interval
% Simulation 3: 300 s interval

scenarioNames = ["1 s", "60 s", "300 s"];
scenarioIntervals_s = [1, 60, 300];

avgCurrentAllScenarios_mA = zeros(length(devices), length(scenarioIntervals_s));

for s = 1:length(scenarioIntervals_s)
    interval = scenarioIntervals_s(s);
    sleepTime = interval - txDuration_s;

    avgCurrentAllScenarios_mA(:, s) = ...
        (txCurrent_mA .* txDuration_s + sleepCurrent_mA .* sleepTime) ./ interval;
end

figure;
plot(scenarioIntervals_s, avgCurrentAllScenarios_mA(1, :), '-o', 'LineWidth', 2);
hold on;
plot(scenarioIntervals_s, avgCurrentAllScenarios_mA(2, :), '-o', 'LineWidth', 2);
xlabel('Transmission Interval (s)');
ylabel('Average Current (mA)');
title('Effect of Transmission Interval on Average Current');
legend(devices, 'Location', 'best');
grid on;

%% Scenario comparison, logarithmic scale

figure;
semilogy(scenarioIntervals_s, avgCurrentAllScenarios_mA(1, :), '-o', 'LineWidth', 2);
hold on;
semilogy(scenarioIntervals_s, avgCurrentAllScenarios_mA(2, :), '-o', 'LineWidth', 2);
xlabel('Transmission Interval (s)');
ylabel('Average Current (mA) - Log Scale');
title('Effect of Duty Cycling on Average Current Consumption');
legend(devices, 'Location', 'best');
grid on;

%% Scenario comparison table

scenarioTable = table(scenarioNames', scenarioIntervals_s', ...
    avgCurrentAllScenarios_mA(1, :)', avgCurrentAllScenarios_mA(2, :)', ...
    'VariableNames', {'Scenario', 'TransmissionInterval_s', ...
    'ESP32C3_AverageCurrent_mA', 'nRF52840_AverageCurrent_mA'});

disp(scenarioTable);

writetable(scenarioTable, 'scenario_average_current_comparison.csv');

fprintf('Results saved to simulation3_low_power_sleep_results.csv\n');
fprintf('Scenario comparison saved to scenario_average_current_comparison.csv\n');
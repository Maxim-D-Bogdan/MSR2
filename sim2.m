%% Simulation 2: Periodic Transmission Scenario
% ESP32-C3 vs nRF52840
% One packet transmitted every 60 seconds

clear; clc; close all;

%% General simulation parameters

batteryCapacity_mAh = 1000;     % Battery capacity
supplyVoltage_V = 3.3;          % Supply voltage
simulationHours = 24;           % Simulation duration

txInterval_s = 60;              % Transmission interval
txDuration_s = 0.1;             % Transmission duration per packet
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

fprintf('===== Simulation 2: Periodic Transmission Scenario =====\n');
fprintf('Simulation duration: %.1f hours\n', simulationHours);
fprintf('Transmission interval: %.1f s\n', txInterval_s);
fprintf('Transmission duration: %.1f s\n', txDuration_s);
fprintf('Sleep duration per cycle: %.1f s\n', sleepDuration_s);
fprintf('Total transmissions: %.0f\n\n', numTransmissions);

for i = 1:length(devices)
    fprintf('--- %s ---\n', devices(i));
    fprintf('Average current: %.6f mA\n', avgCurrent_mA(i));
    fprintf('Consumed capacity after %.1f h: %.6f mAh\n', simulationHours, consumedCapacity_mAh(i));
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

%% Time vector for battery evolution

time_h = linspace(0, simulationHours, 500);

batteryPercentOverTime = zeros(length(devices), length(time_h));

for i = 1:length(devices)
    consumedOverTime_mAh = avgCurrent_mA(i) .* time_h;
    remainingOverTime_percent = 100 - (consumedOverTime_mAh / batteryCapacity_mAh) * 100;
    remainingOverTime_percent(remainingOverTime_percent < 0) = 0;
    batteryPercentOverTime(i, :) = remainingOverTime_percent;
end

%% Plot 1: Average current comparison

figure;
bar(avgCurrent_mA);
set(gca, 'XTickLabel', devices);
ylabel('Average Current (mA)');
title('Average Current Consumption - Periodic Transmission');
grid on;

%% Plot 2: Battery lifetime comparison

figure;
bar(batteryLifetime_days);
set(gca, 'XTickLabel', devices);
ylabel('Estimated Battery Lifetime (days)');
title('Estimated Battery Lifetime - Periodic Transmission');
grid on;

%% Plot 3: Battery percentage over 24 hours

figure;
plot(time_h, batteryPercentOverTime(1, :), 'LineWidth', 2);
hold on;
plot(time_h, batteryPercentOverTime(2, :), 'LineWidth', 2);
xlabel('Time (hours)');
ylabel('Remaining Battery (%)');
title('Battery Percentage Over Time - Periodic Transmission');
legend(devices, 'Location', 'best');
grid on;

%% Plot 4: Energy consumed after 24 hours

figure;
bar(energyConsumed_mWh);
set(gca, 'XTickLabel', devices);
ylabel('Energy Consumed (mWh)');
title('Total Energy Consumed After 24 Hours - Periodic Transmission');
grid on;

%% Plot 5: Energy per transmission

figure;
bar(energyPerTransmission_mWh);
set(gca, 'XTickLabel', devices);
ylabel('Energy per Transmission (mWh)');
title('Energy per Transmission - Periodic Transmission');
grid on;

%% Save results

writetable(resultsTable, 'simulation2_periodic_transmission_results.csv');

fprintf('Results saved to simulation2_periodic_transmission_results.csv\n');
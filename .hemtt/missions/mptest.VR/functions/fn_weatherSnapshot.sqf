/*
* Author: Zorn
* The weather on this machine right now.
*
* Arguments:
* None
*
* Return Value:
* 0: CBA_missionTime <NUMBER>
* 1: Overcast <NUMBER>
* 2: Rain <NUMBER>
* 3: Humidity <NUMBER>
* 4: Fall speed of the rain parameters. Tells the snow of the mission (2.5), the snow of the storm (6) and rain (25) apart <NUMBER>
* 5: Rain parameters are snow <BOOL>
* 6: Wind in m/s <NUMBER>
* 7: Gusts, waves, lightnings <ARRAY>
* 8: A loop for these values runs (clients only) <BOOL>
* 9: ACE's temperature, 999 if there is none <NUMBER>
*
* Example:
* call mptest_fnc_weatherSnapshot;
*
* Public: No
*/

[CBA_missionTime, overcast, rain, humidity, rainParams param [5, -1], rainParams param [15, false], vectorMagnitude wind, [gusts, waves, lightnings], !isNil "storm_fx_weather_localHandle" || { !isNil "storm_fx_wind_engineGustsHandle" }, missionNamespace getVariable ["ace_weather_currentTemperature", 999]]

// CBA settings of the autotest. Forced settings of this PC still come first, see the weather suite for the wind simulation.
force force ace_weather_enabled = true;
force force ace_weather_windSimulation = true;
force force ace_weather_updateInterval = 5;
// Nobody can become a Zeus by hand during the tests (self-interaction of ACE): a Zeus is never a target, so the tests of
// lightning and debris would fail.
force force ace_zeus_canCreateZeus = -1;

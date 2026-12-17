'use strict';

const assert = require('node:assert/strict');
const { condition, temperature, metric, forecast } = require('../com.theandreyzakharov.fifine.weather.sdPlugin/plugin/model.js');

const sample = {
  current: { temperature_2m: -7.2, relative_humidity_2m: 83, wind_speed_10m: 12.4, uv_index: null },
  daily: {
    time: ['2026-12-16', '2026-12-17'],
    temperature_2m_max: [-3.2, 1.2], temperature_2m_min: [-9.6, -4.4],
    weather_code: [3, 61], precipitation_probability_max: [20, 75]
  }
};

assert.equal(temperature(-7.2, 'celsius'), '-7°');
assert.equal(temperature(-7.2, 'fahrenheit'), '19°');
assert.equal(temperature(null, 'celsius'), '—');
assert.equal(condition(61).type, 'rain');
assert.equal(condition(0, 0).type, 'moon');
assert.equal(metric(sample, 'humidity', { dayOffset: 0 }).value, '83%');
assert.equal(metric(sample, 'wind', { dayOffset: 0 }).unit, 'km/h');
assert.equal(metric(sample, 'uv', { dayOffset: 0 }).value, '—');
assert.equal(metric(sample, 'rainChance', { dayOffset: 1 }).value, '75%');
assert.equal(forecast(sample, 1, 'celsius').label, 'TOMORROW');
assert.equal(forecast(sample, 1, 'celsius').high, '1°');
assert.equal(forecast(sample, 1, 'celsius').low, '-4°');
console.log('weather model: ok');

assert.equal(metric(sample,'wind',{wind:'m/s'}).value,'3.4');
assert.equal(metric({current:{pressure_msl:1013}},'pressure',{mmHg:true}).value,'760');
assert.equal(metric({daily:{sunset:['2026-01-01T18:45']}},'sunset',{hour12:true}).value,'6:45');
assert.equal(metric({air:{pm2_5:[null]}},'pm2',{}).value,'—');
assert.equal(condition(67).type,'frozen');
assert.equal(condition(96).type,'hail');

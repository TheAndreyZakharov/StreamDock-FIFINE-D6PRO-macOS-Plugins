'use strict';

const WeatherRenderer = (() => {
  let style = {};
  function text(ctx, value, x, y, size, color = '#f5f9fc', weight = '600', fit) {
    color = style.foreground || '#ffffff';
    size *= Math.max(0.75,Math.min(1.2,(Number(style.size) || 100)/100));
    ctx.fillStyle = color;
    ctx.textAlign = 'center';
    ctx.font = `${weight} ${size}px system-ui, sans-serif`;
    if (fit) {
      const width = ctx.measureText(String(value)).width;
      if (width > fit) ctx.font = `${weight} ${size * fit / width}px system-ui, sans-serif`;
    }
    ctx.fillText(String(value), x, y, fit || 115);
  }

  function cloud(ctx, color) {
    ctx.fillStyle = color;
    ctx.beginPath();
    ctx.arc(49, 55, 11, Math.PI, 0);
    ctx.arc(65, 49, 15, Math.PI, 0);
    ctx.arc(79, 55, 10, Math.PI, 0);
    ctx.lineTo(89, 64);
    ctx.lineTo(39, 64);
    ctx.closePath();
    ctx.fill();
  }

  function icon(ctx, type, color, phase, y = 42, scale = 0.75) {
    ctx.save();
    color=style.accent||color;
    if(style.accent) {
      ctx.shadowColor=style.accent+'44';
      ctx.shadowBlur=3+Math.sin(phase);
    }
    ctx.translate(63 + 2*Math.sin(phase),y+1.5*Math.sin(phase));
    ctx.scale(scale,scale); ctx.translate(-63,-54);
    ctx.strokeStyle = color;
    ctx.fillStyle = color;
    ctx.lineWidth = Math.min(6,Math.max(2,Number(style.stroke)||3));
    ctx.lineCap = 'round';
    if (type === 'sun' || type === 'partly') {
      ctx.fillStyle=ctx.strokeStyle=type==='partly'?(style.secondary||style.accent||'#ffd074'):color;
      ctx.beginPath(); ctx.arc(type === 'partly' ? 52 : 63, 48, 13, 0, 2 * Math.PI); ctx.fill();
      for (let i = 0; i < 8; i++) {
        const a = i * Math.PI / 4 + phase / 8;
        const x = type === 'partly' ? 52 : 63;
        ctx.beginPath();
        ctx.moveTo(x + Math.cos(a) * 19, 48 + Math.sin(a) * 19);
        ctx.lineTo(x + Math.cos(a) * 25, 48 + Math.sin(a) * 25);
        ctx.stroke();
      }
      if (type === 'partly') cloud(ctx, style.secondary||style.accent||'#d4e6f2');
    } else if (type === 'moon' || type === 'partlyNight') {
      ctx.beginPath(); ctx.arc(63, 48, 22, 0, 2 * Math.PI); ctx.fill();
      ctx.fillStyle = style.background || '#000000';
      ctx.beginPath(); ctx.arc(74, 38, 19, 0, 2 * Math.PI); ctx.fill();
      ctx.fillStyle=style.secondary||style.accent||'#ccdfff';
      for(let i=0;i<2;i++){
        const r=1.8+Math.sin(phase*2+i*2);
        ctx.beginPath();ctx.arc(77+i*7,30+i*15,r,0,Math.PI*2);ctx.fill();
      }
      if (type==='partlyNight') cloud(ctx,style.secondary||style.accent||'#cee4f7');
    } else if (['cloud','rain','drizzle','snow','storm','heavy','frozen','showers','blizzard','hail'].includes(type)) {
      cloud(ctx, color);
      if (['rain','heavy','frozen','drizzle','showers'].includes(type)) {
        ctx.strokeStyle = style.secondary||style.accent||'#68c5f7';
        for (let i = 0; i < (type==='heavy'?5:3); i++) {
          const x = 48 + i * (type==='heavy'?8:15) + Math.sin(phase + i) * 2;
          const fall=(phase/Math.PI+i*0.37)%1;
          ctx.globalAlpha=Math.sin(fall*Math.PI);
          ctx.beginPath(); ctx.moveTo(x, 65 + 14*fall);
          ctx.lineTo(x - (type==='showers'?9:4), (type === 'drizzle' ? 71 : 77) + 14*fall);
          ctx.stroke();ctx.globalAlpha=1;
          if(type==='frozen'){ctx.fillStyle='#fff';ctx.fillRect(x-5,86,4,4);}
        }
      }
      if (['snow','blizzard','hail'].includes(type)) {
        for (let i=0; i<(type==='blizzard'?6:3); i++) {
          const x=45+(i%3)*17 + 2*Math.sin(phase+i), y=74+Math.floor(i/3)*12 + 4*Math.sin(2*phase+i);
          if(type==='hail'){ctx.beginPath();ctx.arc(x,y,4,0,2*Math.PI);ctx.fill();continue;}
          for(let j=0;j<3;j++){
            const dx=5*Math.cos(j*Math.PI/3+phase),dy=5*Math.sin(j*Math.PI/3+phase);
            ctx.beginPath();ctx.moveTo(x-dx,y-dy);ctx.lineTo(x+dx,y+dy);ctx.stroke();
          }
        }
      }
      if (type === 'storm') {
        ctx.globalAlpha=0.7+0.3*Math.cos(phase*2); ctx.fillStyle = style.secondary||style.accent||'#ffd581';
        ctx.beginPath(); ctx.moveTo(65, 66); ctx.lineTo(54, 80); ctx.lineTo(64, 80);
        ctx.lineTo(57, 93); ctx.lineTo(76, 74); ctx.lineTo(65, 74); ctx.closePath(); ctx.fill();
      }
    } else if (type === 'fog') {
      for (let i = 0; i < 3; i++) {
        ctx.beginPath(); ctx.moveTo(38+6*Math.sin(phase+i), 40 + i * 14); ctx.lineTo(88+6*Math.sin(phase+i), 40 + i * 14); ctx.stroke();
      }
    } else {
      ctx.beginPath(); ctx.arc(63, 48, 20, 0, 2 * Math.PI); ctx.stroke();
    }
    ctx.restore();
  }

  function breeze(ctx,phase,color,y) {
    ctx.save();
    ctx.lineCap='round'; ctx.lineWidth=3;
    for(let i=-1;i<=1;i++) {
      const x=63+7*Math.sin(phase+i*1.7);
      const width=i===0?19:13;
      ctx.strokeStyle=style.accent || color;
      ctx.globalAlpha=i===0?1:0.6;
      ctx.beginPath();ctx.moveTo(x-width,y+6*i);ctx.lineTo(x+width,y+6*i);ctx.stroke();
    }
    ctx.restore();
  }

  function title(state) {
    return String(style.title || '') || (state.snapshot && state.settings.city) || 'WEATHER';
  }

  function footer(ctx, state) {
    const label = state.status || title(state);
    text(ctx, label.slice(0, 17).toUpperCase(), 63, 116, 10, state.status ? '#efb48c' : '#9db9c8');
  }

  function unadorned(ctx, state, mode, weather) {
    const { snapshot, settings, status } = state;
    const titled = style.showTitle !== false;
    const put = (value, y, size, width = 112, x = 63) =>
      text(ctx, value, x, y, size, undefined, '600', width);
    // Status and title use independent rows. Empty/error faces have the
    // prompt itself as their main readout.
    const extraStatus = Boolean(status && titled && snapshot);
    if (titled) put(title(state).slice(0, 17).toUpperCase(), 119, 10);
    if (!snapshot) {
      put(status || 'SET CITY', titled ? 67 : 75, titled ? 25 : 31);
      return;
    }
    if (status) put(status, titled ? 106 : 119, 9);
    const full = !titled && !status;
    if (mode === 'current') {
      put(weather.type === 'unknown' ? 'CONDITION UNKNOWN' : weather.label, full ? 34 : 29, full ? 17 : 15);
      put(WeatherModel.temperature(snapshot.current.temperature_2m, settings.unit),
          full ? 91 : 78, full ? 53 : 46);
    } else if (mode === 'metric') {
      const data = WeatherModel.metric(snapshot, state.action === 'carousel' ? 'humidity' : settings.metric, settings);
      put(data.label, 23, 13);
      const words = data.kind === 'condition' ? data.value.split(' ') : [];
      if (words.length > 1) {
        put(words[0], full ? 60 : 55, full ? 32 : 26);
        put(words.slice(1).join(' '), full ? 98 : 86, full ? 32 : 26);
      } else {
        put(data.value, data.unit ? 74 : full ? 91 : 80, data.value.length > 4 ? 39 : data.unit ? 49 : 53);
      }
      if (data.unit) put(data.unit, full ? 105 : 92, full ? 18 : 16);
    } else if (mode === 'forecast') {
      const offset = state.action === 'carousel' ? 1 : settings.dayOffset;
      const day = WeatherModel.forecast(snapshot, offset, settings.unit);
      put(day.label || `DAY ${offset + 1}`, 17, 12);
      put(day.condition.type === 'unknown' ? 'CONDITION UNKNOWN' : day.condition.label, 39, 15);
      put(`${day.high} / ${day.low}`, full ? 80 : 73, full ? 32 : 27);
      put(`RAIN ${day.chance}`, full ? 109 : extraStatus ? 92 : 96, full ? 16 : 13);
    } else if (mode === 'overview') {
      put(WeatherModel.temperature(snapshot.current.temperature_2m, settings.unit),
          full ? 47 : 41, full ? 43 : 36);
      const humidity = WeatherModel.metric(snapshot, 'humidity', settings);
      const wind = WeatherModel.metric(snapshot, 'wind', settings);
      const rain = WeatherModel.metric(snapshot, 'rain', settings);
      put('HUM', full ? 67 : 59, 11, 48, 30);
      put('WIND', full ? 67 : 59, 11, 48, 94);
      put(humidity.value, full ? 89 : 77, full ? 20 : 17, 50, 30);
      put([wind.value, wind.unit].filter(Boolean).join(' '), full ? 89 : 77, full ? 20 : 17, 54, 94);
      put(['RAIN', rain.value, rain.unit].filter(Boolean).join(' '),
          full ? 113 : extraStatus ? 94 : 97, full ? 15 : 12);
    }
  }

  // Reallocate the footer space to the data, not an empty strip. Status
  // messages (such as STALE) still have a slot independent of the title.
  function titleless(ctx, state, mode, weather, phase) {
    const { snapshot, settings, status } = state;
    const put = (value, y, size, width = 112, x = 63) =>
      text(ctx, value, x, y, size, undefined, '600', width);
    if (!snapshot) {
      icon(ctx, 'partly', '#ffc361', phase, 46, 1.03);
      put(status || 'SET CITY', 105, 25);
      return;
    }

    if (mode === 'current') {
      icon(ctx, weather.type, weather.color, phase, 36, 0.87);
      put(WeatherModel.temperature(snapshot.current.temperature_2m, settings.unit),
          status ? 105 : 112, status ? 35 : 41);
    } else if (mode === 'metric') {
      const data = WeatherModel.metric(snapshot, state.action === 'carousel' ? 'humidity' : settings.metric, settings);
      put(data.label, 17, 12);
      breeze(ctx, phase, data.color, 34);
      const words = data.kind === 'condition' ? data.value.split(' ') : [];
      if (words.length > 1) {
        put(words[0], 71, 24);
        put(words.slice(1).join(' '), 98, 24);
      } else {
        put(data.value, data.unit ? 83 : 94, data.value.length > 4 ? 34 : 45);
      }
      if (data.unit) put(data.unit, 107, 15);
    } else if (mode === 'forecast') {
      const offset = state.action === 'carousel' ? 1 : settings.dayOffset;
      const day = WeatherModel.forecast(snapshot, offset, settings.unit);
      put(day.label || `DAY ${offset + 1}`, 16, 12);
      icon(ctx, day.condition.type, day.condition.color, phase, status ? 40 : 43, 0.79);
      put(`${day.high} / ${day.low}`, status ? 90 : 99, status ? 22 : 27);
      put(`RAIN ${day.chance}`, status ? 106 : 119, 12);
    } else if (mode === 'overview') {
      breeze(ctx, phase, '#90d7e8', 16);
      put(WeatherModel.temperature(snapshot.current.temperature_2m, settings.unit), 62, 37);
      const humidity = WeatherModel.metric(snapshot, 'humidity', settings);
      const wind = WeatherModel.metric(snapshot, 'wind', settings);
      const rain = WeatherModel.metric(snapshot, 'rain', settings);
      put('HUM', 79, 11, 48, 30);
      put('WIND', 79, 11, 48, 94);
      put(humidity.value, 100, 17, 50, 30);
      put([wind.value, wind.unit].filter(Boolean).join(' '), 100, 16, 54, 94);
      const rainLine = ['RAIN', rain.value, rain.unit].filter(Boolean).join(' ');
      if (status) {
        put(rainLine, 120, 12, 72, 41);
        put(status, 120, 11, 36, 101);
        return;
      }
      put(rainLine, 120, 13);
    }
    if (status) put(status, 121, 10);
  }

  function render(ctx, state, phase) {
    const snapshot = state.snapshot;
    const settings = state.settings;
    style = settings.appearance || {};
    const mode = state.action === 'carousel'
      ? ['current', 'metric', 'forecast', 'overview'][state.carouselIndex % 4]
      : state.action;
    const code = mode === 'forecast'
      ? snapshot?.daily?.weather_code?.[state.action === 'carousel' ? 1 : settings.dayOffset]
      : snapshot?.current?.weather_code;
    const weather = WeatherModel.condition(code, mode === 'forecast' ? 1 : snapshot?.current?.is_day);
    ctx.fillStyle=style.background || '#000000';
    ctx.fillRect(0,0,126,126);
    if (style.showDecoration === false) {
      unadorned(ctx, state, mode, weather);
      return;
    }
    if (style.showTitle === false) {
      titleless(ctx, state, mode, weather, phase);
      return;
    }

    if (!snapshot) {
      icon(ctx,'partly','#ffc361',phase);
      text(ctx, state.status || 'SET CITY', 63, 87, 15, '#eef8ff');
      text(ctx, 'WEATHER', 63, 109, 10, '#86d3ff');
      return;
    }

    if (mode === 'current') {
      icon(ctx, weather.type, style.accent || weather.color, phase);
      text(ctx, WeatherModel.temperature(snapshot.current.temperature_2m, settings.unit), 63, 98, 27);
    } else if (mode === 'metric') {
      const name = state.action === 'carousel' ? 'humidity' : settings.metric;
      const data = WeatherModel.metric(snapshot, name, settings);
      text(ctx, data.label, 63, 17, 10, data.color);
      breeze(ctx,phase,data.color,33);
      text(ctx, data.value, 63, 73, data.value.length > 4 ? 26 : 33);
      text(ctx, data.unit, 63, 96, 13, '#adc8d5');
    } else if (mode === 'forecast') {
      const offset = state.action === 'carousel' ? 1 : settings.dayOffset;
      const day = WeatherModel.forecast(snapshot, offset, settings.unit);
      text(ctx, day.label, 63, 16, 11, day.condition.color);
      icon(ctx, day.condition.type, day.condition.color, phase);
      text(ctx, `${day.high} / ${day.low}`, 63, 89, 17);
      text(ctx, `RAIN ${day.chance}`, 63, 103, 10, '#86c9ec');
    } else if (mode === 'overview') {
      breeze(ctx,phase,'#90d7e8',18);
      text(ctx, WeatherModel.temperature(snapshot.current.temperature_2m, settings.unit), 63, 54, 28);
      const humidity = WeatherModel.metric(snapshot, 'humidity', settings).value;
      const wind = WeatherModel.metric(snapshot, 'wind', settings).value;
      const rain = WeatherModel.metric(snapshot, 'rain', settings);
      text(ctx, `HUM ${humidity}  ·  WIND ${wind}`, 63, 76, 10, '#c2d7e0');
      text(ctx, `RAIN ${rain.value} ${rain.unit}`, 63, 94, 11, '#8acbef');
    }
    footer(ctx, state);
  }

  return { render };
})();

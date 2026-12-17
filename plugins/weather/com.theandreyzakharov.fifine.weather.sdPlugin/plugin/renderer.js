'use strict';

const WeatherRenderer = (() => {
  let style = {};
  function text(ctx, value, x, y, size, color = '#f5f9fc', weight = '600') {
    if (color === '#f5f9fc') color = style.foreground || color;
    size *= Math.max(0.75,Math.min(1.2,(Number(style.size) || 100)/100));
    ctx.fillStyle = color;
    ctx.textAlign = 'center';
    ctx.font = `${weight} ${size}px system-ui, sans-serif`;
    ctx.fillText(String(value), x, y, 115);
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

  function icon(ctx, type, color, phase) {
    ctx.save();
    ctx.translate(63,46); ctx.scale(0.65,0.65); ctx.translate(-63,-54);
    ctx.strokeStyle = color;
    ctx.fillStyle = color;
    ctx.lineWidth = 3;
    ctx.lineCap = 'round';
    if (type === 'sun' || type === 'partly') {
      ctx.beginPath(); ctx.arc(type === 'partly' ? 52 : 63, 48, 13, 0, 2 * Math.PI); ctx.fill();
      for (let i = 0; i < 8; i++) {
        const a = i * Math.PI / 4 + phase * 0.12;
        const x = type === 'partly' ? 52 : 63;
        ctx.beginPath();
        ctx.moveTo(x + Math.cos(a) * 19, 48 + Math.sin(a) * 19);
        ctx.lineTo(x + Math.cos(a) * 25, 48 + Math.sin(a) * 25);
        ctx.stroke();
      }
      if (type === 'partly') cloud(ctx, '#d4e6f2');
    } else if (type === 'moon' || type === 'partlyNight') {
      ctx.beginPath(); ctx.arc(63, 48, 22, 0, 2 * Math.PI); ctx.fill();
      ctx.fillStyle = style.background || '#05070b';
      ctx.beginPath(); ctx.arc(74, 38, 19, 0, 2 * Math.PI); ctx.fill();
      if (type==='partlyNight') cloud(ctx,'#cee4f7');
    } else if (['cloud','rain','drizzle','snow','storm','heavy','frozen','showers','blizzard','hail'].includes(type)) {
      cloud(ctx, color);
      if (['rain','heavy','frozen','drizzle','showers'].includes(type)) {
        ctx.strokeStyle = '#68c5f7';
        for (let i = 0; i < (type==='heavy'?5:3); i++) {
          const x = 48 + i * (type==='heavy'?8:15) + Math.sin(phase + i) * 2;
          ctx.beginPath(); ctx.moveTo(x, 69); ctx.lineTo(x - (type==='showers'?9:4), type === 'drizzle' ? 75 : 82); ctx.stroke();
          if(type==='frozen'){ctx.fillStyle='#fff';ctx.fillRect(x-5,86,4,4);}
        }
      }
      if (['snow','blizzard','hail'].includes(type)) {
        for (let i=0; i<(type==='blizzard'?6:3); i++) {
          const x=45+(i%3)*17, y=74+Math.floor(i/3)*12;
          if(type==='hail'){ctx.beginPath();ctx.arc(x,y,4,0,2*Math.PI);ctx.fill();continue;}
          for(let j=0;j<3;j++){
            const dx=5*Math.cos(j*Math.PI/3),dy=5*Math.sin(j*Math.PI/3);
            ctx.beginPath();ctx.moveTo(x-dx,y-dy);ctx.lineTo(x+dx,y+dy);ctx.stroke();
          }
        }
      }
      if (type === 'storm') {
        ctx.fillStyle = '#d3b6ff';
        ctx.beginPath(); ctx.moveTo(65, 66); ctx.lineTo(54, 80); ctx.lineTo(64, 80);
        ctx.lineTo(57, 93); ctx.lineTo(76, 74); ctx.lineTo(65, 74); ctx.closePath(); ctx.fill();
      }
    } else if (type === 'fog') {
      for (let i = 0; i < 3; i++) {
        ctx.beginPath(); ctx.moveTo(38, 40 + i * 14); ctx.lineTo(88, 40 + i * 14); ctx.stroke();
      }
    } else {
      ctx.beginPath(); ctx.arc(63, 48, 20, 0, 2 * Math.PI); ctx.stroke();
    }
    ctx.restore();
  }

  function frame(ctx, phase, color) {
    ctx.fillStyle = style.background || '#05070b';
    ctx.fillRect(0, 0, 126, 126);
    ctx.strokeStyle = '#1d303b';
    ctx.lineWidth = 2;
    ctx.beginPath(); ctx.arc(63, 45, 33, 0, 2 * Math.PI); ctx.stroke();
    ctx.strokeStyle = style.accent || color;
    ctx.lineWidth = Math.min(8,Math.max(2,Number(style.stroke)||3));
    ctx.lineCap = 'round';
    ctx.beginPath(); ctx.arc(63, 45, 33, phase, phase + 0.58); ctx.stroke();
  }

  function footer(ctx, state) {
    if(!state.status && style.showTitle===false) return;
    const label = state.status || String(style.title||'') || state.settings.city || 'WEATHER';
    text(ctx, label.slice(0, 17).toUpperCase(), 63, 116, 10, state.status ? '#efb48c' : '#9db9c8');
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
    frame(ctx,phase,mode==='metric' && snapshot ? WeatherModel.metric(snapshot,settings.metric,settings).color : weather.color);

    if (!snapshot) {
      text(ctx, state.status || 'SET CITY', 63, 52, 13, '#a3dce8');
      text(ctx, 'WEATHER', 63, 103, 11, '#76919e');
      return;
    }

    if (mode === 'current') {
      icon(ctx, weather.type, weather.color, phase);
      text(ctx, WeatherModel.temperature(snapshot.current.temperature_2m, settings.unit), 63, 98, 27);
    } else if (mode === 'metric') {
      const name = state.action === 'carousel' ? 'humidity' : settings.metric;
      const data = WeatherModel.metric(snapshot, name, settings);
      text(ctx, data.label, 63, 24, 10, data.color);
      text(ctx, data.value, 63, 73, data.value.length > 4 ? 26 : 33);
      text(ctx, data.unit, 63, 96, 13, '#adc8d5');
    } else if (mode === 'forecast') {
      const offset = state.action === 'carousel' ? 1 : settings.dayOffset;
      const day = WeatherModel.forecast(snapshot, offset, settings.unit);
      text(ctx, day.label, 63, 24, 11, day.condition.color);
      icon(ctx, day.condition.type, day.condition.color, phase);
      text(ctx, `${day.high} / ${day.low}`, 63, 89, 17);
      text(ctx, `RAIN ${day.chance}`, 63, 103, 10, '#86c9ec');
    } else if (mode === 'overview') {
      text(ctx, 'OVERVIEW', 63, 22, 10, '#90d7e8');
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

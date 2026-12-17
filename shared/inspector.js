'use strict';

// This file is embedded at build time, not loaded from a server or another plugin.
const DeckUI = (() => {
  const about = /* METADATA */ null;
  const themes = {
    Midnight: ['#070c14', '#f5fafc', '#54dccc'], Black: ['#000000', '#ffffff', '#74d6ff'],
    Light: ['#f2f5fa', '#152338', '#126677'], Graphite: ['#15171a', '#f7f7f7', '#c1c8ce'],
    Terminal: ['#020b06', '#bef7c3', '#54f888'], GitHub: ['#0d1117', '#e6edf3', '#3fb950'],
    Nord: ['#242c3b', '#eceff4', '#88c0d0'], Catppuccin: ['#1e1e2e', '#cdd6f4', '#cba6f7'],
    macOS: ['#151723', '#fafafa', '#65a5ff'], Minimal: ['#0e1011', '#eceef0', '#fcad69']
  };
  const palettes = {multicolor:null,...about.palettes};
  function applyPalette(style, name) {
    if (!Object.hasOwnProperty.call(palettes,name)) return;
    Object.assign(style,{background:'#000000',foreground:'#ffffff',palette:name});
    delete style.theme;
    if(palettes[name]) [style.accent,style.secondary]=palettes[name];
    else { delete style.accent; delete style.secondary; }
  }
  function paletteChoices(menu) {
    menu.id='deck-palette';
    menu.add(new Option('Custom',''));
    menu.options[0].disabled=true;
    for(const id of Object.keys(palettes)) menu.add(new Option(id[0].toUpperCase()+id.slice(1),id));
  }
  const motionModes = [['Adaptive','auto'],['Smooth','fluid'],['Adaptive 30 Hz','adaptive30'],
    ['Experimental 60 Hz','experimental60'],['Slow','slow'],['Off','off']];
  const local = {
    'Adaptive 30 Hz':'Адаптивное · 30 Гц', 'Experimental 60 Hz':'Экспериментальное · 60 Гц',
    'Setup icon motion':'Движение иконки настройки',
    'Portable action profile':'Переносимый профиль действия', 'Export saved profile':'Экспорт сохранённого профиля',
    'Apply action profile':'Применить профиль действия','Profile ready to copy':'Профиль готов к копированию',
    'Profile sent to key':'Профиль отправлен на кнопку','Invalid or incompatible profile':'Неверный или несовместимый профиль',
    'Appearance and supported display options for this action only. Accounts, device bindings, locations, media, access and custom titles stay local.':
    'Оформление и поддерживаемые параметры этого действия. Аккаунты, привязки, местоположения, медиа, доступ и подписи остаются локальными.',
    'Icon palette':'Палитра иконки', 'Setup icon palette':'Палитра схемы', 'Smooth':'Плавное', 'Custom':'Своя',
    'Multicolor':'Разноцветная', 'White':'Белая', 'Blue':'Синяя', 'Lilac':'Сиреневая', 'Pink':'Розовая',
    'Red':'Красная', 'Green':'Зелёная', 'Output icons':'Значки выходов', 'Headphones':'Наушники',
    'Speakers':'Колонки', 'Display':'Монитор', 'Other':'Другое',
    'Grid only':'Только сетка', 'Grid + total':'Сетка и число', 'GitHub mark + total':'Логотип и число',
    'All contributions':'Все вклады', 'Commits only · 7 weeks':'Только коммиты · 7 недель',
    'Start weeks on Sunday':'Начинать с воскресенья', 'Count':'Подсчёт',
    'Connect Spotify':'Подключить Spotify', 'Cover, track and artist':'Обложка, трек и исполнитель',
    'Cover only':'Только обложка', 'Track and artist only':'Трек и исполнитель',
    'Hide track while paused':'Скрывать трек на паузе', 'Retry access':'Повторить запрос',
    'Icon motion':'Движение иконки', 'Adaptive':'Адаптивное', 'Slow':'Медленно', 'Off':'Выключено',
    General:'Основное', Appearance:'Вид', Advanced:'Ещё', About:'О плагине',
    Language:'Язык', System:'Система', Theme:'Тема', Background:'Фон', Text:'Текст',
    Accent:'Акцент', 'Text scale':'Размер текста', 'Stroke width':'Толщина линии',
    'Use original title if empty':'Пусто — исходный заголовок', 'Show title':'Заголовок',
    'Reset appearance':'Сбросить вид', 'Actual size':'Реальный размер', 'Zoom':'Увеличить',
    'Refresh preview':'Обновить', 'Key preview':'Предпросмотр', Documentation:'Документация',
    'Local build • Ad hoc • Not notarized':'Локальная сборка • Ad hoc • Без нотариализации',
    'Appearance JSON':'JSON оформления', 'Apply colors and type':'Импортировать оформление',
    'Invalid appearance':'Неверный формат оформления', 'Style saved':'Оформление сохранено',
    'Keep semantic colors for warnings and status.':'Предупреждения и состояния сохраняют свои цвета.',
    'Inactive key':'Кнопка не активна', 'Device':'Устройство', 'Period':'Период', 'Application':'Приложение',
    'Today':'Сегодня', 'Yesterday':'Вчера', 'Tomorrow':'Завтра', 'This week':'Эта неделя',
    'Last week':'Прошлая неделя', 'This month':'Этот месяц', 'Last month':'Прошлый месяц',
    'This year':'Этот год', Lifetime:'Всё время', 'Current session':'Текущая сессия',
    'On press':'Нажатие', 'No action':'Без действия', 'Goal period':'Период цели',
    'Daily':'День', 'Weekly':'Неделя', 'Target (minutes)':'Цель (минуты)', 'AFK timeout (minutes)':'AFK (минуты)',
    'City':'Город','Saved places':'Сохранённые места','Default':'По умолчанию',
    'Low battery threshold (%)':'Низкий заряд (%)','Skip offline devices':'Пропускать недоступные устройства',
    'Allow Calendar Access':'Разрешить доступ к календарю','Allow Reminders Access':'Разрешить доступ к напоминаниям',
    'Calendar sources':'Календари','Reminder lists':'Списки напоминаний','Include all-day events':'Включать события на весь день',
    'Include finished events today':'Учитывать прошедшие события за сегодня','Include meetings in progress':'Учитывать текущие встречи',
    'Include overdue tasks':'Включать просроченные задачи','Hide event titles':'Скрывать названия событий',
    'Battery Device':'Батарея устройства', 'Battery Carousel':'Карусель батарей', 'Battery Overview':'Обзор батарей',
    'Activity Time':'Активное время', 'Application Time':'Время в приложении', 'Activity Goal':'Цель активности',
    'Activity Graph':'График активности','Activity Control':'Управление учётом времени','Audio Switcher':'Аудиоустройства',
    'AI Usage Monitor':'Лимиты ИИ','RGB Controller':'RGB-подсветка','Media Canvas':'Медиа-холст',
    'Calendar Today':'Календарь на сегодня','Calendar Tomorrow':'Календарь на завтра','Next Event':'Следующее событие',
    'Reminders Due':'Задачи к сроку','Calendar Overview':'Обзор календаря',
    'Contribution Graph':'График вкладов','Contribution Count':'Число вкладов','Contribution Streak':'Серия дней',
    'GitHub Overview':'Обзор GitHub','System Metric':'Показатель системы','System Overview':'Обзор системы',
    'Metric Graph':'График показателя','Metric Carousel':'Карусель показателей','Current Weather':'Погода сейчас',
    'Weather Metric':'Показатель погоды','Weather Overview':'Обзор погоды','Weather Carousel':'Карусель погоды',
    'Forecast':'Прогноз','Temperature unit':'Единицы температуры','Forecast day':'День прогноза',
    'Last 7 days':'Последние 7 дней','Last 30 days':'Последние 30 дней',
    'Refresh Devices':'Обновить устройства','Output device':'Устройство вывода','Profile name':'Имя профиля',
    'Set output volume':'Установить громкость','Restore delay':'Задержка восстановления','System sounds device':'Устройство системных звуков',
    'Layout':'Размещение','Dual rings':'Два кольца','Concentric rings':'Вложенные кольца','Horizontal bars':'Полосы',
    'Previous':'Назад','Next':'Далее','Add to playlist':'В плейлист','Remove current':'Удалить текущий файл',
    'Choose Image, GIF, or Video':'Выбрать изображение, GIF или видео','Canvas preview':'Просмотр холста',
    'Frame cap':'Частота кадров','Fit mode':'Масштабирование','Playback speed':'Скорость воспроизведения',
    'Disconnect':'Отключить','Graph weeks':'Недель на графике','Start with longest streak':'Показать самую длинную серию',
    'Enable':'Включить','Disable':'Отключить','Preset name':'Имя пресета','Effect speed':'Скорость эффекта',
    'Press action':'При нажатии','Preset brightness':'Яркость пресета','Brightness action':'Режим яркости',
    'Refresh':'Обновить', 'Search':'Найти', 'Select':'Выбрать', 'Search results':'Результаты поиска',
    'Temperature':'Температура', 'Metric':'Показатель', 'Interface':'Интерфейс', 'Automatic':'Автоматически',
    'Window':'Окно', 'Short window':'Короткое окно', 'Long window':'Длинное окно',
    'Refresh Limits':'Обновить лимиты', 'Codex executable':'Программа Codex', 'Choose Codex Executable':'Выбрать Codex',
    'Microphone':'Микрофон', 'Output':'Выход', 'System sounds':'Звуки системы',
    'Speed':'Скорость', 'Effect':'Эффект', 'Color':'Цвет', 'Brightness':'Яркость',
    'Automatic rotation':'Автопереключение', 'Offline':'Не в сети', 'Forget':'Забыть', 'Connect GitHub':'Подключить GitHub',
    'Allow Calendar':'Разрешить календари', 'Allow Reminders':'Разрешить напоминания',
    'Play':'Пуск', 'Pause':'Пауза', 'Restart':'Сначала', 'Remove':'Удалить', 'Choose File':'Выбрать файл'
  };
  const safeStyle = value => {
    if (!value || typeof value !== 'object' || Array.isArray(value)) throw new Error();
    const clean = {};
    for (const key of ['background','foreground','accent']) {
      if (/^#[0-9a-f]{6}$/i.test(value[key])) clean[key] = value[key];
    }
    if (typeof value.theme==='string' && themes[value.theme] && Object.hasOwnProperty.call(themes,value.theme)) clean.theme = value.theme;
    if (Object.hasOwnProperty.call(palettes,value.palette)) applyPalette(clean,value.palette);
    if (motionModes.some(([,id])=>id===value.motion)) clean.motion=value.motion;
    if (typeof value.title === 'string') clean.title = value.title.slice(0,20);
    if (typeof value.showTitle === 'boolean') clean.showTitle = value.showTitle;
    for (const [field,min,max] of [['size',75,120],['stroke',2,8]]) {
      if (Number.isFinite(value[field])) clean[field] = Math.max(min, Math.min(max, value[field]));
    }
    return clean;
  };

  // Versioned, per-action templates. Only these presentation/behavior choices
  // travel. Never serialize the settings object: it can contain local device
  // IDs, account selections, media paths, locations or user-written text.
  const profileFields = {
    activity:{period:'period',onPress:'onPress',goalPeriod:'goalPeriod',targetMinutes:[15,10080]},
    ai_usage:{layout:'layout',window:'window'}, audio:{cycleKind:'cycleKind'},
    battery:{skipOffline:true}, calendar:{allDay:true,includeOngoing:true,includeOverdue:true},
    github:{layout:'layout',weeks:[4,12],sunday:true,longest:true,period:'period'},
    media:{}, rgb:{}, spotify:{layout:'layout'}, system:{metric:'metric',autoRotate:true,interval:[3,60]},
    weather:{metric:'metric',dayOffset:[0,6],unit:'unit',wind:'wind',hour:[0,23],hour12:true,
      inches:true,mmHg:true,carouselInterval:[3,60]}
  };
  function portable(raw, importing=false) {
    if(!raw || typeof raw!=='object' || Array.isArray(raw)) throw new Error();
    const fields=profileFields[about.folder]||{}, clean={};
    if(importing && Object.keys(raw).some(k=>k!=='appearance' && !Object.hasOwnProperty.call(fields,k)))
      throw new Error();
    if(Object.hasOwnProperty.call(raw,'appearance')){
      clean.appearance=safeStyle(raw.appearance); delete clean.appearance.title;
    }
    for(const [key,rule] of Object.entries(fields)){
      if(!Object.hasOwnProperty.call(raw,key)) continue;
      const value=raw[key];
      const valid=rule===true ? typeof value==='boolean' : Array.isArray(rule)
        ? Number.isInteger(value)&&value>=rule[0]&&value<=rule[1]
        : typeof value==='string' && Array.from(document.getElementById(rule)?.options||[]).some(o=>o.value===value);
      if(valid)clean[key]=value; else if(importing)throw new Error();
    }
    return clean;
  }

  function bind(socket, action, context) {
    if (document.getElementById("deck-tabs")) return;
    const media = about.folder === 'media';
    const css = document.createElement('style');
    css.textContent = [
      'body{background:#0e131a;color:#edf2f9;padding:14px;margin:0;font:13px/1.45 -apple-system,sans-serif;color-scheme:dark}',
      '[hidden]{display:none!important} *{box-sizing:border-box} h2,h3{margin:10px 0 15px;font-size:16px;color:#dff8fa}',
      'body :is(select,button,input:not([type=checkbox]):not([type=radio]),textarea){padding:8px;border-radius:8px;background:#182531;color:inherit;border:1px solid #354550;width:100%;font:inherit}',
      'body button{cursor:pointer} body button:hover{border-color:#79cece} body input[type=color]{height:38px;padding:3px}',
      '#deck-tabs,.deck-row{display:flex;gap:5px;align-items:center;margin:0 0 12px} .deck-row>*{flex:1;min-width:0}',
      '#deck-tabs button{width:auto;flex:1;margin:0;padding:8px 2px;font-size:11px;border-color:transparent}',
      '#deck-tabs button[aria-pressed=true]{background:#b0ece2;color:#0d2829;font-weight:700}',
      '.deck-panel label{display:block;margin:9px 0 5px}.deck-panel img{display:block;margin:12px auto;border-radius:12px;max-width:100%}',
      '.deck-panel p{color:#aec2d0} .deck-panel a{color:#84ebd5}.deck-panel input[type=checkbox]{width:auto;margin-right:10px}',
      '.deck-panel input[type=range]{accent-color:#8be5cc} .deck-panel textarea{font:11px monospace;min-height:98px}'
    ].join('');
    document.head.append(css);
    let lang = 'auto';
    try { lang = localStorage.getItem('fifine.ui.language') || 'auto'; } catch {}
    const ru = () => lang === 'ru' || (lang === 'auto' && navigator.language?.startsWith('ru'));
    const t = key => ru() ? (local[key] || key) : key;
    function el(tag, label, parent) {
      const node = document.createElement(tag);
      if (label) node.textContent = label;
      if (parent) parent.appendChild(node);
      return node;
    }
    const general = el('section');
    for (const child of Array.from(document.body.children)) if (child.tagName !== 'SCRIPT') general.append(child);
    const tabs = el('nav', '', document.body);
    tabs.id = 'deck-tabs';
    document.body.append(general);
    const panels = { General: general };
    if (!media) panels.Appearance = el('section','',document.body);
    const advanced = panels.Advanced = el('section','',document.body);
    const details = panels.About = el('section','',document.body);
    let style = {}, lastTab = '', timer, socketReady = false;
    let update = () => {};
    function send(payload) {
      if (socket.readyState === WebSocket.OPEN)
        socket.send(JSON.stringify({event:'sendToPlugin',action,context,payload}));
    }
    function preview() { if (lastTab === 'Appearance' && socketReady) send({requestPreview:true}); }
    function button(parent,label,run) { const b=el('button',label,parent); b.type='button'; b.onclick=run; return b; }
    function choose(tab) {
      for (const [key, panel] of Object.entries(panels)) panel.hidden = tab !== key;
      for (const item of tabs.children) item.setAttribute('aria-pressed', String(tab === item.dataset.tab));
      lastTab = tab;
      clearInterval(timer);
      if (tab === 'Appearance') { preview(); timer=setInterval(preview, 5000); }
    }
    for (const [key, panel] of Object.entries(panels)) {
      if (key !== 'General') panel.className = 'deck-panel';
      button(tabs,key,()=>choose(key)).dataset.tab = key;
    }
    choose('General');
    el('label','Language',advanced).htmlFor='deck-language';
    const language=el('select','',advanced);
    language.id='deck-language';
    for(const [label,value] of [['System','auto'],['English','en'],['Русский','ru']]) language.add(new Option(label,value));
    language.value=lang;
    const originals = new WeakMap();
    function translate() {
      document.documentElement.lang = ru() ? 'ru' : 'en';
      for (const field of document.querySelectorAll('button,label,option,h2,h3,a,p,span')) {
        for (const node of field.childNodes) {
          if (node.nodeType !== Node.TEXT_NODE) continue;
          const original = originals.get(node) || node.textContent.trim();
          if (!Object.hasOwnProperty.call(local, original)) continue;
          originals.set(node, original);
          node.textContent = t(original);
        }
      }
    }
    language.onchange=()=>{lang=language.value;try{localStorage.setItem('fifine.ui.language',lang);}catch{}translate();};
    if (!media) {
      const panel=panels.Appearance;
      const image=el('img','',panel);
      image.alt=t('Key preview'); image.width=126; image.height=126;
      const row=el('div','',panel); row.className='deck-row';
      button(row,'Refresh preview',preview);
      const zoom=button(row,'Zoom',()=>{
        image.width=image.width===126?210:126;image.height=image.width;
        zoom.textContent=t(image.width===126?'Zoom':'Actual size');
      });
      const fields={};
      function field(parent,key,label,type) {
        const line=el('label',label,parent);
        const input=el(type==='select'?'select':'input','',line);
        if (type!=='select') input.type=type;
        input.onchange=()=>{
          if (key==='palette') {
            applyPalette(style,input.value);
          } else if (key==='theme' && Object.hasOwnProperty.call(themes,input.value)) {
            delete style.palette; delete style.secondary;
            const [background,foreground,accent]=themes[input.value];
            Object.assign(style,{background,foreground,accent,theme:input.value});
          } else {
            style[key]=type==='range'?Number(input.value):type==='checkbox'?input.checked:input.value;
            if(type==='color') { delete style.theme; delete style.palette; delete style.secondary; }
          }
          save();
        };
        return fields[key]=input;
      }
      const theme=field(panel,'theme','Theme','select');
      theme.add(new Option('—',''));theme.options[0].disabled=true;
      for (const name of Object.keys(themes)) theme.add(new Option(name,name));
      paletteChoices(field(panel,'palette','Icon palette','select'));
      const motion=field(panel,'motion','Icon motion','select');
      motion.id='deck-motion';
      for(const [name,id] of motionModes) motion.add(new Option(name,id));
      const colors=el('div','',panel);colors.className='deck-row';
      for(const [key,label] of [['background','Background'],['foreground','Text'],['accent','Accent']]) field(colors,key,label,'color');
      Object.assign(field(panel,'size','Text scale','range'),{min:75,max:120,step:5});
      if (['activity','ai_usage','battery','system','calendar','github','weather'].includes(about.folder))
        Object.assign(field(panel,'stroke','Stroke width','range'),{min:2,max:8});
      field(panel,'showTitle','Show title','checkbox');
      field(panel,'title','Use original title if empty','text').maxLength = 20;
      el('p','Keep semantic colors for warnings and status.',panel);
      button(panel,'Reset appearance',()=>{style={};save();});
      el('label','Appearance JSON',advanced).htmlFor='deck-style';
      const json=el('textarea','',advanced);json.id='deck-style';
      const report=el('p','',advanced);report.setAttribute('role','status');
      button(advanced,'Apply colors and type',()=>{
        try {
          style=safeStyle(JSON.parse(json.value));save();
          report.textContent=t('Style saved');
        } catch {report.textContent=t('Invalid appearance');}
      });
      update=()=>{
        const [background,foreground,accent]=themes.Black;
        const palette=style.accent||style.background?'':'multicolor';
        const defaults={background,foreground,accent,palette,size:100,stroke:3,showTitle:true,theme:style.background?'':'Black',motion:'auto',title:''};
        for(const [key,input] of Object.entries(fields)) {
          const value=style[key]??defaults[key];
          if(input.type==='checkbox')input.checked=value;else input.value=String(value);
        }
        if(document.activeElement!==json)json.value=JSON.stringify(style,null,2);
      };
      function save() {
        update();
        send({settings:{appearance:style}});
        preview();
      }
      socket.addEventListener('message',event=>{
        let msg;try{msg=JSON.parse(event.data);}catch{return;}
        if (msg.event==='didReceiveSettings') {
          try { style=safeStyle(msg.payload?.settings?.appearance || {}); } catch {style={};}
          update();
        } else if(msg.event==='sendToPropertyInspector' && typeof msg.payload?.keyPreview==='string') {
          event.stopImmediatePropagation();
          if (msg.payload.keyPreview.startsWith('data:image/png;base64,')) image.src=msg.payload.keyPreview;
        }
      });
      update();
    }
    if(media) {
      const line=el('label','Setup icon palette',advanced);
      const menu=el('select','',line);
      paletteChoices(menu);
      menu.value='multicolor';
      const motion=el('select','',el('label','Setup icon motion',advanced));
      motion.id='deck-motion';
      for (const [name,id] of motionModes) motion.add(new Option(name,id));
      motion.onchange=()=>{style.motion=motion.value;send({settings:{appearance:style}});};
      menu.onchange=()=>{applyPalette(style,menu.value);send({settings:{appearance:style}});};
      socket.addEventListener('message',event=>{
        let msg;try{msg=JSON.parse(event.data);}catch{return;}
        if(msg.event!=='didReceiveSettings')return;
        try{style=safeStyle(msg.payload?.settings?.appearance||{});}catch{style={};}
        menu.value=style.palette || (style.accent?'':'multicolor');
        motion.value=style.motion || 'auto';
      });
    }
    el('label','Portable action profile',advanced).htmlFor='deck-profile';
    const profile=el('textarea','',advanced);profile.id='deck-profile';profile.maxLength=16384;
    el('p','Appearance and supported display options for this action only. Accounts, device bindings, locations, media, access and custom titles stay local.',advanced);
    const outcome=el('p','',advanced);outcome.setAttribute('role','status');
    let savedSettings=null;
    const exportProfile=button(advanced,'Export saved profile',()=>{
      try {
        const fields=portable(savedSettings);fields.appearance??={};
        profile.value=JSON.stringify({format:'fifine.action-profile',version:1,action,settings:fields},null,2);
        profile.select();outcome.textContent=t('Profile ready to copy');
      } catch { outcome.textContent=t('Invalid or incompatible profile'); }
    });
    exportProfile.id='deck-profile-export';exportProfile.disabled=true;
    const applyProfile=button(advanced,'Apply action profile',()=>{
      try {
        if(profile.value.length>16384 || !savedSettings || socket.readyState!==WebSocket.OPEN)throw new Error();
        const input=JSON.parse(profile.value);
        if(input?.format!=='fifine.action-profile'||input.version!==1||input.action!==action)throw new Error();
        const fields=portable(input.settings,true);
        if(!Object.keys(fields).length)throw new Error();
        if(fields.appearance && typeof savedSettings.appearance?.title==='string')
          fields.appearance.title=savedSettings.appearance.title.slice(0,20);
        send({settings:fields});outcome.textContent=t('Profile sent to key');
      } catch {outcome.textContent=t('Invalid or incompatible profile');}
    });
    applyProfile.id='deck-profile-apply';applyProfile.disabled=true;
    socket.addEventListener('message',event=>{
      let m;try{m=JSON.parse(event.data);}catch{return;}
      if(m.event==='didReceiveSettings'){
        savedSettings=m.payload?.settings||{};exportProfile.disabled=false;applyProfile.disabled=false;
      }
    });
    el('h3',about.name+' · '+about.version,details);
    el('p',about.description,details);
    el('p',about.source,details);
    el('p','macOS '+about.minimum+'+ • Control Deck 2.10+ • Apache-2.0',details);
    el('p','Local build • Ad hoc • Not notarized',details);
    const doc=el('a','Documentation',details);
    doc.href='https://github.com/TheAndreyZakharov/StreamDock-FIFINE-D6PRO-macOS-Plugins/tree/main/plugins/'+about.folder;
    doc.target='_blank'; doc.rel='noopener noreferrer';
    socket.addEventListener('open',()=>{socketReady=true;});
    socket.addEventListener('close',()=>{socketReady=false;clearInterval(timer);});
    translate();
  }
  return {bind};
})();

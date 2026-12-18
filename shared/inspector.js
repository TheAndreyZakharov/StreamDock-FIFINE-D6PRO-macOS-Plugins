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
  const local = about.russianLabels;
  const safeStyle = value => {
    if (!value || typeof value !== 'object' || Array.isArray(value)) throw new Error();
    const clean = {};
    for (const key of ['background','foreground','accent','secondary']) {
      if (/^#[0-9a-f]{6}$/i.test(value[key])) clean[key] = value[key];
    }
    if (typeof value.theme==='string' && themes[value.theme] && Object.hasOwnProperty.call(themes,value.theme)) clean.theme = value.theme;
    if (Object.hasOwnProperty.call(palettes,value.palette)) applyPalette(clean,value.palette);
    if (motionModes.some(([,id])=>id===value.motion)) clean.motion=value.motion;
    if (typeof value.title === 'string') clean.title = value.title.slice(0,20);
    for (const key of ['showTitle','showDecoration']) {
      if (typeof value[key] === 'boolean') clean[key] = value[key];
    }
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
    media:{}, rgb:{}, spotify:{layout:'layout',animateEqualizer:true}, system:{metric:'metric',autoRotate:true,interval:[3,60]},
    weather:{metric:'metric',dayOffset:[0,6],unit:'unit',wind:'wind',hour:[0,23],hour12:true,
      inches:true,mmHg:true,carouselInterval:[3,60]}
  };
  function portable(raw, action, importing=false) {
    if(!raw || typeof raw!=='object' || Array.isArray(raw)) throw new Error();
    const fields={...profileFields[about.folder]}, clean={};
    if(about.folder==='calendar' && action.endsWith('.overview')){
      Object.assign(fields,{overviewMode:'overviewMode',timelineRange:'timelineRange'});
    }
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

  const dictionary = value => value !== null && typeof value === 'object' && !Array.isArray(value);
  let currentConnection, routeUI;

  // FIFINE's second argument routes requests from the registered inspector.
  // The fifth argument names the selected key; replies carry that key's
  // context, not the registration ID. Do not learn this from random replies.
  function connect(port, uuid, registration, rawInfo) {
    let info;
    try { info = typeof rawInfo === 'string' ? JSON.parse(rawInfo) : rawInfo; } catch { return null; }
    const name = 'com.theandreyzakharov.fifine.' + about.folder.replace('_','') + '.';
    if(!dictionary(info) || typeof info.action!=='string' || !info.action.startsWith(name) ||
       typeof uuid!=='string' || !uuid || typeof registration!=='string' || !registration ||
       !/^[0-9]{1,5}$/.test(String(port)) || Number(port)<1 || Number(port)>65535) return null;
    const hasKey = typeof info.context==='string' && !!info.context;
    const key = hasKey ? info.context : uuid;
    const initial = dictionary(info.payload?.settings) ? info.payload.settings : null;
    const raw = new WebSocket('ws://127.0.0.1:'+port);
    const events = new EventTarget();
    let settingsKnown=false, opened=false, ended=false, timer, attempts=0;
    let state='connecting';
    const connection = Object.assign(events,{
      action:info.action,
      getStatus:()=>state,
      isOpen:()=>opened && raw.readyState===WebSocket.OPEN && !ended,
      send(payload) {
        // Appearance and action-specific settings may share one object.
        // Do not allow either panel to overwrite the key before it is read.
        if(!connection.isOpen() || (Object.hasOwnProperty.call(payload,'settings') && !settingsKnown)) return false;
        return transmit({event:'sendToPlugin',action:info.action,context:uuid,payload});
      },
      retrySettings() {
        if(!connection.isOpen() || settingsKnown) return;
        clearTimeout(timer);
        attempts=0;
        indicate('waiting');
        requestSettings();
      },
      close() {
        end();
        if(raw.readyState<=WebSocket.OPEN && typeof raw.close==='function')raw.close();
      }
    });
    function indicate(next) {
      if(state===next)return;
      state=next;
      events.dispatchEvent(new Event('settingsstate'));
    }
    function transmit(message) {
      try {raw.send(JSON.stringify(message));return true;} catch {end();return false;}
    }
    function requestSettings() {
      if(!connection.isOpen() || settingsKnown)return;
      if(attempts>=3){indicate('missing');return;}
      if(!transmit({event:'getSettings',context:uuid}))return;
      attempts++;
      if(!settingsKnown)timer=setTimeout(requestSettings,attempts===1 ? 650 : 1100);
    }
    function accept(message) {
      if(!dictionary(message) ||
         (message.action != null && message.action!==info.action) ||
         (message.context!==key && message.context!==uuid && (hasKey || message.context!=null)))return;
      if(message.event==='didReceiveSettings') {
        if(!dictionary(message.payload?.settings))return;
        settingsKnown=true;
        clearTimeout(timer);
        indicate('ready');
      } else if(message.event!=='sendToPropertyInspector')return;
      const event = typeof message.payload?.keyPreview==='string' ? 'keypreview' : 'message';
      events.dispatchEvent(new MessageEvent(event,{data:JSON.stringify(message)}));
    }
    function end() {
      if(ended)return;
      ended=true;
      settingsKnown=opened=false;
      clearTimeout(timer);
      indicate('closed');
      events.dispatchEvent(new Event('close'));
    }
    timer=setTimeout(()=>{if(!opened && !ended)indicate('missing');},3500);
    raw.addEventListener('open',()=>{
      if(ended)return;
      clearTimeout(timer);
      opened=true;
      if(!transmit({event:registration,uuid}))return;
      if(!settingsKnown)indicate('waiting');
      // The scoped bootstrap snapshot is usable without a getSettings
      // echo. An explicit {} counts; a missing payload does not.
      if(!settingsKnown && initial!==null)accept({event:'didReceiveSettings',action:info.action,context:key,
                               payload:{settings:initial}});
      if(settingsKnown)transmit({event:'getSettings',context:uuid});
      else requestSettings();
      events.dispatchEvent(new Event('open'));
    });
    raw.addEventListener('message',event=>{
      if(!connection.isOpen())return;
      let message;
      try {message=JSON.parse(event.data);} catch {return;}
      accept(message);
    });
    raw.addEventListener('close',end);
    raw.addEventListener('error',end);
    // An embedded view can be reused when switching keys. Retire all
    // callbacks and timers from the earlier selected key immediately.
    if(currentConnection)currentConnection.close();
    currentConnection=connection;
    return connection;
  }

  function bind(connection) {
    if(routeUI){routeUI(connection);return;}
    const bus = new EventTarget();
    let route=connection;
    const media = about.folder === 'media';
    const imageOnly = about.folder === 'image_key';
    const css = document.createElement('style');
    css.textContent = [
      'html,body{height:100%;min-width:0} html{overflow:hidden}',
      'body{display:flex;flex-direction:column;min-height:0;overflow:hidden;background:#0e131a;color:#edf2f9;padding:10px 12px;margin:0;font:13px/1.45 -apple-system,sans-serif;color-scheme:dark}',
      '.deck-tab-panel{flex:1 1 auto;min-height:0;min-width:0;overflow:auto;overscroll-behavior:contain;overflow-wrap:anywhere}',
      '[hidden]{display:none!important} *{box-sizing:border-box} h2,h3{margin:10px 0 15px;font-size:16px;color:#dff8fa}',
      'body :is(select,button,input:not([type=checkbox]):not([type=radio]),textarea){padding:8px;border-radius:8px;background:#182531;color:inherit;border:1px solid #354550;width:100%;font:inherit}',
      'body button{cursor:pointer} body button:hover{border-color:#79cece} body input[type=color]{height:38px;padding:3px}',
      '#deck-tabs,.deck-row{display:flex;gap:5px;align-items:center;margin:0 0 8px} .deck-row>*{flex:1;min-width:0}',
      '#deck-tabs{flex:0 0 auto;flex-wrap:wrap}',
      '#deck-tabs button{width:auto;min-width:0;flex:1 1 43px;margin:0;padding:7px 2px;font-size:11px;border-color:transparent;overflow-wrap:anywhere}',
      '.deck-visibility{display:flex;flex-wrap:wrap;gap:4px 10px;margin:0 0 8px}',
      '.deck-panel .deck-visibility label{display:flex;align-items:center;gap:6px;flex:1 1 108px;min-width:0;min-height:30px;padding:4px 6px;margin:0;border-radius:6px;background:#182531}',
      '.deck-panel .deck-visibility input[type=checkbox]{flex:none;margin:0}',
      '.deck-panel .deck-preview-status{margin:4px 0 9px}',
      '.deck-panel .deck-key-preview{object-fit:contain}',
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
    // A still-image key has no style overlays or portable appearance choices.
    const appearance = imageOnly ? null : el('section','',document.body);
    if(appearance) panels.Appearance=appearance;
    if (media) {
      const guide = document.getElementById('media-guide-appearance');
      if (guide) appearance.append(guide);
    }
    const advanced = panels.Advanced = el('section','',document.body);
    const details = panels.About = el('section','',document.body);
    let style = {}, lastTab = '', timer, styleReady = false, savedSettings = null;
    let update = () => {}, updatePreview = () => {}, clearPreview = () => {}, resetProfile = () => {};
    let waiting, retry;
    if(appearance) {
      waiting = el('p', 'Waiting for this key’s settings…', appearance);
      waiting.id = 'deck-appearance-wait';
      waiting.className = 'deck-preview-status';
      waiting.setAttribute('role','status');
      retry = button(appearance, 'Retry key settings', ()=>route.retrySettings());
      retry.id='deck-appearance-retry';
    }
    function updateReadiness() {
      if(!appearance)return;
      const state=route.getStatus();
      waiting.hidden=styleReady;
      waiting.textContent=t(state==='closed' || (state==='missing' && !route.isOpen())
        ? 'Inspector disconnected. Select the key again.'
        : state==='missing' ? 'Control Deck did not return this key’s settings.'
        : 'Waiting for this key’s settings…');
      retry.hidden=state!=='missing'||!route.isOpen();
    }
    function send(payload) {return route.send(payload);}
    function preview() {
      if (lastTab === 'Appearance' && send(media ? {refresh:true} : {requestPreview:true})) updatePreview();
    }
    function storeStyle() {
      if (!styleReady || !route.isOpen()) return;
      update();
      // Keep the shared palette, flags and exported view on the same local
      // snapshot even if the host does not immediately echo setSettings.
      if (savedSettings) savedSettings={...savedSettings,appearance:{...style}};
      send({settings:{appearance:style}});
      if (!media) preview(); // Media's settings response includes the current guide image.
    }
    function button(parent,label,run) { const b=el('button',label,parent); b.type='button'; b.onclick=run; return b; }
    function choose(tab) {
      for (const [key, panel] of Object.entries(panels)) panel.hidden = tab !== key;
      for (const item of tabs.children) item.setAttribute('aria-pressed', String(tab === item.dataset.tab));
      if (lastTab !== tab) panels[tab].scrollTop = 0;
      lastTab = tab;
      clearInterval(timer);timer=null;
      if (tab === 'Appearance') {
        preview();
        if (!media && route.isOpen()) timer=setInterval(preview, 5000);
      }
    }
    for (const [key, panel] of Object.entries(panels)) {
      panel.classList.add('deck-tab-panel');
      if (key !== 'General') panel.classList.add('deck-panel');
      button(tabs,key,()=>choose(key)).dataset.tab = key;
    }
    choose('General');
    el('label','Language',advanced).htmlFor='deck-language';
    const language=el('select','',advanced);
    language.id='deck-language';
    for(const [label,value] of [['System','auto'],['English','en'],['Русский','ru']]) language.add(new Option(label,value));
    language.value=lang;
    const originals = new WeakMap(), initialOptions=new WeakSet(document.querySelectorAll('option'));
    function translate() {
      document.documentElement.lang = ru() ? 'ru' : 'en';
      for (const image of document.querySelectorAll('img[data-deck-alt]'))
        image.alt=t(image.dataset.deckAlt);
      for (const field of document.querySelectorAll('button,label,option,h2,h3,a,p,span')) {
        // Never reinterpret user-supplied names as translatable status text.
        if(field.closest('#devices,#eventSources,#reminderSources,#knownApps,#places,#results,#mediaName,#icons'))continue;
        if(field.tagName==='OPTION' && !initialOptions.has(field) && !field.closest('.deck-panel') &&
           field.parentElement?.id!=='metric')continue;
        if(field.tagName==='OPTION' && field.value && ['device','bundle','uid','inputUID','outputUID','systemUID','interface']
           .includes(field.parentElement?.id))continue;
        for (const node of field.childNodes) {
          if (node.nodeType!==Node.TEXT_NODE) continue;
          const raw=node.textContent, trimmed=raw.trim(), cached=originals.get(node);
          const original=cached?.rendered===trimmed?cached.source:trimmed;
          if (!Object.hasOwnProperty.call(local,original)) continue;
          const rendered=t(original);
          originals.set(node,{source:original,rendered});
          if(trimmed!==rendered){
            if(field.tagName==='OPTION' && !field.hasAttribute('value'))field.value=original;
            node.textContent=raw.replace(trimmed,()=>rendered);
          }
        }
      }
    }
    let scheduledTranslation=false;
    const observer=new MutationObserver(()=>{
      if(scheduledTranslation)return;
      scheduledTranslation=true;queueMicrotask(()=>{scheduledTranslation=false;translate();});
    });
    observer.observe(general,{subtree:true,childList:true,characterData:true});
    language.onchange=()=>{
      lang=language.value;try{localStorage.setItem('fifine.ui.language',lang);}catch{}
      updateReadiness();translate();
    };
    if (appearance && !media) {
      const panel=appearance;
      const fields={};
      function field(parent,key,label,type) {
        const line=el('label',label,parent);
        const input=el(type==='select'?'select':'input','',line);
        if (type!=='select') input.type=type;
        input.onchange=()=>{
          if (!styleReady) return;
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
          storeStyle();
        };
        return fields[key]=input;
      }
      // Put the actionable switches before the asynchronous preview, not
      // below the fold in the vendor's small docked inspector pane.
      const controls=el('div');
      controls.className='deck-visibility';
      panel.prepend(controls);
      field(controls,'showTitle','Show title','checkbox').id='deck-show-title';
      field(controls,'showDecoration','Show decoration','checkbox').id='deck-show-decoration';
      const image=el('img','',panel);
      image.className='deck-key-preview';
      image.dataset.deckAlt='Key preview';
      image.width=126; image.height=126; image.hidden=true;
      const previewStatus=el('p','Waiting for key preview…',panel);
      previewStatus.className='deck-preview-status';
      let previewDeadline;
      function unavailablePreview() {
        clearTimeout(previewDeadline);previewDeadline=null;
        image.hidden=true;previewStatus.hidden=false;
        previewStatus.textContent=t('Key preview unavailable. Appearance settings are separate.');
      }
      image.addEventListener('load',()=>{
        if(!route.isOpen() || !image.hasAttribute('src'))return;
        clearTimeout(previewDeadline);previewDeadline=null;
        image.hidden=false;previewStatus.hidden=true;
      });
      image.addEventListener('error',unavailablePreview);
      updatePreview=()=>{
        if(!previewDeadline && !image.hasAttribute('src'))previewDeadline=setTimeout(unavailablePreview,3200);
      };
      clearPreview=()=>{
        clearTimeout(previewDeadline);previewDeadline=null;
        image.removeAttribute('src');image.hidden=true;previewStatus.hidden=false;
        previewStatus.textContent=t(['closed','missing'].includes(route.getStatus()) && !route.isOpen()
          ? 'Key preview unavailable. Appearance settings are separate.' : 'Waiting for key preview…');
      };
      const row=el('div','',panel); row.className='deck-row';
      button(row,'Refresh preview',preview);
      const zoom=button(row,'Zoom',()=>{
        image.width=image.width===126?210:126;image.height=image.width;
        zoom.textContent=t(image.width===126?'Zoom':'Actual size');
      });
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
      field(panel,'title','Use original title if empty','text').maxLength = 20;
      el('p','Keep semantic colors for warnings and status.',panel);
      const reset=button(panel,'Reset appearance',()=>{if(styleReady){style={};storeStyle();}});
      reset.id='deck-style-reset';
      el('label','Appearance JSON',advanced).htmlFor='deck-style';
      const json=el('textarea','',advanced);json.id='deck-style';
      const report=el('p','',advanced);report.setAttribute('role','status');
      const applyStyle=button(advanced,'Apply colors and type',()=>{
        if (!styleReady) return;
        try {
          style=safeStyle(JSON.parse(json.value));storeStyle();
          report.textContent=t('Style saved');
        } catch {report.textContent=t('Invalid appearance');}
      });
      update=()=>{
        const [background,foreground,accent]=themes.Black;
        const palette=style.accent||style.background?'':'multicolor';
        const defaults={background,foreground,accent,palette,size:100,stroke:3,showTitle:true,
          showDecoration:true,theme:style.background?'':'Black',motion:'auto',title:''};
        reset.disabled=applyStyle.disabled=!styleReady;
        updateReadiness();
        for(const [key,input] of Object.entries(fields)) {
          input.disabled=!styleReady;
          const value=style[key]??defaults[key];
          if(input.type==='checkbox')input.checked=value;else input.value=String(value);
        }
        if(document.activeElement!==json)json.value=JSON.stringify(style,null,2);
      };
      bus.addEventListener('keypreview',event=>{
        const src=JSON.parse(event.data).payload.keyPreview;
        if (src.startsWith('data:image/png;base64,') && image.getAttribute('src')!==src) image.src=src;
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
      // The setup controls moved to Appearance. Uploaded media and the
      // canvas controls stay in General, and all appearance options still
      // write to one saved style object.
      const flags=['showTitle','showDecoration'].map(key=>[key,document.getElementById(key)]).filter(([,input])=>input);
      for(const [key,input] of flags) {
        input.onchange=()=>{if(styleReady){style[key]=input.checked;storeStyle();}};
      }
      motion.onchange=()=>{if(styleReady){style.motion=motion.value;storeStyle();}};
      menu.onchange=()=>{if(styleReady){applyPalette(style,menu.value);storeStyle();}};
      update=()=>{
        updateReadiness();
        for(const [key,input] of flags){input.checked=style[key]!==false;input.disabled=!styleReady;}
        menu.disabled=motion.disabled=!styleReady;
        menu.value=style.palette || (style.accent?'':'multicolor');
        motion.value=style.motion || 'auto';
      };
      update();
    }
    if(appearance) {
      el('label','Portable action profile',advanced).htmlFor='deck-profile';
      const profile=el('textarea','',advanced);profile.id='deck-profile';profile.maxLength=16384;
      el('p','Appearance and supported display options for this action only. Accounts, device bindings, locations, media, access and custom titles stay local.',advanced);
      const outcome=el('p','',advanced);outcome.setAttribute('role','status');
      const exportProfile=button(advanced,'Export saved profile',()=>{
        try {
          const fields=portable(savedSettings,route.action);fields.appearance??={};
          profile.value=JSON.stringify({format:'fifine.action-profile',version:1,action:route.action,settings:fields},null,2);
          profile.select();outcome.textContent=t('Profile ready to copy');
        } catch { outcome.textContent=t('Invalid or incompatible profile'); }
      });
      exportProfile.id='deck-profile-export';exportProfile.disabled=true;
      const applyProfile=button(advanced,'Apply action profile',()=>{
        try {
          if(profile.value.length>16384 || !savedSettings || !route.isOpen())throw new Error();
          const input=JSON.parse(profile.value);
          if(input?.format!=='fifine.action-profile'||input.version!==1||input.action!==route.action)throw new Error();
          const fields=portable(input.settings,route.action,true);
          if(!Object.keys(fields).length)throw new Error();
          if(fields.appearance){
            if(typeof style.title==='string')fields.appearance.title=style.title.slice(0,20);
            style={...fields.appearance};
            update();
          }
          savedSettings={...savedSettings,...fields};
          send({settings:fields});outcome.textContent=t('Profile sent to key');
        } catch {outcome.textContent=t('Invalid or incompatible profile');}
      });
      applyProfile.id='deck-profile-apply';applyProfile.disabled=true;
      bus.addEventListener('message',event=>{
        const m=JSON.parse(event.data);
        if(m.event!=='didReceiveSettings')return;
        const first=!styleReady;
        savedSettings=m.payload.settings;
        try{style=safeStyle(savedSettings.appearance||{});}catch{style={};}
        styleReady=true;
        exportProfile.disabled=applyProfile.disabled=false;
        update();
        if(first)preview();
      });
      resetProfile=()=>{profile.value='';exportProfile.disabled=applyProfile.disabled=true;};
    }
    el('h3',about.name+' · '+about.version,details);
    el('p',about.description,details);
    el('p',about.source,details);
    el('p','macOS '+about.minimum+'+ • Control Deck 2.10+ • Apache-2.0',details);
    el('p','Local build • Ad hoc • Not notarized',details);
    const doc=el('a','Documentation',details);
    doc.href='https://github.com/TheAndreyZakharov/StreamDock-FIFINE-D6PRO-macOS-Plugins/tree/main/plugins/'+about.folder;
    doc.target='_blank'; doc.rel='noopener noreferrer';
    bus.addEventListener('open',()=>{
      // The transport has already registered before any panel request.
      preview();
      if(lastTab==='Appearance'&&!media&&!timer)timer=setInterval(preview,5000);
    });
    bus.addEventListener('settingsstate',()=>{
      updateReadiness();
      if(route.getStatus()==='missing' && !route.isOpen())clearPreview();
    });
    function resetStyle() {
      styleReady=false;style={};savedSettings=null;
      clearInterval(timer);timer=null;
      clearPreview();
      resetProfile();
      update();
    }
    bus.addEventListener('close',()=>{
      observer.disconnect();
      resetStyle();
    });
    routeUI=next=>{
      route=next;
      resetStyle();
      observer.observe(general,{subtree:true,childList:true,characterData:true});
      for(const type of ['open','settingsstate','close','message','keypreview'])next.addEventListener(type,event=>{
        if(route!==next)return;
        bus.dispatchEvent(typeof event.data==='string' ? new MessageEvent(type,{data:event.data}) : new Event(type));
      });
    };
    routeUI(connection);
    translate();
  }
  return {connect,bind};
})();

const contenido = document.getElementById('contenido');
const escapar = v => String(v ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
async function api(ruta, datos) {
    const opciones = datos === undefined ? {} : {method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify(datos)};
    const r = await fetch('/api/' + ruta, opciones);
    if (r.status === 401) { location.href = '/login'; throw new Error('Sesion no activa'); }
    const d = await r.json();
    if (!r.ok) throw new Error(d.error || 'Error en la solicitud');
    return d;
}
function fecha(v) {
    if (!v) return '—';
    const d = new Date(v);
    return isNaN(d) ? escapar(v) : d.toLocaleDateString('es-PA',{timeZone:'UTC'});
}
function activar(texto) {
    document.querySelectorAll('.menu-lateral button').forEach(b => b.classList.toggle('activo', b.textContent.includes(texto)));
}
function error(e) { contenido.innerHTML = `<p class="aviso-error">${escapar(e.message)}</p>`; }
function tabla(titulos, filas) {
    return `<div class="tabla-scroll"><table class="tabla"><thead><tr>${titulos.map(t=>`<th>${escapar(t)}</th>`).join('')}</tr></thead><tbody>${filas.map(f=>`<tr>${f.map(v=>`<td>${escapar(v)}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`;
}
async function mostrarInicio() {
    activar('Inicio');
    try {
        const [res, exp] = await Promise.all([api('resumen'),api('expedientes')]);
        const r = res[0] || {};
        const hoy = new Date();
        const iso = `${hoy.getFullYear()}-${String(hoy.getMonth()+1).padStart(2,'0')}-${String(hoy.getDate()).padStart(2,'0')}`;
        const agenda = exp.filter(e => e.fecha_inicio && new Date(e.fecha_inicio).toISOString().slice(0,10) === iso);
        const recientes = [...exp].sort((a,b)=>b.id_expediente-a.id_expediente).slice(0,5);
        contenido.innerHTML = `<div class="encabezado-modulo"><div><h1>Agenda del día</h1><p>${hoy.toLocaleDateString('es-PA',{dateStyle:'full'})}</p></div><button class="boton-principal" onclick="nuevoExpediente()">+ Nuevo expediente</button></div>
        <div class="contadores"><div class="contador pendientes">Pendientes<h2>${r.pendientes ?? 0}</h2></div><div class="contador en-curso">En curso<h2>${r.en_curso ?? 0}</h2></div><div class="contador cerrados">Cerrados<h2>${r.cerrados ?? 0}</h2></div></div>
        <h2>Expedientes con inicio hoy</h2>${agenda.length ? tabla(['Conductor','Aseguradora','Juzgado'],agenda.map(e=>[e.conductor,e.aseguradora,e.juzgado])) : '<p>No hay expedientes con fecha de inicio para hoy.</p>'}
        <h2>Expedientes recientes</h2>${tabla(['Caso','Conductor','Aseguradora','Estado'],recientes.map(e=>[e.numero_caso,e.conductor,e.aseguradora,e.estado]))}`;
    } catch(e) {error(e);}
}
let expedientes = [];
function opcionesFiltro(campo) {return [...new Set(expedientes.map(e=>e[campo]))].filter(Boolean).sort().map(v=>`<option value="${escapar(v)}">${escapar(v)}</option>`).join('');}
async function mostrarExpedientes() {
    activar('Expedientes');
    try {
        expedientes = await api('expedientes');
        contenido.innerHTML = `<div class="encabezado-modulo"><h1>Lista total de expedientes</h1><button class="boton-principal" onclick="nuevoExpediente()">+ Nuevo expediente</button></div><div class="filtros"><input id="buscar" placeholder="Buscar conductor o número de caso" oninput="filtrarExpedientes()">${[['aseguradora','Aseguradora'],['tipo_caso','Tipo de caso'],['abogado','Abogado'],['estado','Estado']].map(([c,t])=>`<select id="f_${c}" onchange="filtrarExpedientes()"><option value="">${t}: Todos</option>${opcionesFiltro(c)}</select>`).join('')}</div><p id="cantidad"></p><div id="listaExpedientes" class="tarjetas-expedientes"></div>`;
        filtrarExpedientes();
    } catch(e) {error(e);}
}
function filtrarExpedientes() {
    const q = document.getElementById('buscar').value.trim().toLowerCase();
    const filas = expedientes.filter(e => `${e.conductor} ${e.numero_caso}`.toLowerCase().includes(q) && ['aseguradora','tipo_caso','abogado','estado'].every(c=>!document.getElementById('f_'+c).value || e[c]===document.getElementById('f_'+c).value));
    document.getElementById('cantidad').textContent = `${filas.length} expedientes encontrados`;
    document.getElementById('listaExpedientes').innerHTML = filas.map(e=>`<article class="tarjeta-expediente"><small>${escapar(e.aseguradora)} · ${escapar(e.numero_caso)}</small><h3>${escapar(e.conductor)}</h3><p>Abogado: ${escapar(e.abogado)}</p><p>Tipo: ${escapar(e.tipo_caso)}</p><p>Juzgado: ${escapar(e.juzgado)}</p><p>Inicio: ${fecha(e.fecha_inicio)}</p><p>Finalización: ${fecha(e.fecha_finalizacion)}</p><p>Formato: ${escapar(e.formato || '—')}</p><strong>${escapar(e.estado)}</strong></article>`).join('') || '<p>No se encontraron expedientes.</p>';
}
function abrirFormulario(titulo, campos, guardar) {
    document.getElementById('ventanaFormulario')?.remove();
    const dialog = document.createElement('dialog');
    dialog.id='ventanaFormulario';
    dialog.innerHTML=`<form id="formRegistro"><div class="encabezado-modulo"><h2>${escapar(titulo)}</h2><button type="button" class="boton-secundario" id="cerrarFormulario">×</button></div><div class="campos-formulario">${campos.map(c=>`<label>${escapar(c.label)}${c.opciones ? `<select name="${c.name}" ${c.required?'required':''}><option value="">Seleccione</option>${c.opciones.map(o=>`<option value="${escapar(o[0])}">${escapar(o[1])}</option>`).join('')}</select>` : `<input name="${c.name}" type="${c.type||'text'}" ${c.required?'required':''} ${c.max?`maxlength="${c.max}"`:''}>`}</label>`).join('')}</div><p class="aviso-error" id="errorFormulario" role="alert"></p><div class="acciones"><button type="button" class="boton-secundario" id="cancelarFormulario">Cancelar</button><button type="submit" class="boton-principal">Guardar</button></div></form>`;
    document.body.append(dialog);
    dialog.addEventListener('close',()=>dialog.remove());
    for(const id of ['cerrarFormulario','cancelarFormulario']) document.getElementById(id).onclick=()=>dialog.close();
    dialog.querySelector('form').onsubmit=async e=>{
        e.preventDefault();
        const boton=e.target.querySelector('[type=submit]'); boton.disabled=true;
        try { const datos=Object.fromEntries(new FormData(e.target)); await guardar(datos); dialog.close(); }
        catch(err){dialog.querySelector('#errorFormulario').textContent=err.message;}
        finally{boton.disabled=false;}
    };
    dialog.showModal();
}
async function nuevoExpediente() {
    try {
        const [a,t,b,j]=await Promise.all(['aseguradoras','tipos-caso','abogados','juzgados'].map(x=>api(x)));
        abrirFormulario('Nuevo expediente',[
            {name:'conductor',label:'Conductor',required:true,max:150},
            {name:'numero_caso',label:'Número de caso',required:true,max:50},
            {name:'id_aseguradora',label:'Aseguradora',required:true,opciones:a.map(x=>[x.id_aseguradora,x.nombre])},
            {name:'id_tipo_caso',label:'Tipo de proceso',required:true,opciones:t.map(x=>[x.id_tipo_caso,x.nombre])},
            {name:'id_abogado',label:'Abogado',required:true,opciones:b.map(x=>[x.id_abogado,`${x.nombre} ${x.apellido}`])},
            {name:'id_juzgado',label:'Juzgado',required:true,opciones:j.map(x=>[x.id_juzgado,`${x.nombre} (${x.ubicacion||'Sin ubicación'})`])},
            {name:'fecha_inicio',label:'Fecha de inicio',type:'date',required:true},
            {name:'fecha_finalizacion',label:'Fecha de finalización',type:'date'},
            {name:'formato',label:'Formato',max:100},
            {name:'estado',label:'Estado',required:true,opciones:['Pendiente','En curso','Cerrado'].map(x=>[x,x])}
        ],async d=>{
            if(d.fecha_finalizacion && d.fecha_finalizacion<d.fecha_inicio) throw new Error('La fecha final no puede ser anterior a la inicial');
            for(const k of ['id_aseguradora','id_tipo_caso','id_abogado','id_juzgado']) d[k]=Number(d[k]);
            d.fecha_finalizacion=d.fecha_finalizacion||null; d.formato=d.formato||null;
            await api('expedientes',d); await mostrarExpedientes();
        });
    } catch(e){error(e);}
}
const catalogos={
    'aseguradoras':{titulo:'Aseguradoras',singular:'aseguradora',id:'id_aseguradora',campos:[{name:'nombre',label:'Nombre',required:true,max:100}]},
    'tipos-caso':{titulo:'Tipos de casos',singular:'tipo de caso',id:'id_tipo_caso',campos:[{name:'nombre',label:'Nombre',required:true,max:100}]},
    'abogados':{titulo:'Abogados',singular:'abogado',id:'id_abogado',campos:[{name:'nombre',label:'Nombre',required:true,max:100},{name:'apellido',label:'Apellido',required:true,max:100},{name:'correo',label:'Correo',type:'email',max:150},{name:'telefono',label:'Teléfono',max:20}]},
    'juzgados':{titulo:'Juzgados',singular:'juzgado',id:'id_juzgado',campos:[{name:'nombre',label:'Nombre',required:true,max:150},{name:'ubicacion',label:'Ubicación',max:150}]}
};
async function mostrarCatalogo(tipo){
    const c=catalogos[tipo]; if(!c)return;
    activar(c.titulo);
    try{
        const datos=await api(tipo);
        contenido.innerHTML=`<div class="encabezado-modulo"><h1>${c.titulo}</h1><button class="boton-principal" id="agregarCatalogo">+ Registrar ${c.singular}</button></div>${tabla(['ID',...c.campos.map(x=>x.label)],datos.map(d=>[d[c.id],...c.campos.map(x=>d[x.name])]))}`;
        document.getElementById('agregarCatalogo').onclick=()=>abrirFormulario('Registrar '+c.singular,c.campos,async d=>{
            for(const k of c.campos){d[k.name]=d[k.name].trim();if(k.required&&!d[k.name])throw new Error(k.label+' es obligatorio');if(!k.required&&!d[k.name])d[k.name]=null;}
            await api(tipo,d); await mostrarCatalogo(tipo);
        });
    }catch(e){error(e);}
}
async function mostrarReportes(){
    activar('Reportes');
    try{
        const datos=await api('reportes/aseguradoras');
        contenido.innerHTML=`<h1>Reportes</h1><h2>Expedientes por aseguradora</h2>${tabla(['Aseguradora','Total de expedientes'],datos.map(d=>[d.aseguradora,d.total_expedientes]))}`;
    }catch(e){error(e);}
}
async function cerrarSesion(){try{await api('logout',{});location.href='/login';}catch(e){error(e);}}
async function iniciar(){try{const s=await api('sesion');document.getElementById('usuarioActivo').textContent=s.usuario+' · '+s.rol;await mostrarInicio();}catch(e){error(e);}}
iniciar();

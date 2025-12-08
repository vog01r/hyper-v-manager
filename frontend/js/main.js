function loadVMs() {
    fetch('/vms').then(r=>r.json()).then(vms=>{
        let html = vms.map(vm=>`
            <div class="vm">
                <strong>${vm.Name}</strong> → ${vm.State}
                <button onclick="action('start','${vm.Name}')">Start</button>
                <button onclick="action('stop','${vm.Name}')">Stop</button>
                <button onclick="action('delete','${vm.Name}')">Delete</button>
            </div>`).join('');
        document.getElementById('vms').innerHTML = html || '<p>Aucune VM pour le moment</p>';
    });
}
function action(type,name){
    const method = type==='delete'?'DELETE':'POST';
    fetch(`/${type}/${name}`,{method}).then(()=>loadVMs());
}
document.getElementById('create').onclick=()=>{fetch('/create',{method:'POST'}).then(()=>loadVMs());}
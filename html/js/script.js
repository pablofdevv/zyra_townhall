let currentListType = null;
let selectedItem = null;

// Escuchar mensajes del cliente Lua
window.addEventListener('message', (event) => {
    const data = event.data;

    switch (data.action) {
        case 'showMainMenu':
            showMainMenu();
            break;

        case 'showVehicleList':
            document.getElementById('mainMenuContainer').classList.remove('show');
            showVehicleList(data.vehicles, data.price);
            break;

        case 'showJobList':
            document.getElementById('mainMenuContainer').classList.remove('show');
            showJobList(data.jobs);
            break;

        case 'hideAll':
            hideAll();
            break;
    }
});

// Mostrar menú principal
function showMainMenu() {
    hideAll();
    document.getElementById('mainMenuContainer').classList.add('show');
}

// Cerrar menú principal
function closeMainMenu() {
    document.getElementById('mainMenuContainer').classList.remove('show');
    fetch(`https://${GetParentResourceName()}/closeMenu`, {
        method: 'POST',
        body: JSON.stringify({})
    });
}

// Eventos de botones del menú principal
document.getElementById('btnCloseMainMenu').addEventListener('click', closeMainMenu);

document.getElementById('btnMainMenuRecover').addEventListener('click', () => {
    fetch(`https://${GetParentResourceName()}/openRecovery`, {
        method: 'POST',
        body: JSON.stringify({})
    });
});

document.getElementById('btnMainMenuJobs').addEventListener('click', () => {
    fetch(`https://${GetParentResourceName()}/getJobs`, {
        method: 'POST',
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(jobs => {
        document.getElementById('mainMenuContainer').classList.remove('show');
        showJobList(jobs);
    });
});

document.getElementById('btnMainMenuLicenses').addEventListener('click', () => {
    fetch(`https://${GetParentResourceName()}/getLicenses`, {
        method: 'POST',
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(licenses => {
        document.getElementById('mainMenuContainer').classList.remove('show');
        showLicenseList(licenses);
    });
});

// Cerrar con ESC
document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') {
        const confirmDialog = document.getElementById('confirmDialog');
        const mainList = document.getElementById('mainList');
        const mainMenuContainer = document.getElementById('mainMenuContainer');

        if (confirmDialog.classList.contains('show')) {
            closeConfirmDialog();
        } else if (mainList.classList.contains('show')) {
            closeMainList();
            // Volver al menu principal
            showMainMenu();
        } else if (mainMenuContainer.classList.contains('show')) {
            closeMainMenu();
        }
    }
});

// Mostrar la lista de vehículos
function showVehicleList(vehicles, price) {
    currentListType = 'vehicles';
    
    document.getElementById('mainTitle').innerText = 'Recuperar Papeles';
    document.getElementById('mainIcon').className = 'fa-solid fa-scroll';

    const container = document.getElementById('mainList');
    const buttonsList = document.getElementById('mainButtons');

    buttonsList.innerHTML = '';

    if (!vehicles || vehicles.length === 0) {
        buttonsList.innerHTML = `
            <div class="empty-state">
                <i class="fa-solid fa-car-burst"></i>
                <span>No tienes vehículos registrados a tu nombre.</span>
            </div>
        `;
    } else {
        vehicles.forEach((vehicle, index) => {
            const btn = document.createElement('div');
            btn.className = 'button';
            btn.innerHTML = `
                <div class="icon">
                    <i class="fa-solid fa-car-side"></i>
                </div>
                <div class="column">
                    <div class="header">${vehicle.label}</div>
                    <div class="text">Precio: $${price}</div>
                </div>
                <div class="plate-badge">${vehicle.plate}</div>
            `;
            btn.addEventListener('click', () => {
                showConfirmDialog('vehicle', vehicle, price);
            });
            buttonsList.appendChild(btn);
        });
    }

    container.classList.add('show');
}

// Mostrar la lista de trabajos
function showJobList(jobs) {
    currentListType = 'jobs';
    
    document.getElementById('mainTitle').innerText = 'Bolsa de Empleo';
    document.getElementById('mainIcon').className = 'fa-solid fa-handshake';

    const container = document.getElementById('mainList');
    const buttonsList = document.getElementById('mainButtons');

    buttonsList.innerHTML = '';

    if (!jobs || jobs.length === 0) {
        buttonsList.innerHTML = `
            <div class="empty-state">
                <i class="fa-solid fa-briefcase"></i>
                <span>No hay trabajos disponibles en este momento.</span>
            </div>
        `;
    } else {
        jobs.forEach((job, index) => {
            const btn = document.createElement('div');
            btn.className = 'button';
            btn.innerHTML = `
                <div class="icon">
                    <i class="fa-solid fa-helmet-safety"></i>
                </div>
                <div class="column">
                    <div class="header">${job.label}</div>
                    <div class="text">${job.description}</div>
                </div>
            `;
            btn.addEventListener('click', () => {
                showConfirmDialog('job', job);
            });
            buttonsList.appendChild(btn);
        });
    }

    container.classList.add('show');
}

// Mostrar la lista de licencias
function showLicenseList(licenses) {
    currentListType = 'licenses';
    
    document.getElementById('mainTitle').innerText = 'Licencias y Documentos';
    document.getElementById('mainIcon').className = 'fa-solid fa-address-card';

    const container = document.getElementById('mainList');
    const buttonsList = document.getElementById('mainButtons');

    buttonsList.innerHTML = '';

    if (!licenses || licenses.length === 0) {
        buttonsList.innerHTML = `
            <div class="empty-state">
                <i class="fa-solid fa-id-card-clip"></i>
                <span>No hay licencias disponibles.</span>
            </div>
        `;
    } else {
        licenses.forEach((license) => {
            const btn = document.createElement('div');
            btn.className = 'button';
            btn.innerHTML = `
                <div class="icon">
                    <i class="${license.icon || 'fa-solid fa-id-card'}"></i>
                </div>
                <div class="column">
                    <div class="header">${license.label}</div>
                    <div class="text">${license.description}</div>
                </div>
                <div class="plate-badge">$${license.price}</div>
            `;
            btn.addEventListener('click', () => {
                showConfirmDialog('license', license, license.price);
            });
            buttonsList.appendChild(btn);
        });
    }

    container.classList.add('show');
}

// Cerrar lista principal
function closeMainList() {
    const container = document.getElementById('mainList');
    container.classList.remove('show');
}

// Mostrar diálogo de confirmación
function showConfirmDialog(type, item, price) {
    selectedItem = { type, data: item };

    const confirmTitle = document.getElementById('confirmTitle');
    const confirmIcon = document.getElementById('confirmIcon');
    const confirmText = document.getElementById('confirmText');
    const btnAcceptText = document.getElementById('confirmAcceptText');

    if (type === 'vehicle') {
        confirmTitle.innerText = 'Recuperar Papeles';
        confirmIcon.className = 'fa-solid fa-scroll';
        btnAcceptText.innerText = 'Recuperar';
        confirmText.innerHTML = `
            ¿Deseas recuperar los papeles del vehículo
            <strong>${item.label}</strong>
            (Matrícula: <strong>${item.plate}</strong>)
            por <strong>$${price}</strong>?
        `;
    } else if (type === 'job') {
        confirmTitle.innerText = 'Cambiar Trabajo';
        confirmIcon.className = 'fa-solid fa-handshake';
        btnAcceptText.innerText = 'Aceptar Empleo';
        confirmText.innerHTML = `
            ¿Deseas cambiar tu trabajo actual y ser contratado como
            <strong>${item.label}</strong>?
        `;
    } else if (type === 'license') {
        confirmTitle.innerText = 'Expedir Documento';
        confirmIcon.className = item.icon || 'fa-solid fa-address-card';
        btnAcceptText.innerText = 'Pagar y Obtener';
        confirmText.innerHTML = `
            ¿Deseas expedir el documento
            <strong>${item.label}</strong>
            por <strong>$${price}</strong>?
        `;
    }

    // Ocultar la lista
    document.getElementById('mainList').classList.remove('show');

    // Mostrar el diálogo
    document.getElementById('confirmDialog').classList.add('show');
}

// Cerrar diálogo sin confirmar
function closeConfirmDialog() {
    document.getElementById('confirmDialog').classList.remove('show');
    // Volver a mostrar la lista
    document.getElementById('mainList').classList.add('show');
    selectedItem = null;
}

// Ocultar todo
function hideAll() {
    document.getElementById('mainList').classList.remove('show');
    document.getElementById('mainMenuContainer').classList.remove('show');
    document.getElementById('confirmDialog').classList.remove('show');
    selectedItem = null;
}

// Botón Cancelar
document.getElementById('btnCancel').addEventListener('click', () => {
    closeConfirmDialog();
});

// Botón Aceptar
document.getElementById('btnAccept').addEventListener('click', () => {
    if (!selectedItem) return;

    if (selectedItem.type === 'vehicle') {
        fetch(`https://${GetParentResourceName()}/confirmRecover`, {
            method: 'POST',
            body: JSON.stringify({
                plate: selectedItem.data.plate,
                label: selectedItem.data.label
            })
        });
    } else if (selectedItem.type === 'job') {
        fetch(`https://${GetParentResourceName()}/confirmJob`, {
            method: 'POST',
            body: JSON.stringify({
                name: selectedItem.data.name,
                label: selectedItem.data.label
            })
        });
    } else if (selectedItem.type === 'license') {
        fetch(`https://${GetParentResourceName()}/confirmLicense`, {
            method: 'POST',
            body: JSON.stringify({
                name: selectedItem.data.name,
                label: selectedItem.data.label,
                price: selectedItem.data.price
            })
        });
    }

    hideAll();
});

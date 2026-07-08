window.addEventListener('message', function(event) {
    const container = document.getElementById("menu-container");

    if (event.data.action === "open") {
        container.style.display = "flex";
        renderAirports(event.data.airports);
    } else if (event.data.action === "close") {
        container.style.display = "none";
    }
});

function renderAirports(airports) {
    const listElement = document.getElementById("airports-list");
    listElement.innerHTML = ""; // Clear existing

    airports.forEach(airport => {
        const card = document.createElement("div");
        
        // Determine styling parameters
        const isSafe = airport.status === "safe";
        const statusClass = isSafe ? "success" : "danger";
        const serviceClass = airport.servicesStatus || "success";
        
        // Apply featured gold border if safe (Los Santos & Paleto)
        card.className = `airport-card ${isSafe ? "featured" : ""}`;
        
        // Apply colored line color matching the safety status
        const titleLineColor = isSafe ? "gold" : "red";
        
        // Apply button class: danger-btn for unsafe sandy shores
        const btnClass = isSafe ? "" : "danger-btn";

        card.innerHTML = `
            <div class="card-image-wrapper">
                <img src="images/${airport.image}" alt="${airport.label}" class="card-image">
                <div class="location-badge">
                    <i class="fa-solid fa-location-dot"></i>
                    <span>${airport.subLabel}</span>
                </div>
            </div>
            <div class="card-body">
                <div class="card-title-group">
                    <h2>${airport.label}</h2>
                    <div class="card-title-line ${titleLineColor}"></div>
                </div>
                <p class="card-desc">${airport.description}</p>
                
                <div class="card-divider"></div>
                
                <div class="card-info-row">
                    <div class="info-label-group">
                        <i class="fa-shield-halved fa-solid"></i>
                        <span>STATUS</span>
                    </div>
                    <span class="badge-value ${statusClass}">${airport.statusLabel}</span>
                </div>
                
                <div class="card-info-row">
                    <div class="info-label-group">
                        <i class="fa-solid fa-briefcase"></i>
                        <span>SERVIÇOS</span>
                    </div>
                    <span class="badge-value ${serviceClass}">${airport.services}</span>
                </div>
                
                <div class="card-info-row">
                    <div class="info-label-group">
                        <i class="fa-solid fa-ticket"></i>
                        <span>PREÇO DA PASSAGEM</span>
                    </div>
                    <span class="price-text">$${airport.price}</span>
                </div>
                
                <div class="card-actions">
                    <button class="book-trigger-btn ${btnClass}" id="trigger-${airport.id}">
                        <span class="btn-left-content">
                            <i class="fa-solid fa-plane"></i>
                            RESERVAR PASSAGEM
                        </span>
                        <i class="fa-solid fa-arrow-right btn-arrow"></i>
                    </button>
                    <div class="payment-selection" id="pay-select-${airport.id}">
                        <button class="pay-btn cash" id="pay-cash-${airport.id}">
                            <i class="fa-solid fa-money-bill-wave"></i> Dinheiro
                        </button>
                        <button class="pay-btn bank" id="pay-bank-${airport.id}">
                            <i class="fa-solid fa-building-columns"></i> Banco
                        </button>
                    </div>
                </div>
            </div>
        `;

        listElement.appendChild(card);

        // Bind events to interactive elements inside this card
        const triggerBtn = card.querySelector(`#trigger-${airport.id}`);
        const paySelect = card.querySelector(`#pay-select-${airport.id}`);
        const cashBtn = card.querySelector(`#pay-cash-${airport.id}`);
        const bankBtn = card.querySelector(`#pay-bank-${airport.id}`);

        triggerBtn.addEventListener("click", () => {
            triggerBtn.style.display = "none";
            paySelect.classList.add("active");
        });

        cashBtn.addEventListener("click", () => {
            sendTicketPurchase(airport.id, "cash");
        });

        bankBtn.addEventListener("click", () => {
            sendTicketPurchase(airport.id, "bank");
        });
    });
}

function sendTicketPurchase(airportId, payType) {
    fetch(`https://${GetParentResourceName()}/purchaseTicket`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json; charset=UTF-8",
        },
        body: JSON.stringify({
            airportId: airportId,
            payType: payType
        })
    }).then(resp => resp.json()).then(data => {
        // Handle response
    }).catch(err => {
        console.error("Error purchasing ticket:", err);
    });
}

// Close NUI when ESC is pressed
document.addEventListener("keydown", function(e) {
    if (e.key === "Escape") {
        fetch(`https://${GetParentResourceName()}/close`, {
            method: "POST",
            headers: {
                "Content-Type": "application/json; charset=UTF-8",
            },
            body: JSON.stringify({})
        });
    }
});

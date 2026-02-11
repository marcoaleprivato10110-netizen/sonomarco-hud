const ms_tapeContainer = document.getElementById('tape-container');
const ms_maxSpeed = 400;

if (ms_tapeContainer) {
    for (let i = 0; i <= ms_maxSpeed; i += 10) {
        let div = document.createElement('div');
        div.className = 'tape-number';
        div.innerText = i;
        ms_tapeContainer.appendChild(div);
    }
}

window.addEventListener('message', function (event) {
    const data = event.data;

    if (data.type === "toggle") {
        const vehHud = document.getElementById('veh-hud');
        if (data.show) {
            vehHud.classList.remove('hide');
            vehHud.classList.add('show');
            vehHud.style.display = 'block';
        } else {
            vehHud.classList.remove('show');
            vehHud.classList.add('hide');
            setTimeout(() => {
                vehHud.style.display = 'none';
            }, 400);
        }
    }

    if (data.type === "updateStatus") {
        let safeHealth = data.health;
        if (safeHealth < 0) safeHealth = 0;

        const healthBar = document.getElementById('health-bar');
        if (healthBar) healthBar.style.width = safeHealth + '%';
        
        const armorBar = document.getElementById('armor-bar');
        const armorWidget = document.querySelector('.armor-widget');
        if (armorBar) armorBar.style.width = data.armor + '%';
        if (armorWidget) {
            if (data.armor > 0) {
                armorWidget.style.display = 'block';
            } else {
                armorWidget.style.display = 'none';
            }
        }

        const foodBar = document.getElementById('food-bar');
        if (foodBar) foodBar.style.width = data.food + '%';
        const waterBar = document.getElementById('water-bar');
        if (waterBar) waterBar.style.width = data.thirst + '%';
        const stressBar = document.getElementById('stress-bar');
        const stressWidget = document.querySelector('.stress-widget');
        if (stressBar) stressBar.style.width = (data.stress || 0) + '%';
        if (stressWidget && typeof data.showStress !== 'undefined') {
            stressWidget.style.display = data.showStress ? 'block' : 'none';
        }

        let healthIcon = document.querySelector('.health .stat-label i');
        if (healthIcon) {
            if (safeHealth <= 0) {
                healthIcon.classList.remove('fa-heart-pulse');
                healthIcon.classList.add('fa-skull');
            } else {
                healthIcon.classList.add('fa-heart-pulse');
                healthIcon.classList.remove('fa-skull');
            }
        }
    }

    if (data.type === "updateStatusSingle") {
        if (data.key === "thirst") {
            const waterBar = document.getElementById('water-bar');
            if (waterBar) waterBar.style.width = data.val + '%';
        }
        if (data.key === "food") {
            const foodBar = document.getElementById('food-bar');
            if (foodBar) foodBar.style.width = data.val + '%';
        }
        if (data.key === "stress") {
            const stressBar = document.getElementById('stress-bar');
            if (stressBar) stressBar.style.width = data.val + '%';
        }
    }

    if (data.type === "updateVehicle") {

        let ms_speed = Math.abs(data.speed) + 5;
        let ms_pixels = 5;
        let ms_translate = -(ms_speed * ms_pixels);
        if (ms_tapeContainer) {
            ms_tapeContainer.style.transform = `translateX(${ms_translate}px)`;
        }

        let gearBox = document.querySelector('.gear-box');
        if (gearBox) {
            if (data.isManual === false) {
                gearBox.style.visibility = 'hidden'; 
                gearBox.style.display = 'flex'; 
            } else {
                gearBox.style.visibility = 'visible';
                gearBox.style.display = 'flex';
                
                let ms_gearDisp = "N";
                if (data.gear == 0) ms_gearDisp = "N";
                else if (data.gear == -1) ms_gearDisp = "R";
                else ms_gearDisp = data.gear;

                let ms_gearEl = document.getElementById('gear-text');
                if (ms_gearEl) {
                    ms_gearEl.innerText = ms_gearDisp;
                    if (data.gear == 0) ms_gearEl.style.color = "#ccc";
                    else ms_gearEl.style.color = "#fff";
                }
            }
        }

        let ms_fuelBox = document.querySelector('.fuel-box');
        if (ms_fuelBox) {
            if (data.showFuel === false) {
                ms_fuelBox.style.display = 'none';
            } else {
                ms_fuelBox.style.display = 'flex';
            }
        }

        let ms_fuelBar = document.getElementById('fuel-bar');
        let ms_fuelFill = document.querySelector('.fuel-bar-fill');

        if (ms_fuelBar) ms_fuelBar.style.width = data.fuel + '%';

        if (ms_fuelFill) {
            if (data.fuel <= 25) {
                ms_fuelFill.style.backgroundColor = "#ff4757";
                ms_fuelFill.style.boxShadow = "none";
            } else {
                ms_fuelFill.style.backgroundColor = "white";
                ms_fuelFill.style.boxShadow = "none";
            }
        }

        let ms_engIcon = document.getElementById('icon-engine');
        let ms_battIcon = document.getElementById('icon-battery');
        let ms_oilIcon = document.getElementById('icon-oil');
        let ms_brakeIcon = document.getElementById('icon-brakes');

        if (data.engineHealth < 300) {
            if (ms_battIcon) ms_battIcon.classList.add('icon-alert');
            if (ms_brakeIcon) ms_brakeIcon.classList.add('icon-alert');
        } else {
            if (ms_battIcon) ms_battIcon.classList.remove('icon-alert');
            if (ms_brakeIcon) ms_brakeIcon.classList.remove('icon-alert');
        }

        if (data.engineHealth < 700) {
            if (ms_engIcon) ms_engIcon.classList.add('icon-alert');
        } else {
            if (ms_engIcon) ms_engIcon.classList.remove('icon-alert');
        }

        if (data.engineHealth < 100) {
            if (ms_oilIcon) ms_oilIcon.classList.add('icon-alert');
        } else {
            if (ms_oilIcon) ms_oilIcon.classList.remove('icon-alert');
        }

        if (data.brakeHealth < 300) {
            if (ms_brakeIcon) ms_brakeIcon.classList.add('icon-alert');
        } else {
            if (ms_brakeIcon) ms_brakeIcon.classList.remove('icon-alert');
        }

        let ms_kms = data.odometer ? data.odometer : 0.0;
        let odometerText = document.getElementById('odometer-text');
        if (odometerText) odometerText.innerText = ms_kms.toFixed(1) + " km";

        const maxOdometer = 999.9;
        const odometerRotation = (Math.min(ms_kms, maxOdometer) / maxOdometer) * 270;
        const odometerNeedle = document.getElementById('odometer-needle');
        if (odometerNeedle) {
            odometerNeedle.style.transform = `rotate(${odometerRotation}deg)`;
        }
    }
});
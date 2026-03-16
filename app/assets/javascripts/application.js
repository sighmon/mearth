function replaceLocalWeather(url) {
  const card = document.querySelector('[data-local-weather-card="true"]');

  if (!card) {
    return;
  }

  fetch(url, {
    headers: {
      "X-Requested-With": "XMLHttpRequest"
    }
  })
    .then((response) => {
      if (!response.ok) {
        throw new Error("Unable to load local weather");
      }

      return response.text();
    })
    .then((html) => {
      card.outerHTML = html;
    })
    .catch(() => {
      // Keep the placeholder card if live data fails.
    });
}

function localWeatherElements() {
  return {
    button: document.querySelector("[data-use-location]"),
    status: document.querySelector("[data-location-status]")
  };
}

function setLocationStatus(message) {
  const { status } = localWeatherElements();

  if (status) {
    status.textContent = message;
  }
}

function setLocationButtonState({ disabled, label }) {
  const { button } = localWeatherElements();

  if (!button) {
    return;
  }

  button.disabled = disabled;
  button.textContent = label;
}

function requestLocalWeather() {
  const endpoint = "/home/localwx";

  if (!("geolocation" in navigator)) {
    setLocationStatus("This browser does not support location. You can still compare Mars with the default Earth match.");
    replaceLocalWeather(endpoint);
    return;
  }

  setLocationButtonState({ disabled: true, label: "Checking location..." });
  setLocationStatus("Waiting for your browser to confirm location access.");

  navigator.geolocation.getCurrentPosition(
    (position) => {
      const params = new URLSearchParams({
        latitude: position.coords.latitude,
        longitude: position.coords.longitude
      });

      setLocationStatus("Location received. Loading local weather.");
      replaceLocalWeather(`${endpoint}?${params.toString()}`);
    },
    (error) => {
      setLocationButtonState({ disabled: false, label: "Use my location" });

      if (error && error.code === error.PERMISSION_DENIED) {
        setLocationStatus(
          "Location access is blocked. In Safari on macOS, open Safari > Settings for This Website > Location and switch it to Ask or Allow, then click again."
        );
      } else if (error && error.code === error.TIMEOUT) {
        setLocationStatus("Location request timed out. Click again and approve access if Safari asks.");
      } else {
        setLocationStatus("Your location could not be determined. Check Safari's Location setting for this site and try again.");
      }

      replaceLocalWeather(endpoint);
    },
    { timeout: 6000 }
  );
}

document.addEventListener("click", (event) => {
  const trigger = event.target.closest("[data-use-location]");

  if (!trigger) {
    return;
  }

  requestLocalWeather();
});

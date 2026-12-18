<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>Deadlock</title>
  <defs>
    <linearGradient id="main" x2="1" y2="1">
      <stop stop-color="{{ icon_main }}"/>
      <stop offset="1" stop-color="{{ icon_main_end }}"/>
    </linearGradient>
    <circle id="disc" cx="256" cy="256" r="211"/>
  </defs>
  <use href="#disc" y="11" fill="{{ icon_shadow }}"/>
  <use href="#disc" fill="url(#main)"/>
  <g fill="none" stroke="{{ icon_shadow }}" stroke-width="10">
    <circle cx="256" cy="256" r="182"/>
    <path d="M45 256H467M256 45V467M127 127L385 385M127 385L385 127"/>
  </g>
  <path fill="{{ icon_shadow }}" d="M120 256C180 215 207 184 256 184S332 215 392 256C332 297 305 328 256 328S180 297 120 256Z"/>
  <circle cx="256" cy="256" r="41" fill="none" stroke="{{ icon_mark }}" stroke-width="20"/>
</svg>

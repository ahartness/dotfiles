<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
<title>Oversteer</title>
<defs>
<linearGradient id="main" x2="1" y2="1">
<stop stop-color="{{ icon_main }}"/><stop offset="1" stop-color="{{ icon_main_end }}"/>
</linearGradient>
</defs>
<defs>
<path id="wheel" fill-rule="evenodd" d="M256 50a206 206 0 1 0 0 412 206 206 0 1 0 0-412Z
M94 230C98 193 118 194 124 163C187 63 325 63 388 163C394 194 414 193 418 230C380 267 315 205 256 205S132 267 94 230Z
M101 306C109 273 172 281 196 310Q221 340 220 397C219 449 106 365 101 306Z
M411 306C403 273 340 281 316 310Q291 340 292 397C293 449 406 365 411 306Z"/>
</defs>
<use href="#wheel" y="11" fill="{{ icon_shadow }}"/>
<use href="#wheel" fill="url(#main)"/>
<path fill="{{ icon_paper }}" d="M159 234Q256 176 353 234L366 286Q296 286 291 375H221Q216 286 146 286Z"/>
<circle cx="256" cy="257" r="52" fill="{{ icon_main_end }}"/>
<circle cx="256" cy="257" r="41" fill="{{ icon_shadow }}"/>
<path d="M243 51H269V87H243Z" fill="{{ icon_paper }}"/>
</svg>

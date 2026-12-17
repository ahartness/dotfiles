<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
<title>Path of Exile 2</title>
<defs>
<linearGradient id="main" x2="1" y2="1">
<stop stop-color="{{ icon_main }}"/><stop offset="1" stop-color="{{ icon_main_end }}"/>
</linearGradient>
</defs>
<defs>
<path id="half" d="M256 82L229 55H82Q131 84 131 127L134 167 112 183 45 156Q48 211 89 236L62 228Q73 276 115 296L99 301 147 331 166 458 197 359 232 373 256 407Z"/>
<g id="crest"><use href="#half"/><use href="#half" transform="translate(512) scale(-1 1)"/></g>
<path id="p" fill-rule="evenodd" d="M121 185H173C239 185 235 264 171 264H155V301L168 312H121L133 301V196ZM155 201V248H168C205 248 206 201 171 201Z"/>
</defs>
<use href="#crest" y="11" fill="{{ icon_shadow }}"/>
<use href="#crest" fill="url(#main)"/>
<path fill="{{ icon_shadow }}" opacity=".65" d="M107 186L256 96 405 186V302L256 378 107 302Z"/>
<path fill="{{ icon_paper }}" d="M125 70H211L181 115 151 134Q148 93 125 70M387 70H301L331 115 361 134Q364 93 387 70M256 85L278 116 256 147 234 116Z"/>
<g fill="{{ icon_paper }}">
<use href="#p"/>
<path fill-rule="evenodd" d="M256 215C313 215 313 316 256 316S199 215 256 215ZM256 232C227 232 227 299 256 299S285 232 256 232Z"/>
<path d="M303 185H390L386 214 375 202H337V238H366L377 230V263L366 255H337V295H376L392 280 387 312H303L315 301V196Z"/>
</g></svg>

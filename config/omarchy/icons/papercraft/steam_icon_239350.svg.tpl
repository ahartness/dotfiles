<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
<title>Spelunky</title>
<defs>
  <linearGradient id="main" x2="1" y2="1">
    <stop stop-color="{{ icon_main }}"/>
    <stop offset="1" stop-color="{{ icon_main_end }}"/>
  </linearGradient>
  <path id="hat" d="M40 176L105 190 137 73 179 50 256 69 333 50 375 73 407 190 472 176 456 232 390 257H122L56 232Z"/>
  <path id="face" d="M116 233H396V291H421L443 313V351L417 377H385L351 418 300 441H212L161 418 127 377H95L69 351V313L91 291H116Z"/>
</defs>
<g fill="{{ icon_shadow }}" transform="translate(0 11)">
  <use href="#face"/>
  <use href="#hat"/>
</g>
<use href="#face" fill="{{ icon_paper }}"/>
<path fill="{{ icon_main }}" d="M93 321H127V354H110L93 337ZM419 321H385V354H402L419 337ZM161 418L212 429H300L351 418 300 441H212Z"/>
<g fill="{{ icon_shadow }}">
  <path d="M105 230H407V293L375 311V340H348V270H164V340H137V311L105 293Z"/>
  <path d="M188 292H218V341H188ZM294 292H324V341H294Z"/>
  <path d="M216 388L256 396 296 388 279 410H233Z"/>
</g>
<path fill="{{ icon_mark }}" d="M207 349L227 328H285L305 349V370L285 385H227L207 370Z"/>
<path fill="{{ icon_paper }}" d="M223 350L235 338H260L248 350Z"/>
<use href="#hat" fill="url(#main)"/>
<path fill="{{ icon_main_end }}" d="M137 73L179 50 256 69 333 50 375 73 256 101Z"/>
<path fill="{{ icon_main }}" d="M375 73L407 190 351 200Z"/>
<path fill="{{ icon_shadow }}" d="M117 146L256 160 395 146 407 190 256 209 105 190Z"/>
<path fill="{{ icon_paper }}" d="M40 176L105 190 256 204 407 190 472 176 420 205 256 222 92 205Z"/>
<path fill="{{ icon_shadow }}" d="M202 141L228 115H284L310 141V195L284 221H228L202 195Z"/>
<path fill="{{ icon_mark }}" d="M216 147L234 129H278L296 147V189L278 207H234L216 189Z"/>
<path fill="{{ icon_paper }}" d="M230 153L241 142H269L254 158 230 176Z"/>
</svg>

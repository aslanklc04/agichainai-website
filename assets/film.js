/* Silent looping films: play only while visible; one button pauses them all. No tracking. */
(function(){var d=document;var V=[].slice.call(d.querySelectorAll("video[data-film]"));if(!V.length)return;var az=matchMedia("(prefers-reduced-motion: reduce)").matches||(navigator.connection&&navigator.connection.saveData),dur=az,tel=matchMedia("(max-width:640px)").matches;try{var h=localStorage.getItem("film-dur");if(h)dur=h==="1"}catch(e){}
function yaz(){V.forEach(function(v){var b=v.nextElementSibling;b.hidden=false;b.className=dur?"dur":"";b.setAttribute("aria-label",dur?b.dataset.oyna:b.dataset.dur)})}
function bak(v){if(v.gor&&!dur){if(!v.src)v.src=tel&&v.dataset.tel||v.dataset.film;var p=v.play();if(p)p.catch(function(){})}else v.pause()}
V.forEach(function(v){if(tel&&v.dataset.telp)v.poster=v.dataset.telp;v.muted=true;v.nextElementSibling.addEventListener("click",function(){dur=!dur;try{localStorage.setItem("film-dur",dur?"1":"0")}catch(e){}yaz();V.forEach(bak)})});yaz();
if(!("IntersectionObserver" in window)){V.forEach(function(v){v.gor=1;bak(v)});return}
var I=new IntersectionObserver(function(E){E.forEach(function(e){e.target.gor=e.isIntersecting;bak(e.target)})},{rootMargin:"120px"});V.forEach(function(v){I.observe(v)})})();

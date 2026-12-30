// Fills ::: comments with a button that loads giscus, so nothing is sent to
// giscus.app or GitHub before the reader asks for it (load: auto skips the button).
(function(){
  var box=document.querySelector(".comments"),root=document.documentElement;
  if(!box)return;
  var conf=document.querySelector('meta[name="orna-comments"]');
  if(!conf){box.textContent="Comments are not set up: add the comments settings to the site's .ornarc.";return;}

  function theme(){return root.getAttribute("data-theme")==="dark"?"dark":"light"}

  function load(){
    var s=document.createElement("script"),target=document.createElement("div");
    target.className="giscus"; // giscus puts its frame in here
    ["repo","repoId","category","categoryId","lang"].forEach(function(k){s.dataset[k]=conf.dataset[k]});
    s.dataset.mapping="pathname";s.dataset.strict="1";s.dataset.theme=theme();
    s.src="https://giscus.app/client.js";s.async=true;
    s.onerror=function(){box.textContent="Comments could not be loaded."};
    box.textContent="";box.append(target,s);
    // Follow the page's theme-toggle button.
    new MutationObserver(function(){
      var f=box.querySelector("iframe.giscus-frame");
      if(f)f.contentWindow.postMessage({giscus:{setConfig:{theme:theme()}}},"https://giscus.app");
    }).observe(root,{attributes:true,attributeFilter:["data-theme"]});
  }

  // Back from signing in to GitHub: the reader has already asked for the comments.
  if(conf.dataset.load==="auto"||new URLSearchParams(location.search).has("giscus")){load();return;}
  var b=document.createElement("button"),note=document.createElement("small");
  b.type="button";b.textContent="Show comments";b.addEventListener("click",load);
  note.textContent="Loads them from giscus.app and GitHub.";
  box.textContent="";box.append(b,note);
})();

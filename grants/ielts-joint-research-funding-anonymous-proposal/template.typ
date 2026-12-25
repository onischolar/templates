#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set document(title:meta.at("title",default:""),author:())
  set page(paper:"us-letter",margin:72pt)
  set text(font:latin-sans,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:12pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.")
  show heading.where(level:1): h=>context {
    let n=counter(heading).display("1.")
    let z=if h.body==[References] {13pt}else{14pt}
    block(width:100%,sticky:true,above:12pt,below:12pt,[
      #pad(left:18pt,grid(columns:(18pt,1fr),gutter:0pt,align:top,
        text(size:z,weight:"bold",n),text(size:z,weight:"bold",h.body)))
    ])
  }
  show heading.where(level:2): h=>block(width:100%,above:12pt,below:12pt,sticky:true,
    pad(left:72pt,text(size:12pt,weight:"regular",h.body)))
  show heading.where(level:3): h=>block(above:12pt,below:12pt,sticky:true,
    pad(left:72pt,text(size:12pt,weight:"regular",h.body)))
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,above:12pt,below:24pt,pad(left:54pt,align(center,text(size:14pt,weight:"bold",meta.at("title",default:"")))))
  let s(k)=slots.at(k,default:[])
  let defs=(("introduction","Introduction"),("rationale","Problem statement/ Rationale"),
    ("theoretical-framework","Theoretical framework"),("literature-review","Preliminary literature review"),("research-questions","Research question(s)"))
  let structured=defs.any(p=>s(p.first())!=[])
  for (key,label) in defs {
    let v=s(key)
    if v!=[] {
      if key=="introduction"{
        let ns=if v.has("children"){v.children}else{(v,)}
        let root=ns.position(it=>it.func()==heading and it.depth==1)
        if root==none{heading(level:1,label);block(breakable:true,pad(left:72pt,v))}
        else{ns.at(root);block(breakable:true,pad(left:72pt,(ns.slice(0,root)+ns.slice(root+1)).join()))}
      }else{heading(level:1,label);block(breakable:true,pad(left:72pt,v))}
    }
  }
  if s("body")!=[] {
    if structured {
      heading(level:1,"Research design")
      block(breakable:true,pad(left:72pt,s("body")))
    } else {s("body")}
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level:1,[References])
    render-bib(s("bibliography"))
  }
}

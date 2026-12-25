#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, fallback: "") = meta.at(k, default: fallback)
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in ([],none)
  let title = m("title")
  set document(title:title,author:())
  set page(paper:"a4", margin:72pt, numbering:none, header:none, footer:none)
  set text(font:latin-sans,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:9.96pt,spacing:9.96pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(sticky:true,above:9.96pt,below:9.96pt)
  set list(indent:18pt,body-indent:13.8pt,spacing:9.96pt,tight:true)
  set table(align:left+top)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:image): f => context {
    if f.placement == none { block(above:21.96pt,below:21.96pt,f) }
    else { set place(clearance:calc.max(21.96pt,place.clearance.to-absolute())); f }
  }
  show figure.caption: c => if c.kind in (image,table) {
    block(width:100%,sticky:c.kind==table,align(left,c))
  } else { c }
  if title != "" {
    block(width:100%,below:9.96pt,sticky:true,text(size:21.96pt,weight:"bold",title))
  }
  let sec(h,k) = if has(k) { if k=="introduction"{let intro-content=s(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if not intro-titled{heading(h)};intro-content}else{heading(h); s(k)} }
  sec([Abstract:], "abstract")
  sec([Introduction:], "introduction")
  sec([Objectives of the Study:], "objectives")
  let methods = (
    ([Study Design], "body"), ([Study Settings], "study-settings"), ([Target Population], "population"),
    ([Sample Selection Criteria], "selection"), ([Sampling Technique], "sampling"),
    ([Sample Size Calculation], "sample-size"), ([Data Collection Method], "data-collection"),
    ([Statistical Analysis], "analysis"),
  )
  let items = methods.filter(p=>has(p.at(1))).map(p=>[ #strong(p.at(0)): #s(p.at(1)) ])
  if items.len()>0 { heading[Methodology:]; list(..items) }
  sec([Ethical Considerations:], "ethics")
  sec([Declaration on the Use of Generative AI and Assisted Technologies in the Writing Process], "ai-declaration")
  if has("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading[References:]
    render-bib(s("bibliography"),size:12pt,leading:9.96pt,entry-spacing:9.96pt)
  }
  sec([Appendices:], "appendices")
}

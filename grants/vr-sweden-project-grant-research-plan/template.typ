#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let field=meta.at("field",default:"natural")
  if field in (none,"") {field="natural"}
  let sv=meta.at("lang_code",default:"en")=="sv" and field in ("humanities","education")
  let tr(a,b)=if sv {a} else {b}
  let names=if not meta.is_blind {meta.authors.map(a=>a.name).filter(a=>a not in (none,""))} else {()}
  let title=if meta.title in (none,[],"") {tr([Forskningsplan],[Research plan])} else {meta.title}
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.4em,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set document(title:title,author:names)
  set page(paper:"a4",margin:25mm,numbering:"1",footer:context align(center,counter(page).display()))
  set text(font:("Arial",)+latin-sans,size:11pt,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:2.2pt,spacing:4.4pt,first-line-indent:0pt)
  set heading(numbering:none,supplement:tr([Avsnitt],[Section]))
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:6.6pt,below:2.2pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(justify:false,leading:2.2pt)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:11pt)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:2.2pt)
  block(text(size:11pt,weight:"bold",title))
  if names.len()>0 {block(names.join(", "))}
  let sections=("purpose","state-of-art","significance","preliminary","body","timeline","organisation","data-analysis","equipment","infrastructure","collaboration","independent","bibliography")
  let part(k,label,sub:false)={
    heading(level:if sub {2} else {1},label)
    if has(k) {
      set heading(offset:if sub {2} else {1},numbering:none)
      s(k)
    }
  }
  if sections.any(has) {
    part("purpose",tr([Syfte och mål],[Purpose and aims]))
    part("state-of-art",tr([Aktuell forskningsfront],[State-of-the-art]))
    part("significance",tr([Betydelse och vetenskapligt nytänkande],[Significance and scientific novelty]))
    part("preliminary",tr([Preliminära och tidigare resultat],[Preliminary and previous results]))
    heading(level:1,tr([Projektbeskrivning],[Project description]))
    part("body",tr([Teori och metod],[Theory and method]),sub:true)
    part("timeline",tr([Tidsplan och genomförande],[Time plan and implementation]),sub:true)
    part("organisation",tr([Projektorganisation],[Project organisation]),sub:true)
    if field=="medicine" {part("data-analysis",[Data analysis and statistics])}
    else if has("data-analysis") {part("data-analysis",tr([Dataanalys och statistik],[Data analysis and statistics]),sub:true)}
    if field not in ("natural","medicine") and has("independent") {part("independent",tr([Självständig forskningslinje],[Independent line of research]),sub:true)}
    part("equipment",tr([Utrustning],[Equipment]))
    part("infrastructure",tr([Behov av forskningsinfrastruktur],[Need for research infrastructure]))
    part("collaboration",tr([Internationellt och nationellt samarbete],[International and national collaboration]))
    if field in ("natural","medicine") {part("independent",[Independent line of research])}
    if has("bibliography") {
      heading(level:1,tr([Referenser],[References]))
      render-bib(s("bibliography"),size:11pt,leading:2.2pt,entry-spacing:4.4pt,hanging-indent:14pt)
    }
  }
}

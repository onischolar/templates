#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"), ("ethics","ethics-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  let m(k, fallback: "") = meta.at(k, default: fallback)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in ("", none, [], ())
  let blind = m("is_blind", fallback: false)
  let people = if blind { () } else { m("authors", fallback: ()) }
  let name(a) = {
    let en = a.at("name_en", default: "")
    if has(en) { en } else { a.at("name", default: "") }
  }
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let en = u.at("name_en", default: "")
    if has(en) { en } else { u.at("name", default: "") }
  }).filter(has).dedup()
  let affiliations = people.map(units).flatten().dedup()
  let ids(a) = units(a).map(u => str(1 + affiliations.position(x => x == u))).join(",")
  let kw-case(k) = lower(k)
  let kw = m("keywords_list", fallback: ()).filter(has).sorted(key: kw-case)
  set document(title: m("title"), author: people.map(name).filter(has), keywords: kw)
  set text(font:latin-serif, size:10pt, lang:"en", region:"US", fill:black, top-edge:1em, bottom-edge:0pt)
  set page(paper:"a4", margin:1.8cm, numbering:none, footer-descent:0pt,
    footer: align(right + top, {
      v(4.5pt)
      text(size:9pt, context counter(page).display("1"))
    }))
  set par(justify:true, leading:1.55pt, spacing:7.55pt, first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size:10pt, weight:"bold")
  show heading: set par(justify:false, leading:1.55pt)
  show heading: set block(above:7.55pt, below:1.55pt, sticky:true)
  let rule = rgb("#3a6b35")
  block(width:100%,height:65.3pt,sticky:true,breakable:false,
    inset:(top:8pt,bottom:8pt,x:6pt), fill:rgb("#edf4e9"),
    stroke:(top:2.25pt + rule,bottom:.75pt + rule),
    align(center,{
      text(size:8pt)[Available online at dergipark.org.tr]
      v(4.7pt)
      text(size:15pt,weight:"bold",fill:rule)[International Journal of Agriculture, Environment and Food Sciences]
      v(3.3pt)
      text(size:8pt)[journal homepage: #link("https://dergipark.org.tr/en/pub/jaefs")[https://dergipark.org.tr/en/pub/jaefs]]
    }))
  v(27.7pt)
  block(width:100%,sticky:true,below:8pt,
    align(left,text(size:16pt,weight:"bold",m("title"))))
  if has(people) {
    block(width:100%,sticky:true,below:5.2pt,{
      set text(size:11pt,weight:"bold")
      set par(justify:false,leading:2pt,spacing:2pt)
      people.map(a => [#name(a)#if has(ids(a)) { super(ids(a)) }]).join(", ")
    })
    for (i, a) in affiliations.enumerate() {
      block(width:100%,above:2.34pt,below:2.34pt,{
        set text(size:9pt)
        set par(justify:false,leading:2.34pt)
        [#super(str(i + 1)) #a]
      })
    }
    v(8pt)
  }
  set table(inset:(x:4pt,y:2.5pt),align:left+top,stroke:(_,y)=>(top:if y==0 {1pt}else{none},bottom:if y==0 {.75pt}else{none}))
  show table: t => layout(size => {
    set align(left)
    let tw=measure(t,width:size.width).width
    block(width:auto,breakable:true,below:0pt,t)
    if not t.children.any(c=>c.func() in (table.footer,table.hline)) {block(width:tw,height:1pt,above:0pt,below:0pt,fill:black)}
  })
  show table.cell: set text(size:9.5pt,top-edge:9.5pt,bottom-edge:0pt)
  show table.cell: set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:table):g=>{
    let t=if g.body.func()==table{g.body}else if g.body.func()==[].func(){g.body.children.find(x=>x.func()==table)}else{none}
    if t!=none and t.children.len()<=1+t.columns.len()*3{g}else{
      block(width:100%,breakable:true,{
        if g.caption!=none{block(sticky:true,above:0pt,below:g.gap,g.caption)}
        show block:set block(breakable:true)
        g.body
      })
    }
  }
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:image): f=>context {
    let gap=text.size+par.leading
    if f.placement==none {block(above:gap,below:gap,f)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
  }
  show figure.caption: c=>if c.kind in (table,image) {
    block(width:100%,sticky:c.kind==table,{
      set par(justify:false,first-line-indent:0pt,leading:1.55pt)
      context {
        if c.numbering == none { align(left,c.body) }
        else { align(left,[#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body]) }
      }
    })
  } else {c}
  heading[ABSTRACT]
  s("abstract")
  if has(kw) {
    block(width:100%, above:5pt, {
      set par(justify:false)
      [#text(weight:"bold",style:"italic")[Keywords:] #kw.join("; ")]
    })
  }
  let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[INTRODUCTION]};intro-content
  heading[MATERIALS AND METHODS]
  s("methodology")
  for (label, k) in (
    ([Study area and experimental material],"study-area"),
    ([Experimental design],"experimental-design"),
    ([Data collection and statistical analysis],"data-analysis"),
  ) {
    if has(s(k)) { heading(level:2,label);s(k) }
  }
  heading[RESULTS AND DISCUSSION]
  s("body")
  {
    let section-content = s("conclusion")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[CONCLUSION] }; section-content
  }
  heading[DECLARATIONS]
  for (label,k,mandatory,private) in (
    ([Funding],"funding",true,true),
    ([Conflict of interest],"competing-interests",true,true),
    ([Ethics approval and consent],"ethics",true,false),
    ([Research involving plants],"plant-statement",false,false),
    ([Author contributions],"author-contributions",true,true),
    ([Data availability],"data-availability",false,false),
    ([Use of generative artificial intelligence],"ai-disclosure",true,false),
    ([Thesis declaration],"thesis-declaration",false,true),
    ([Acknowledgments],"acknowledgements",false,true),
  ) {
    if (not blind or not private) and (mandatory or has(s(k))) {
      heading(level:2,label)
      s(k)
    }
  }
  heading[REFERENCES]
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    set par(justify:false)
    render-bib(s("bibliography"),size:10pt,leading:1.55pt,entry-spacing:4.55pt,hanging-indent:1.27cm)
  }
}

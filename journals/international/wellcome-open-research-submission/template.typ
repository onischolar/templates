#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("consent","consent-blind"), ("data-availability","data-availability-blind"), ("ethics","ethics-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let author-name(a)={let en=a.at("name_en",default:"");if en in ("",none){a.name}else{en}}
  let unit-name(i) = {let en=i.at("name_en",default:""); if en=="" or en==none {i.name}else{en}}
  let units = authors.map(a => a.affiliation_list.map(unit-name)).flatten().filter(s => s != "").dedup()
  set document(title: meta.title, author: authors.map(author-name))
  let teal = rgb("#009bb2")
  set page(paper:"a4",margin:(left:46pt,right:46pt,top:62pt,bottom:45pt),numbering:none,
    header-ascent:26.2pt, header: align(right,text(font:latin-sans,size:10pt,fill:teal,"https://wellcomeopenresearch.org | editorial@wellcomeopenresearch.org")),
    footer-descent:5pt,footer: context align(right,text(font:latin-sans,size:9pt,[Page #strong(counter(page).display("1")) of #strong(str(counter(page).final().first()))])))
  set text(font: latin-serif, size:9.5pt, top-edge:0.8em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:4.3pt,spacing:16.2pt)
  set heading(numbering:none)
  show heading: set text(font:latin-sans,size:10.5pt,weight:"bold",fill:teal)
  show heading.where(level:2): set text(fill:black)
  show heading.where(level:3): set text(fill:black,style:"italic")
  show heading.where(level:4): set text(fill:black,style:"italic")
  show heading: set block(above:17pt,below:7.7pt,sticky:true)
  show heading.where(level:2): set block(above:17pt,below:4.4pt,sticky:true)
  show heading.where(level:3): set block(above:17pt,below:4.4pt,sticky:true)
  show heading.where(level:4): set block(above:17pt,below:4.4pt,sticky:true)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target,it.element.body)
  } else { it }
  set figure(numbering:"1",gap:8pt)
  set figure.caption(separator:[. ],position:bottom)
  show figure.where(kind:table): f => {
    set figure.caption(position:bottom)
    let nodes=if f.body.func()==[].func(){f.body.children}else{(f.body,)}
    let j=nodes.position(c=>c.func()==table)
    if f.placement==none and f.caption!=none and j!=none and not nodes.at(j).children.any(c=>c.func()==table.footer) and nodes.at(j).children.any(c=>c.func()==table.header) {
      let t=nodes.at(j)
      let fields=t.fields()
      let cells=fields.remove("children")
      let n=cells.find(c=>c.func()==table.header).children.len()
      show block:set block(breakable:true)
      show table:it=>it
      block(width:100%,breakable:true,{
        set align(left)
        for (i,node) in nodes.enumerate() {
          if i==j {
            let last-row=if cells.len()>=n and cells.slice(cells.len()-n).all(c=>c.func()!=table.header and c.func()!=table.hline and c.func()!=table.vline){cells.slice(cells.len()-n)}else{()}
            let rows=cells.slice(0,cells.len()-last-row.len())
            table(..fields,..rows,table.footer(repeat:false,..last-row,table.cell(colspan:n,stroke:(top:.5pt+rgb("#bbbbbb"),bottom:none,left:none,right:none),fill:none,inset:(top:f.gap,left:0pt,right:0pt,bottom:5pt),align:left+top,f.caption)))
          }else{node}
        }
      })
    }else{
      show block:set block(breakable:true)
      block(width:100%,breakable:true,f)
    }
  }
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure: set block(above:11.9pt,below:11.9pt)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left, {
    if it.numbering != none { [#strong[#it.supplement #it.counter.display(it.numbering).] #it.body] } else {it.body}
  }))
  set table(align:left + top,inset:(x:5pt,y:2.3pt),stroke:0.5pt+rgb("#bbbbbb"),fill:(_,y)=>if calc.rem(y,2)==1 {rgb("#f1f1f1")}else{none})
  show table.cell: set par(first-line-indent:0pt,justify:false,leading:4.3pt,spacing:4.3pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:11.9pt,below:11.9pt)
  show footnote.entry: it=>block(breakable:true,inset:(bottom:12pt),it)
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote.entry(clearance:11.9pt,gap:4.3pt)
  v(33.2pt)
  block(width:100%,below:17pt,text(font:latin-sans,size:17.5pt,weight:"bold",fill:teal,meta.title))
  if authors.len()>0 {
    block(width:100%,below:16.2pt,{
      for (i,a) in authors.enumerate() {
        if i>0 [, ]
        author-name(a)
        let ns=a.affiliation_list.map(x=>units.position(u=>u==unit-name(x))).filter(x=>x!=none).map(n=>str(n+1)).dedup()
        if ns.len()>0 {super(ns.join(","))}
      }
    })
    for (i,u) in units.enumerate() {
      block(width:100%,above:0pt,below:4.3pt,[#super(str(i+1)) #u])
    }
    let choices=(meta.at("corresponding_index",default:none),meta.at("co_corresponding_index",default:none)).filter(n=>n!=none and n>=1 and n<=authors.len()).map(n=>int(n)-1).dedup()
    let emails=authors.enumerate().filter(((i,a))=>a.at("email",default:none) not in (none,"")).map(((i,a))=>i)
    if choices.len()==0 and emails.len()==1 {choices=emails}
    for (i,a) in authors.enumerate() {
      let mail=a.at("email",default:none)
      if mail not in (none,"") and i not in choices { [#author-name(a): #mail];parbreak() }
    }
    for i in choices {
      let a=authors.at(i)
      let mail=a.at("email",default:none)
      [*Corresponding author:* #author-name(a)#if mail not in (none,"") { [ (#mail)] }]
      parbreak()
    }
  }
  if "abstract" in slots {heading[Abstract];slots.abstract}
  if meta.at("keywords",default:"")!="" {heading[Keywords];meta.keywords;parbreak()}
  slots.at("body",default:[])
  if "ethics" in slots {heading[Ethical considerations];slots.ethics}
  if "consent" in slots {heading[Consent];slots.consent}
  if ("data-availability" in slots or "source-data" in slots or "underlying-data" in slots or "extended-data" in slots or "software-availability" in slots) {
    heading[Data and software availability]
    if "data-availability" in slots {slots.at("data-availability")}
    if "source-data" in slots {heading(level:2)[Source data];slots.at("source-data")}
    if "underlying-data" in slots {heading(level:2)[Underlying data];slots.at("underlying-data")}
    if "extended-data" in slots {heading(level:2)[Extended data];slots.at("extended-data")}
    if "software-availability" in slots {heading(level:2)[Software availability];slots.at("software-availability")}
  }
  if "competing-interests" in slots and not meta.is_blind {heading[Competing interests];slots.at("competing-interests")}
  if "funding" in slots and not meta.is_blind {heading[Grant information];slots.funding}
  if "acknowledgements" in slots and not meta.is_blind {heading[Acknowledgements];slots.acknowledgements}
  if slots.at("bibliography",default:[]) not in ([],none,"") or slots.at("bib_entries",default:()).len()>0 {
    heading[References]
    render-bib(slots.at("bibliography",default:[]),size:9.5pt,hanging-indent:1.5em,leading:4.3pt,entry-spacing:16.2pt)
  }
  if "appendix" in slots {heading[Appendix];slots.appendix}
}

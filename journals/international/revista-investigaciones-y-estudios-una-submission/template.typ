#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let m(k, default: "") = { let x = meta.at(k, default: default); if x == none { default } else { x } }
  let s(k) = slots.at(k, default: none)
  let blind = m("is_blind", default: false)
  let people = if blind { () } else { m("authors", default: ()) }
  let orgs = people.map(a => a.at("affiliation_list", default: ())).flatten().map(a => a.at("name", default: "")).filter(has).dedup()
  let face = ("Times New Roman",) + latin-serif
  let row(body, size:12pt, gap:6pt, weight:"regular", style:"normal", lead:3pt, hold:false, justify:false) = block(width:100%, below:gap, sticky:hold, {
    set text(size:size, weight:weight, style:style)
    set par(first-line-indent:0pt, leading:lead, spacing:lead, justify:justify)
    body
  })
  set document(title:m("title"),author:people.map(a=>a.at("name", default:"")))
  set page(paper:"a4", margin:(left:20mm,right:15mm,top:15mm,bottom:15mm),
    header:context {
      if counter(page).get().first()>1 {
        set text(font:face, size:9pt, style:"italic")
        grid(columns:(1fr,1fr),
          if people.len()>0 { [#people.first().at("name", default:"") #if people.len()>1 [et al.]] },
          align(right,m("short_title")))
        line(length:100%,stroke:.45pt)
      }
    },
    footer:context {
      if counter(page).get().first()>1 {
        line(length:100%,stroke:.45pt)
        text(size:9pt, [Rev. Invest. y Est. – UNA #h(1fr) #counter(page).display("1")])
      }
    })
  set text(font:face,size:12pt,lang:"es",region:"PY",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:14.2pt,all:true),leading:6pt,spacing:6pt,justify:true)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:9pt)
  show table.cell:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  if has(m("knowledge_area")) {row(align(right,m("knowledge_area")),size:12pt,gap:3pt)}
  if has(m("knowledge_area")) {line(length:100%,stroke:.45pt)}
  row(m("title"),size:20pt,weight:"bold",gap:12pt,lead:4pt,hold:true)
  if has(m("title_en")) {row(text(lang:"en",m("title_en")),size:16pt,gap:12pt,lead:4pt,hold:true)}
  if people.len()>0 {
    let authors = people.map(a=>{
      let names=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u in orgs).dedup()
      [#a.at("name",default:"")#if names.len()>0 {super(names.map(n=>str(orgs.position(x=>x==n)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]
    })
    row(authors.join([, ]),size:14pt,weight:"bold",gap:12pt,hold:true)
    for (i,org) in orgs.enumerate() {row([#super(str(i+1))#org],size:10pt,style:"italic",lead:2pt,gap:0pt)}
    for a in people {
      let details=(a.at("email",default:""),a.at("orcid",default:"")).filter(has)
      if details.len()>0 {row([#a.at("name",default:"") – #details.join(" · ")],size:10pt,style:"italic",gap:0pt,lead:2pt)}
    }
    if people.any(a=>a.at("corresponding",default:false)) {row([\*Autor de correspondencia],size:10pt,style:"italic",gap:2pt)}
    if orgs.len()>0 {line(length:100%,stroke:.45pt)}
  }
  if has(s("abstract")) {row([#strong[Resumen.] #s("abstract")],gap:6pt,justify:true)}
  let kw=m("keywords_list",default:())
  if kw.len()>0 {row([#emph[Palabras clave:] #kw.join(", ")],gap:12pt)}
  if has(s("abstract-en")) {row(text(lang:"en",[#strong[Abstract.] #s("abstract-en")]),gap:6pt,justify:true)}
  let kwe=m("keywords_en_list",default:())
  if kwe.len()>0 {row(text(lang:"en",[#emph[Keywords:] #kwe.join(", ")]),gap:12pt)}
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:set text(font:face,weight:"bold",size:14pt)
  show heading.where(level:1):set text(size:16pt)
  set figure(numbering:"1")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla],gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set text(size:12pt)
  show figure.caption:c=>context [#if c.numbering != none {strong[#c.supplement #c.counter.display(c.numbering). ]}#c.body]
  show figure:set block(above:8pt,below:8pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    p.words
    if p.kind == table {
      block(width:100%,sticky:true,below:7pt,align(left,p.captions))
      align(left,p.body)
    } else {
      align(center,p.body)
      block(width:100%,above:5pt,align(left,p.captions))
    }
    if p.note != none {block(width:100%,above:3pt,align(left,p.note))}
    p.footnotes
  })
  if has(s("body")) {s("body")}
  if not blind and has(m("conflict")) {row([#strong[Conflicto de intereses:] #m("conflict")],gap:12pt,justify:true)}
  if not blind and has(s("acknowledgements")) {heading[Agradecimientos];s("acknowledgements")}
  let independent-title(title)={
    show heading.where(level:1):set text(size:14pt)
    heading(level:1,title)
  }
  if not blind and has(s("author-contributions")) {independent-title([Contribución de los autores]);s("author-contributions")}
  if not blind and has(m("funding")) {row([#strong[Fuente de Financiamiento:] #m("funding")],size:14pt,gap:12pt,justify:true)}
  else if not blind and has(s("funding")) {row([#strong[Fuente de Financiamiento:] #s("funding")],size:14pt,gap:12pt,justify:true)}
  if has(m("data_availability")) {row([#strong[Disponibilidad de datos:] #m("data_availability")],size:14pt,gap:12pt,justify:true)}
  if has(s("bibliography")) {
    heading[Referencias Bibliográficas]
    render-bib(s("bibliography"),size:12pt,leading:6pt,hanging-indent:24pt,entry-spacing:6pt)
  }
  if has(s("appendix")) {heading[Anexo];s("appendix")}
}

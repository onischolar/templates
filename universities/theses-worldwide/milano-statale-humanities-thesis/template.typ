#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k, default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).join(", ")} else {""}
  let degree = g("degree",d:"magistrale")
  let phd = degree=="dottorato"
  let master = degree=="magistrale"
  let pitch = if g("line_spacing",d:"onehalf")=="double"{27.6pt}else{20.7pt}
  let lead = pitch - 12pt
  let family = latin-serif
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:family,lang:"it",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:30mm,numbering:none)
  set par(first-line-indent:5mm,justify:true,leading:lead,spacing:lead)
  let c(x,sz:12pt,weight:"regular") = block(width:100%,align(center,text(size:sz,weight:weight,x)))
  let cover-logo() = if has(s("cover-logo")) {
    show figure: set figure(outlined:false,numbering:none)
    show figure: f=>f.body
    show image: set image(width:28mm)
    align(center,s("cover-logo"))
  }
  {
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    v(12pt)
    cover-logo()
    c([UNIVERSITÀ DEGLI STUDI DI MILANO],sz:16pt,weight:"bold")
    if phd {
      v(18pt)
      c([CORSO DI DOTTORATO],sz:13pt,weight:"bold")
      c(g("programme"))
      if has(g("cycle")) {c([#g("cycle") ciclo],weight:"bold")}
      c([Scienze umanistiche])
      if has(g("department")) {
        v(12pt)
        c([DIPARTIMENTO DI AFFERENZA DEL DOTTORANDO],sz:12pt,weight:"bold")
        c(emph(g("department")))
      }
      v(.6fr)
      c([TESI DI DOTTORATO DI RICERCA],sz:14pt,weight:"bold")
      v(8pt)
      c(meta.title,sz:18pt,weight:"bold")
      if has(g("subtitle")) {c(g("subtitle"),sz:14pt)}
      if has(g("sector")) {v(8pt);c([Settore scientifico disciplinare]);c(g("sector"))}
      v(.6fr)
      if named {
        grid(columns:(48mm,1fr),column-gutter:6mm,row-gutter:8pt,align:left+top,
          ..if has(names) or has(g("student_id")) or has(g("orcid")){([*DOTTORANDO/A:*],{
            names
            if has(g("student_id")){if has(names){linebreak()};[Matr. #g("student_id")]}
            if has(g("orcid")){linebreak();[ORCID n. #g("orcid")]}
          })}else{()},
          ..if has(g("supervisor")){([*TUTOR*],g("supervisor"))}else{()},
          ..if has(g("co_supervisor")){([*CO-TUTOR*],g("co_supervisor"))}else{()},
          ..if has(g("coordinator")){([*COORDINATORE DEL CORSO DI DOTTORATO*],g("coordinator"))}else{()},
        )
      }
      v(.65fr)
      if has(g("academic_year")){c([A.A. #g("academic_year")],weight:"bold")}
    } else {
      c([FACOLTÀ DI STUDI UMANISTICI],sz:14pt)
      c([Corso di Laurea #if master{[Magistrale]}else{[Triennale]} in #g("programme")],sz:12pt)
      v(1fr)
      c(meta.title,sz:18pt,weight:"bold")
      if has(g("subtitle")) {c(g("subtitle"),sz:16pt,weight:"bold")}
      v(1.1fr)
      if named {
        grid(columns:(1fr,1fr),gutter:26pt,align:left+top,
          {
            if has(g("supervisor")){[Relatore: #g("supervisor")]}
            if has(g("co_supervisor")){linebreak();[Correlatore: #g("co_supervisor")]}
          },
          {
            v(32pt)
            if has(names) or has(g("student_id")){
              align(right,{
                if master{[Tesi di laurea di:]}else{[Elaborato finale di:]}
                if has(names){linebreak();names}
                if has(g("student_id")){linebreak();[Matr. #g("student_id")]}
              })
            }
          })
      }
      v(1.4fr)
      if has(g("academic_year")){c([Anno Accademico #g("academic_year")])}
    }
    v(20pt)
  }
  pagebreak(weak:true)
  set page(numbering:"1",number-align:center+bottom,footer-descent:1em)
  counter(page).update(1)
  let app=state("milano-appendix",false)
  let chapter() = calc.max(1,counter(heading).get().at(0,default:1))
  let prefix() = if app.get(){numbering("A",chapter())}else{chapter()}
  let heads(..n) = numbering("1.1.",..n.pos())
  set heading(numbering:heads)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(sticky:true,above:pitch,below:lead)
  show heading.where(level:1): h=>{
    if h.numbering!=none{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    h
  }
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure(supplement:[Tab.],numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  show figure.caption:set block(sticky:true)
  set math.equation(numbering:n=>[(#prefix().#n)],supplement:[Equazione],number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let section(t,content,listed:false,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if content.has("children"){content.children}else{(content,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      content
    }
  }
  if named and has(s("dedication")) {s("dedication");pagebreak(weak:true)}
  if has(s("abstract")) {
    section([Riassunto],{
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[*Parole chiave:* #meta.keywords_list.join("; ")]}
    })
  }
  if has(s("abstract-en")){
    section([Abstract],{
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[*Keywords:* #meta.keywords_en_list.join("; ")]}
    })
  }
  context if query(heading.where(outlined:true)).len()>0 {
    section([Indice],outline(title:none,depth:4,indent:auto))
  }
  if named and has(s("acknowledgements")){section([Ringraziamenti],s("acknowledgements"),listed:true)}
  if has(s("introduction")){section([Introduzione],s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("appendix")){
    pagebreak(weak:true)
    app.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Appendice]}
    a
  }
  if has(s("bibliography")){
    section([Bibliografia],render-bib(s("bibliography"),size:12pt,leading:4pt),listed:true)
  }
  if named and has(s("ai-declaration")){section([Dichiarazione sull'uso dell'intelligenza artificiale],s("ai-declaration"),listed:false)}
}

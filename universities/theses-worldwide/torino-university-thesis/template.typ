#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default:d)
  let s(k) = slots.at(k, default:none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let author = if named {meta.authors.map(a=>a.name).join(", ")} else {""}
  let degree = g("degree", d:"magistrale")
  let phd = degree=="dottorato"
  let pitch = if g("spacing",d:"onehalf")=="double"{27.6pt}else{20.7pt}
  let lead = pitch - 12pt
  set document(title:meta.title, author:if named {meta.authors.map(a=>a.name)} else {()})
  set text(font:latin-serif,lang:"it",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(justify:true,first-line-indent:5mm,leading:lead,spacing:lead)
  let centerline(content,sz:12pt,weight:"regular")=block(width:100%,align(center,text(size:sz,weight:weight,content)))
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    if phd {
      let field(label,value) = if has(value){grid(columns:(48mm,1fr),gutter:5mm,align:left+top,[*#label*],value)}
      centerline([UNIVERSITÀ DEGLI STUDI DI TORINO],sz:16pt,weight:"bold")
      if has(g("department")) {v(16pt);field("DIPARTIMENTO DI:",g("department"))}
      v(24pt)
      centerline([DOTTORATO DI RICERCA IN],weight:"bold")
      centerline(g("programme"),sz:14pt)
      field("CICLO:",g("cycle"))
      v(.8fr)
      centerline([TITOLO DELLA TESI:],weight:"bold")
      centerline(meta.title,sz:18pt,weight:"bold")
      v(1fr)
      if named {
        field("TESI PRESENTATA DA:",author)
        field("TUTORS:",g("supervisor"))
        field("CO-TUTOR:",g("co_supervisor"))
        field("COORDINATORE DEL DOTTORATO:",g("coordinator"))
      }
      field("ANNI ACCADEMICI:",g("academic_year"))
      field("SETTORE SCIENTIFICO-DISCIPLINARE DI AFFERENZA:",g("sector"))
      v(.45fr)
    } else {
      v(10pt)
      if has(s("cover-logo")){
        show figure:set figure(outlined:false,numbering:none)
        show figure: it=>it.body
        align(center,s("cover-logo"))
      }
      v(.4fr)
      centerline([Università degli Studi di Torino],sz:16pt,weight:"bold")
      centerline([Corso di Laurea #g("programme")],sz:13pt)
      v(1fr)
      centerline(meta.title,sz:18pt,weight:"bold")
      centerline([Tesi di Laurea],sz:14pt)
      v(.8fr)
      if named {
        grid(columns:(1fr,1fr),gutter:22pt,align:left+top,
          {
            if has(g("supervisor")){[Relatore/Relatrice];linebreak();g("supervisor")}
            if has(g("co_supervisor")){v(12pt);[Correlatore/Correlatrice];linebreak();g("co_supervisor")}
          },
          {
            v(52pt)
            if has(author) or has(g("student_id")){
              [Candidato/a]
              if has(author){linebreak();author}
              if has(g("student_id")){linebreak();[Matricola #g("student_id")]}
            }
          })
      }
      v(.75fr)
      if has(g("academic_year")){centerline([Anno Accademico #g("academic_year")])}
      v(25pt)
    }
  }
  pagebreak(weak:true)
  set page(numbering:"1",number-align:center+bottom,footer-descent:1em)
  counter(page).update(1)
  let is-app=state("torino-app",false)
  let prefix()={
    let n=calc.max(1,counter(heading).get().at(0,default:1))
    if is-app.get(){numbering("A",n)}else{n}
  }
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1): h=>{
    if h.numbering!=none{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    h
  }
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:image):set figure(supplement:[Figura],numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure(supplement:[Tabella],numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  set math.equation(numbering:n=>[(#prefix().#n)],supplement:[Equazione],number-align:right)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  let section(t,c,listed:false,owned-heading:false) = {
    pagebreak(weak:true)
    let slot-nodes=if c.has("children"){c.children}else{(c,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      c
    }
  }
  context if query(heading.where(outlined:true)).len()>0{section([Indice],outline(title:none,depth:4))}
  if named and has(s("dedication")){pagebreak(weak:true);s("dedication")}
  if has(s("abstract")){section([Riassunto],s("abstract"))}
  if has(s("abstract-en")){section([Abstract],s("abstract-en"))}
  if g("figure_list",d:"no")=="yes"{
    context if query(figure.where(kind:image,outlined:true)).len()>0{section([Indice delle figure],outline(title:none,target:figure.where(kind:image)),listed:true)}
    context if query(figure.where(kind:table,outlined:true)).len()>0{section([Indice delle tabelle],outline(title:none,target:figure.where(kind:table)),listed:true)}
  }
  if named and has(s("acknowledgements")){section([Ringraziamenti],s("acknowledgements"),listed:true)}
  if has(s("introduction")){section([Introduzione],s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("appendix")){
    pagebreak(weak:true)
    is-app.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Appendice]}
    a
  }
  if has(s("bibliography")){section([Bibliografia],render-bib(s("bibliography"),size:12pt,leading:4pt),listed:true)}
}

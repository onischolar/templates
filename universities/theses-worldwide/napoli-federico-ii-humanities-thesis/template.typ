#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default:"")
  let s(k) = slots.at(k, default:none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a=>a.name).join(", ") } else { "" }
  let degree = g("degree")
  let doctoral = degree=="dottorato"
  let master = degree=="magistrale"
  let pitch = if g("line_spacing")=="double" {27.6pt} else {20.7pt}
  let lead = pitch - 12pt
  let serif = latin-serif
  set document(title:meta.title, author:if named {meta.authors.map(a=>a.name)}else{()})
  set text(font:serif,size:12pt,lang:"it",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:8pt,justify:true,leading:lead,spacing:lead)
  {
    set page(paper:"a4",margin:(x:if doctoral{35mm}else{20mm},y:20mm),numbering:none)
    set par(justify:false,leading:5pt,spacing:5pt,first-line-indent:0pt)
    let centerline(c,sz:16pt,weight:"regular") = block(width:100%,align(center,text(size:sz,weight:weight,c)))
    let field(label,value)=if has(value){
      text(size:14pt)[#label#linebreak()#value]
    }
    if doctoral {
      v(18pt)
      centerline([#smallcaps[Università degli Studi di Napoli]#linebreak()FEDERICO II],weight:"bold")
      v(.5fr)
      centerline([Dipartimento di studi umanistici],weight:"bold")
      centerline([Dottorato di ricerca in #emph(g("programme"))],weight:"bold")
      if has(g("cycle")){centerline([#g("cycle") ciclo],weight:"bold")}
      if has(g("curriculum")){centerline([Curriculum – #g("curriculum")],weight:"bold")}
      v(.3fr)
      block(width:100%,text(size:16pt,weight:"bold",style:"italic",meta.title))
      if named {
        v(.3fr)
        grid(columns:(1fr,.75fr),gutter:24pt,align:left+top,
          {
            field("Coordinatore",g("coordinator"))
            if has(g("supervisor")){v(10pt);field("Tutor",g("supervisor"))}
            if has(g("co_supervisor")){v(10pt);field("Co-tutor",g("co_supervisor"))}
          },
          field("Candidato/a",names)
        )
      }
      v(.4fr)
      if has(g("academic_year")){centerline([ANNO ACCADEMICO #g("academic_year")],sz:14pt)}
      v(105pt)
    } else {
      v(20pt)
      centerline(smallcaps[Università degli Studi di Napoli Federico II],sz:18pt,weight:"bold")
      v(.9fr)
      centerline([DIPARTIMENTO DI STUDI UMANISTICI],sz:18pt)
      centerline([#if master { [Corso di laurea magistrale in] } else { [Corso di laurea triennale in] } #g("programme")])
      v(.5fr)
      centerline(if master{[Tesi di laurea in]}else{[Elaborato finale in]})
      if has(g("subject")){centerline(g("subject"),weight:"bold")}
      v(.8fr)
      centerline(text(style:"italic",upper(meta.title)),sz:20pt,weight:"bold")
      if has(g("subtitle")){centerline(g("subtitle"))}
      v(.7fr)
      if named {
        grid(columns:(1fr,.75fr),gutter:26pt,align:left+top,
          {
            if has(g("supervisor")){strong(field(if master{"Relatore:"}else{"Tutor:"},g("supervisor")))}
            if master and has(g("co_supervisor")){v(10pt);strong(field("Correlatore:",g("co_supervisor")))}
            if g("signature_line")==true {v(8pt);line(length:70%,stroke:.5pt)}
          },
          {
            if has(names){strong(field("Candidato/a:",names))}
            if has(g("student_id")){ if has(names){linebreak()}; text(size:14pt,weight:"bold")[matr. #g("student_id")]}
          }
        )
      }
      v(.5fr)
      if has(g("academic_year")){centerline([Anno Accademico #g("academic_year")],weight:"bold")}
      v(20pt)
    }
  }
  pagebreak(weak:true)
  set page(paper:"a4",
    margin:if doctoral{(left:35mm,right:28mm,top:30mm,bottom:28mm)}else{25mm},
    numbering:"1",number-align:right+bottom,footer-descent:1em)
  counter(page).update(1)
  let ap = state("federico-appendix",false)
  let prefix() = if ap.get(){numbering("A",calc.max(1,counter(heading).get().at(0,default:1)))}else{calc.max(1,counter(heading).get().at(0,default:1))}
  let hnumber(..ns) = {
    let a=ns.pos()
    if a.len()==1 {
      if doctoral{[Capitolo #a.first() —]}
      else{[CAPITOLO #numbering("I",a.first()).]}
    }else{numbering("1.1.",..a)}
  }
  set heading(numbering:hnumber)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt,weight:if doctoral{"bold"}else{"regular"},style:if doctoral{"normal"}else{"italic"})
  show heading.where(level:2):set text(style:"italic")
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(above:pitch,below:lead,sticky:true)
  show heading.where(level:1): h=>{
    if h.numbering!=none{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      if not doctoral{counter(footnote).update(0)}
    }
    if doctoral or h.numbering==none or ap.get(){h}else{upper(h)}
  }
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:image):set figure(supplement:[Figura],numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure(supplement:[Tabella],numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  set math.equation(numbering:n=>[(#prefix().#n)],supplement:[Equazione],number-align:right)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:true,leading:3pt,spacing:3pt)
  show quote.where(block:true):set par(leading:2pt,first-line-indent:0pt)
  let section(t,c,listed:false,owned-heading:false)={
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
  let toc() = context if query(heading.where(outlined:true)).len() > 0 {
    section(if doctoral{[INDICE GENERALE]}else{[INDICE]},outline(title:none,indent:1.4em))
  }
  if doctoral {
    set page(numbering:none)
    toc()
    if named and has(s("dedication")){pagebreak(weak:true); s("dedication")}
    pagebreak(weak:true)
    set page(numbering:"i")
    counter(page).update(1)
    if named and has(s("acknowledgements")){section([Ringraziamenti],s("acknowledgements"),listed:true)}
    if has(s("abstract")){section([Riassunto],s("abstract"))}
    if has(s("abstract-en")){section([Abstract],s("abstract-en"))}
    if has(s("introduction")){section([Introduzione],s("introduction"),listed:true,owned-heading:true)}
    pagebreak(weak:true)
    set page(numbering:"1")
    counter(page).update(1)
  } else {
    if named and has(s("dedication")){section([DEDICA],s("dedication"))}
    if has(s("abstract")){section([PRESENTAZIONE],s("abstract"))}
    if has(s("abstract-en")){section([ABSTRACT],s("abstract-en"))}
    if named and has(s("acknowledgements")){section([RINGRAZIAMENTI],s("acknowledgements"))}
    if has(s("introduction")){section([INTRODUZIONE],s("introduction"),listed:true,owned-heading:true)}
  }
  s("body")
  if has(s("appendix")){
    pagebreak(weak:true)
    ap.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendice])
    let a=s("appendix")
    let ch=if a.has("children"){a.children}else{(a,)}
    if not ch.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){
      heading(level:1)[APPENDICE]
    }
    a
  }
  if has(s("bibliography")){
    section([BIBLIOGRAFIA],render-bib(s("bibliography"),size:12pt,leading:4pt),listed:true)
  }
  if not doctoral{toc()}
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let author=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=g("degree",d:"magistrale")
  let phd=degree=="dottorato"
  let dept=g("department",d:"Dipartimento di Economia e Management")
  let lead=8.7pt
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"it",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(justify:true,first-line-indent:0pt,leading:lead,spacing:lead)
  let centerline(c,sz:12pt,weight:"regular")=block(width:100%,align(center,text(size:sz,weight:weight,c)))
  if g("cover",d:"yes")=="yes"{
    set par(justify:false)
    let logo=s("cover-logo")
    if named and has(logo){
      align(center,{
        show figure:set figure(outlined:false,numbering:none)
        show figure: it=>it.body
        logo
      })
    }
    centerline([UNIVERSITÀ DI PISA],sz:14pt)
    if phd and has(g("partners")){centerline(g("partners"))}
    v(10pt)
    centerline(dept,sz:14pt)
    v(.4fr)
    centerline(if phd{[Dottorato di ricerca in]}else if degree=="laurea"{[Corso di Laurea in]}else{[Corso di Laurea Magistrale in]})
    if has(g("programme")){centerline(g("programme"),sz:14pt)}
    if phd and has(g("cycle")){centerline([#g("cycle") ciclo])}
    v(.5fr)
    centerline(if phd{[TESI DI DOTTORATO]}else if degree=="laurea"{[Elaborato per la prova finale]}else{[Tesi di laurea magistrale]})
    if phd and has(g("sector")){centerline([Settore scientifico-disciplinare: #g("sector")],sz:11pt)}
    v(.4fr)
    centerline(meta.title,sz:14pt,weight:if phd{"bold"}else{"regular"})
    if has(g("subtitle")){centerline(emph(g("subtitle")))}
    if has(g("title_en")){centerline(g("title_en"),sz:11pt)}
    v(1fr)
    if named{
      grid(columns:(1fr,1fr),gutter:18pt,align:if phd{left+top}else{center+top},
        {
          if has(g("supervisor")){[Relatore];linebreak();g("supervisor")}
          if has(g("co_supervisor")){v(8pt);[Correlatore];linebreak();g("co_supervisor")}
          if phd and has(g("coordinator")){v(8pt);[Coordinatore];linebreak();g("coordinator")}
        },
        {if has(author){[Candidato/a];linebreak();author}})
    }
    v(.5fr)
    if has(g("academic_year")){centerline([Anno Accademico #g("academic_year")])}
    v(12pt)
    pagebreak(weak:true)
  }
  set page(numbering:"1",number-align:center+bottom,footer-descent:1em)
  let is-app=state("pisa-app",false)
  let prefix()={
    let n=calc.max(1,counter(heading).get().at(0,default:1))
    if is-app.get(){numbering("A",n)}else{n}
  }
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:18pt)
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:lead+6pt,below:lead)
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
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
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
  if has(s("abstract")){section([Riassunto],s("abstract"))}
  if has(s("abstract-en")){section([Abstract],s("abstract-en"))}
  if has(s("preface")){section([Prefazione],s("preface"))}
  context if query(heading.where(outlined:true)).len()>0{section([Indice],outline(title:none,depth:4))}
  if g("figure_list",d:"no")=="yes"{
    context if query(figure.where(kind:image,outlined:true)).len()>0{section([Indice delle figure],outline(title:none,target:figure.where(kind:image)),listed:true)}
    context if query(figure.where(kind:table,outlined:true)).len()>0{section([Indice delle tabelle],outline(title:none,target:figure.where(kind:table)),listed:true)}
  }
  let prose(c) = {
    set par(first-line-indent: (amount: 12pt, all: true))
    c
  }
  if has(s("introduction")){section([Introduzione],prose(s("introduction")),listed:true,owned-heading:true)}
  prose(s("body"))
  if has(s("conclusion")){section([Conclusioni],prose(s("conclusion")),listed:true)}
  if has(s("bibliography")){section([Bibliografia],render-bib(s("bibliography"),size:12pt,leading:4pt),listed:true)}
  if has(s("appendix")){
    pagebreak(weak:true)
    is-app.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Appendice]}
    prose(a)
  }
  if has(s("analytic-index")){section([Indice analitico],s("analytic-index"),listed:true)}
  if named and has(s("acknowledgements")){section([Ringraziamenti],s("acknowledgements"),listed:true)}
}

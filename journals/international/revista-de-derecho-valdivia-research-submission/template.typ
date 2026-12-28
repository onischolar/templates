#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"es",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:(..n)=>numbering("I.1.a)",..n.pos()))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(weight:"regular",size:12pt)
  show heading:set block(width:100%,above:17pt,below:8.7pt,sticky:true)
  show heading.where(level:1):h=>context block(width:100%,align(center,smallcaps([#counter(heading).display("I.") #h.body])))
  show heading.where(level:2):h=>context block(width:100%,[#numbering("1.",counter(heading).get().at(1,default:1)) #h.body])
  show heading.where(level:3):h=>context block(width:100%,[#numbering("a)",counter(heading).get().at(2,default:1)) #h.body])
  show heading.where(level:4):h=>context block(width:100%,[#numbering("1)",counter(heading).get().at(3,default:1)) #h.body])
  show heading.where(level:5):h=>context block(width:100%,[#numbering("i)",counter(heading).get().at(4,default:1)) #h.body])
  show quote.where(block:true):q=>block(width:100%,inset:(x:1cm),q.body)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:7.25pt,spacing:7.25pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let field(t,v)=if has(v){block(width:100%,sticky:true,above:15pt,below:8.7pt,align(center,strong(t)));v;parbreak()}
  let author-info(a)={
    a.name
    let units=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(has)
    let info=(..units,a.at("email",default:""),a.at("orcid",default:"")).filter(has)
    if info.len()>0{[: #info.join(", ")]}
  }
  let title-lines()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,align(center,[#strong(m("title"))#if not blind and has(m("thesis_origin")){footnote(numbering:"*",m("thesis_origin"))}]))}
    if people.len()>0{
      for a in people{
        block(width:100%,align(center,[
          #a.name
          #footnote(numbering:n=>"*"*n,author-info(a))
        ]))
      }
      if has(m("academic_details")){block(width:100%,m("academic_details"))}
      if has(m("correspondence")){block(width:100%,m("correspondence"))}
      counter(footnote).update(0)
    }
    if has(s("abstract")){field([Resumen],s("abstract"))}
    if m("keywords_list",default:()).len()>0{block(width:100%,align(center,m("keywords_list").join("; ")))}
    if has(m("title_en")){block(width:100%,sticky:true,align(center,strong(text(lang:"en",m("title_en")))))}
    if has(s("abstract-en")){field([Abstract],text(lang:"en",s("abstract-en")))}
    if m("keywords_en_list",default:()).len()>0{block(width:100%,align(center,text(lang:"en",m("keywords_en_list").join("; "))))}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Apéndice])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,align(center,[Apéndice #counter(heading).display("A") #h.body]))
    }
    show heading.where(level:2):h=>context block(width:100%,[#counter(heading).display("A.1") #h.body])
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="declaration"{
    set par(first-line-indent:0pt,leading:3pt,spacing:6pt)
    block(width:100%,align(center,strong([Compromiso de autoría])))
    if has(m("title")){block(width:100%)[Nombre de la contribución: #m("title")]}
    if not blind{
      [□ Investigación propia y autoría.]
      parbreak()
      [□ Trabajo no publicado total ni parcialmente.]
      parbreak()
      [□ Sin evaluación, aceptación o publicación pendiente en otra revista.]
      parbreak()
      [□ Cumplimiento de los requisitos de envío y citas.]
      parbreak()
      [□ Ausencia de conflicto de interés.]
      parbreak()
      [□ Cumplimiento de directrices éticas.]
      parbreak()
      [□ Responsabilidad de propiedad intelectual y autoría.]
      parbreak()
      [□ Responsabilidad por expresiones y opiniones.]
      if has(s("originality-declaration")){s("originality-declaration");parbreak()}
      for a in people{block(width:100%,sticky:true,author-info(a))}
      if has(m("academic_details")){block(width:100%,m("academic_details"))}
      if has(m("correspondence")){block(width:100%,m("correspondence"))}
      for a in people{
        block(width:100%,breakable:false,[
          #v(15mm)
          #line(length:70%,stroke:.5pt)
          #block(width:100%)[Firma: #a.name]
        ])
      }
      if has(m("date")){block(width:100%)[Fecha: #m("date")]}
    }
  }else{
    title-lines()
    s("body")
    s("figures")
    s("tables")
    if has(s("conclusions")){heading([Conclusiones]);s("conclusions")}
    if not blind{
      field([Agradecimientos],s("acknowledgements"))
      field([Financiamiento],s("funding"))
      if has(s("originality-declaration")){block(width:100%)[El compromiso de autoría está en su exportación independiente.]}
    }
    let entries=slots.at("bib_entries",default:())
    let manual=s("bib_manual")
    let ordinary=entries.filter(e=>e.type not in ("legislation","bill","treaty","legal_case"))
    let legal=entries.filter(e=>e.type in ("legislation","bill","treaty"))
    let cases=entries.filter(e=>e.type=="legal_case")
    let part(label,items)=if items.len()>0{
      block(width:100%,sticky:true,above:15pt,below:8.7pt,align(center,strong(label)))
      oni-bib-default(mode:"hanging",entries:items,hanging-indent:1cm,leading:8.7pt,entry-spacing:8.7pt)
    }
    if has(manual) or ordinary.len()>0{
      block(width:100%,sticky:true,above:15pt,below:8.7pt,align(center,strong([Bibliografía])))
      if has(manual){manual}
      if ordinary.len()>0{oni-bib-default(mode:"hanging",entries:ordinary,hanging-indent:1cm,leading:8.7pt,entry-spacing:8.7pt)}
    }
    part([Normas jurídicas],legal)
    part([Jurisprudencia],cases)
    appendix()
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"es",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:12.7mm,all:true),leading:8.7pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:14pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set block(inset:(left:12.7mm))
  show heading.where(level:4):set block(inset:(left:12.7mm))
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set block(inset:(left:12.7mm))
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure(supplement:[Figura])
  show: oni-figures.with(layout:p=>{
    if has(p.title) and p.kind==table{block(width:100%,sticky:true,above:6pt,below:6pt,[#strong(p.number). #p.title])}
    p.body
    if has(p.title) and p.kind!=table{block(width:100%,above:6pt,[#strong(p.number). #p.title])}
    if has(p.translated){block(width:100%,p.translated)}
    if has(p.note){block(width:100%,align(left,p.note))}
    p.footnotes
  })
  set table(align:left+top,inset:(x:5pt,y:4pt),stroke:(_,y)=>if y==0{(top:.5pt+rgb("#b0c7de"),bottom:.5pt+rgb("#b0c7de"))}else{(bottom:.5pt+rgb("#b0c7de"))})
  show table:t=>align(center,t)
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(x:2em),{q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.25pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let title-lines()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,align(left,strong(m("title"))))}
    if has(m("title_en")) and m("title_en")!=m("title"){block(width:100%,sticky:true,align(left,strong(m("title_en"))))}
  }
  let people-info()=if people.len()>0{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    for a in people{
      block(width:100%,above:6pt,align(right,{
        a.name
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if units.len()>0{linebreak();units.join("; ")}
        if has(a.at("email",default:"")){linebreak();a.email}
        if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
      }))
    }
    if has(m("correspondence")){block(width:100%,align(right,m("correspondence")))}
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let keywords(xs)={
    let values=xs.filter(has)
    if values.len()>0{
      let chars=values.join(", ").clusters()
      upper(chars.first())+chars.slice(1).join()
    }else{""}
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    field([Resumen],s("abstract"))
    if m("keywords_list",default:()).len()>0{block(width:100%)[#strong[Palabras clave:] #keywords(m("keywords_list"))]}
    field([Abstract],s("abstract-en"))
    if m("keywords_en_list",default:()).len()>0{block(width:100%)[#strong[Keywords:] #keywords(m("keywords_en_list"))]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Anexo])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[Anexo #counter(heading).display("A"). #h.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  title-lines()
  people-info()
  if mode=="main"{
    abstracts()
    s("body")
    s("figures")
    s("tables")
    if not blind{
      if has(m("thesis_origin")){field([Origen del artículo],m("thesis_origin"))}
      field([Agradecimientos],s("acknowledgements"))
    }
    let contribution= s(if blind {"author-contributions-blind"} else {"author-contributions"})
    if has(contribution) or m("authors",default:()).len()>1 {
      heading(numbering:none,[Contribución de las personas autoras])
      if has(contribution) {contribution;parbreak()}
    }
    heading(numbering:none,[Apoyo financiero])
    let financial=s(if blind {"funding-blind"} else {"funding"})
    if has(financial) {financial;parbreak()}
    if has(s("bibliography")){
      heading(numbering:none,[Referencias])
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind{
      if has(s("author-bio")){block(width:100%)[El currículum de autoría se incluye en su exportación independiente.]}
      if has(s("originality-declaration")){block(width:100%)[La carta de originalidad se incluye en su exportación independiente.]}
    }
  }else if not blind{
    if mode=="bio"{field([Currículum de las personas autoras],s("author-bio"))}
    else{
      field([Carta de originalidad],s("originality-declaration"))
      for a in people{block(width:100%,breakable:false,[#v(15mm)#line(length:70%,stroke:.5pt)#linebreak()#a.name])}
    }
  }
}

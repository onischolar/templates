#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_mode",default:"main")
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let es=m("lang",default:"es").split("-").first()=="es"
  let tr(en,sp)=if es{sp}else{en}
  set document(title:m("title"),author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:(x:30mm,y:if m("article_type",default:"research")=="essay"{50mm}else{25mm}),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:tr("en","es"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:12.7mm,leading:8.7pt,spacing:8.7pt)
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join("")}else if x.has("body"){plain(x.body)}else{""}
  let unnumbered(x)=lower(plain(x)) in ("introducción","introduction","análisis prospectivo","prospective analysis","conclusiones","conclusión","conclusions","conclusion","resultados","results")
  set heading(numbering:(..n)=>{let nums=n.pos();if nums.first()==0{[]}else{numbering("1.1.",..nums.filter(x=>x>0))}})
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:13pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>context {
    if h.numbering==none{block(width:100%,h.body)}
    else if unnumbered(h.body){
      counter(heading).update(n=>calc.max(0,n - 1))
      block(width:100%,h.body)
    }else{block(width:100%,[#counter(heading).display("1.") #upper(h.body)])}
  }
  show ref:r=>context {
    let t=r.element
    if t!=none and t.func()==heading and r.form=="normal" and (unnumbered(t.body) or counter(heading).at(t.location()).first()==0){link(r.target,t.body)}else{r}
  }
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  show heading.where(level:5):set text(size:11pt,style:"italic")
  show quote.where(block:true):q=>block(inset:(left:10mm),text(size:10pt,q.body))
  show figure.where(kind:table):set figure(supplement:tr([Table],if m("table_label",default:"cuadro")=="tabla"{[Tabla]}else{[Cuadro]}))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show: oni-figures.with(layout:p=>{
    let cap=if has(p.title){block(width:100%,above:5pt,below:5pt,sticky:p.kind==table,align(center,[#upper(p.number)#linebreak()#p.title]))}else{none}
    if p.kind==table{cap}
    p.body
    if p.kind!=table{cap}
    if has(p.translated){block(width:100%,align(center,p.translated))}
    if has(p.note){block(width:100%,align(left,text(size:10pt,p.note)))}
    p.footnotes
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(justify:true,leading:5pt,spacing:5pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set align(left)
  let titles()={
    set par(first-line-indent:0pt)
    if has(m("title")){block(width:100%,sticky:true,text(weight:"bold",m("title")))}
    let other=tr(m("title_es"),m("title_en"))
    if has(other) and other!=m("title"){block(width:100%,sticky:true,other)}
  }
  let people-info()={
    set par(first-line-indent:0pt,leading:5pt,spacing:4pt)
    if people.len()>0{
      for a in people{
        block(width:100%,above:6pt,{
          a.name
          let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
          if units.len()>0{linebreak();units.join("; ")}
          if has(a.at("email",default:"")){linebreak();a.email}
          if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
          if has(m("correspondence")) and m("correspondence").contains(a.name){footnote([#tr([Corresponding author:],[Autor de correspondencia:]) #m("correspondence")])}
        })
      }
      if has(m("author_addresses")){block(width:100%,m("author_addresses"))}
      if has(m("institutional_details")){block(width:100%,m("institutional_details"))}
      if has(m("correspondence")) and not people.any(a=>m("correspondence").contains(a.name)){footnote([#tr([Corresponding author:],[Autor de correspondencia:]) #m("correspondence")])}
    }
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let abstracts()={
    set par(first-line-indent:0pt)
    field(tr([Abstract],[Resumen]),(s("abstract"),tr(s("abstract-en"),s("abstract-es"))).filter(has).join([ ]))
    if m("keywords_list",default:()).len()>0{block(width:100%)[#strong(tr([Keywords:],[Palabras clave:])) #m("keywords_list").join(", ")]}
    field(tr([Resumen],[Abstract]),tr(s("abstract-es"),s("abstract-en")))
    let ks=tr(m("keywords_es"),m("keywords_en_list",default:()).join(", "))
    if has(ks){block(width:100%)[#strong(tr([Palabras clave:],[Keywords:])) #ks]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apéndice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Appendix],[Apéndice]) #counter(heading).display("A"). #h.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  titles()
  people-info()
  if mode=="main"{
    abstracts()
    s("body")
    s("figures")
    s("tables")
    if not blind{field(tr([Acknowledgments],[Agradecimientos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([References],[Referencias]))
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind{
      if has(s("originality-declaration")) or has(s("author-contributions")) or has(s("funding")){block(width:100%,tr([Originality, contributions and funding are included in their separate export.],[La originalidad, los créditos de autoría y el financiamiento se incluyen en su exportación independiente.]))}
      if has(s("ai-disclosure")){block(width:100%,tr([The AI use declaration is included in its separate export.],[La declaración de uso de IA se incluye en su exportación independiente.]))}
      if has(s("reviewer-suggestions")){block(width:100%,tr([Reviewer suggestions are included in their separate export.],[La propuesta de especialistas se incluye en su exportación independiente.]))}
    }
  }else if not blind{
    if mode=="declaration"{
      heading(numbering:none,tr([Originality, contributions and funding],[Carta de originalidad, créditos de autoría y financiamiento]))
      field(tr([Originality],[Originalidad]),s("originality-declaration"))
      field(tr([Author contributions],[Créditos de autoría]),s("author-contributions"))
      field(tr([Funding],[Financiamiento]),s("funding"))
    }else if mode=="ai"{
      heading(numbering:none,tr([Declaration of AI use],[Declaración de uso expreso de inteligencia artificial]))
      s("ai-disclosure")
    }else{field(tr([Suggested reviewers],[Propuesta de especialistas]),s("reviewer-suggestions"))}
    if mode in ("declaration","ai"){for a in people{block(width:100%,breakable:false,[#v(15mm)#line(length:70%,stroke:.5pt)#linebreak()#a.name])}}
  }
}

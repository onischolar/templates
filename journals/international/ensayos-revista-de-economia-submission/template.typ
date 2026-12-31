#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let es=m("lang_code",d:"es")=="es"
  let tr(en,sp)=if es{sp}else{en}
  let mode=m("document_mode",d:"main")
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:tr("en","es"))
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:12pt,below:8.7pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show: oni-figures.with(layout:p=>{
    if has(p.number) or has(p.title){block(width:100%,sticky:true,above:6pt,below:6pt,[#strong(p.number). #p.title])}
    p.body
    if has(p.translated){block(width:100%,p.translated)}
    if has(p.note){block(width:100%,p.note)}
    p.footnotes
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.25pt,spacing:7.25pt)
  set math.equation(numbering:"(1)")
  let field(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let title-main()={
    let st=if es{meta.title}else{m("title_es")}
    let et=if es{m("title_en")}else{meta.title}
    if has(st){block(width:100%,sticky:true,text(size:14pt,top-edge:14pt,weight:"bold",st))}
    if has(et) and et!=st{block(width:100%,sticky:true,text(size:14pt,top-edge:14pt,weight:"bold",et))}
  }
  let abstract-part(english:false)={
    let local=if english{"en"}else{"es"}
    let is-main=english!=es
    let names=("objective","methods","results","implications","originality")
    let labels=if english{([Objective:],[Methodology:],[Findings:],[Implications:],[Originality:])}else{([Objetivo:],[Metodología:],[Resultados:],[Implicaciones:],[Originalidad:])}
    let start=if is-main{s("abstract")}else{none}
    let translated=s("abstract-"+local)
    let items=names.map(n=>{
      let a=if is-main{s("abstract-"+n)}else{none}
      let b=s("abstract-"+local+"-"+n)
      if has(a) and has(b){[#a #b]}else if has(a){a}else{b}
    })
    if has(start) or has(translated) or items.any(has){
      block(width:100%,{
        set par(first-line-indent:0pt)
        [#strong(if english{[Abstract.]}else{[Resumen.]}) #if has(start){start} #if has(translated){translated} #for (i,c) in items.enumerate(){if has(c){[#strong(labels.at(i)) #c ]}}]
      })
    }
    let words=if is-main{meta.keywords_list.join("; ")}else if english{meta.keywords_en_list.join("; ")}else{m("keywords_es")}
    if has(words){block(width:100%)[#strong(if english{[Keywords:]}else{[Palabras clave:]}) #words]}
  }
  let author-details()=if not blind{
    for a in people{
      block(width:100%,{
        strong(a.name)
        for u in a.at("affiliation_list",default:()){linebreak();u.name}
        if has(a.at("email",default:"")){linebreak();a.email}
        if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
      })
    }
    if has(m("corresponding_author")){
      block(width:100%)[#strong(tr([Corresponding author:],[Autor de correspondencia:])) #m("corresponding_author")]
    }
    field(tr([Author contributions (CRediT)],[Contribución de autoría (CRediT)]),s("author-contributions"))
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apéndice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Appendix],[Apéndice]) #counter(heading).display("A"). #h.body])
    }
    let doc=s("appendix")
    let parts=doc.at("children",default:(doc,))
    if not parts.any(it=>it.func()==heading and it.depth==1){heading(level:1,[])}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    doc
  }
  let mandatory(label,c)={
    heading(numbering:none,label)
    if has(c){c}
  }
  let declarations()={
    if not blind{field(tr([Acknowledgments],[Agradecimientos]),s("acknowledgements"))}
    let fund=if blind{s("funding-blind")}else{s("funding")}
    mandatory(tr([Funding],[Financiamiento]),if has(fund){fund}else if m("no_funding",d:false){tr([The authors declare that this research received no funding.],[Los autores declaran que esta investigación no recibió financiamiento.])})
    let conflict=if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")}
    mandatory(tr([Competing interests],[Conflicto de interés]),if has(conflict){conflict}else if m("no_conflict",d:false){tr([The authors declare that they have no competing interests.],[Los autores declaran no presentar conflicto de interés.])})
    mandatory(tr([Declaration on the use of generative artificial intelligence],[Declaración sobre el uso de inteligencia artificial generativa]),if has(s("ai-disclosure")){s("ai-disclosure")}else if m("no_ai",d:false){tr([The authors declare that they used no generative artificial intelligence tools.],[Los autores declaran que no utilizaron herramientas de inteligencia artificial generativa.])})
    mandatory(tr([Data availability],[Disponibilidad de datos]),if blind{s("data-availability-blind")}else{s("data-availability")})
  }
  title-main()
  if mode=="author-details" {author-details()}
  else if mode=="supplement"{field(tr([Supplementary material],[Material suplementario]),s("supplementary"))}
  else {
    if not blind and mode=="complete"{author-details()}
    else if not blind{
      for a in people{block(width:100%)[#a.name #a.at("affiliation_list",default:()).map(u=>u.name).join("; ")]}
    }
    abstract-part()
    abstract-part(english:true)
    if has(m("jel")){block(width:100%)[#strong(tr([JEL classification:],[Clasificación JEL:])) #m("jel")]}
    s("body")
    s("figures")
    s("tables")
    if has(s("body")) or has(s("funding")) or has(s("conflict-of-interest")) or has(s("ai-disclosure")) or has(s("data-availability")) or m("no_funding",d:false) or m("no_conflict",d:false) or m("no_ai",d:false){declarations()}
    if has(s("bib_manual")) or slots.bib_entries.len()>0{
      heading(numbering:none,tr([References],[Referencias]))
      s("bib_manual")
      let numbered=slots.bib_entries.enumerate().map(((i,e))=>{e.insert("label",[(#(i+1))]);e})
      oni-bib-default(mode:"hanging",entries:numbered,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
    }
    appendix()
    if has(s("supplementary")){
      if mode=="complete"{pagebreak(weak:true);field(tr([Supplementary material],[Material suplementario]),s("supplementary"))}
      else{block(width:100%,tr([Supplementary material is submitted separately. Select Export file → Supplement.],[El material suplementario se entrega por separado. Seleccione Exportar → Material suplementario.]))}
    }
    if not blind and mode=="main" and (has(s("author-contributions")) or has(m("corresponding_author"))){block(width:100%,tr([Author details and CRediT are available in the separate author details file.],[Los datos de autoría y la declaración CRediT se encuentran en el archivo separado de datos de autoría.]))}
  }
}

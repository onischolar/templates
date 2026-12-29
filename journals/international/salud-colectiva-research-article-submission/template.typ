#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let lang=m("lang",default:"es-AR").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let title=m("title")
  let mode=m("document_mode",default:"main")
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let teal=rgb("#648895")
  let es-title=if lang=="es"{title}else{m("title_es")}
  let en-title=if lang=="en"{title}else{m("title_en")}
  let es-abstract=if lang=="es"{(s("abstract"),s("abstract-es")).filter(has).join([ ])}else{s("abstract-es")}
  let en-abstract=if lang=="en"{(s("abstract"),s("abstract-en")).filter(has).join([ ])}else{s("abstract-en")}
  let es-keys=if lang=="es"{m("keywords_list",default:()).join("; ")}else{m("keywords_es")}
  let en-keys=if lang=="en"{m("keywords_list",default:()).join("; ")}else{m("keywords_en_list",default:()).join("; ")}
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in)
  set text(font:("Cambria",)+latin-serif,size:10pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:0pt,all:true),leading:7.55pt,spacing:7.55pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:14pt,below:7.55pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show: oni-figures.with(layout:p=>{
    let cap()=if has(p.title){
      block(width:100%,sticky:p.kind==table,above:5pt,below:5pt,{
        set align(left)
        set par(first-line-indent:0pt,justify:false)
        [#strong(p.number). #p.title]
        if has(p.translated){linebreak();p.translated}
      })
    }
    if p.kind==table{cap();p.body}
    else if p.kind==image{p.body;cap()}
    else{p.body;if has(p.caption){p.caption}}
    if has(p.note){block(width:100%,above:5pt,{set align(left);set par(first-line-indent:0pt,justify:false);p.note})}
    if has(p.footnotes){p.footnotes}
  })
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  // The journal forbids notes. Keep the author's explanatory text in the body where the note was written.
  show footnote:n=>[ (#tr([Nota incorporada al texto:],[Note included in the text:],[Nota incluída no texto:]) #n.body)]
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  show footnote.entry:none
  let field(k,v)=if has(v){heading(k);v;parbreak()}
  let details()=for a in people{
    block(width:100%,sticky:true,strong(a.name))
    for u in unit(a){block(width:100%,u)}
    if has(a.at("email",default:"")){block(width:100%,a.email)}
    if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
  }
  let author-declarations()={
    field(tr([Títulos académicos, cargos y datos de autoría],[Academic qualifications, positions and author details],[Títulos acadêmicos, cargos e dados de autoria]),s("author-bio"))
    field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))
    field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
    field(tr([Conflicto de intereses],[Conflict of interest],[Conflito de interesses]),s("conflict-of-interest"))
    field(tr([Contribución autoral (CRediT)],[Author contributions (CRediT)],[Contribuição autoral (CRediT)]),s("author-contributions"))
    field(tr([Sugerencia de revisores],[Suggested reviewers],[Sugestão de revisores]),s("suggested-reviewers"))
  }
  let author-page()={
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    if has(title){block(width:100%,sticky:true,align(center,strong(title)))}
    if not blind{
      field(tr([Página de autoría],[Authorship page],[Página de autoria]),if people.len()>0{details()}else{none})
      author-declarations()
    }
  }
  if mode=="author-page"{author-page();return}
  if mode=="complete" and not blind{
    author-page()
  }
  // Actual official reviewer template has a confidential cover followed by numbered pages.
  page(paper:"a4",margin:0pt,header:none,footer:none,background:none,{
    let band(y,hgt,content)=place(top+left,dy:y,block(width:100%,height:hgt,fill:teal,inset:(left:44pt,right:44pt,top:18pt,bottom:12pt),content))
    band(90pt,166pt,{
      set text(size:9pt,fill:white)
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      [Documento confidencial para revisión. Los datos pertenecen a las personas responsables de la autoría.]
      parbreak()
      [Ética en investigación: #link("https://revistas.unla.edu.ar/saludcolectiva/EInvestigacion")[revistas.unla.edu.ar/saludcolectiva/EInvestigacion]]
      parbreak()
      [Criterios de publicación: #link("https://revistas.unla.edu.ar/saludcolectiva/Criterios")[revistas.unla.edu.ar/saludcolectiva/Criterios]]
      parbreak()
      [Ética en publicación: #link("https://revistas.unla.edu.ar/saludcolectiva/EPublicacion")[revistas.unla.edu.ar/saludcolectiva/EPublicacion]]
    })
    place(top+left,dx:44pt,dy:305pt,{
      set text(font:latin-sans,size:48pt,fill:teal)
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:0pt)
      [Salud#parbreak()Colectiva]
      block(above:4pt,text(font:("Cambria",)+latin-serif,size:8pt,[Instituto de Salud Colectiva | Universidad Nacional de Lanús]))
    })
    band(485pt,54pt,text(size:9pt,fill:white,[Consultas sobre revisión: #link("https://revistas.unla.edu.ar/saludcolectiva")[revistas.unla.edu.ar/saludcolectiva].]))
  })
  set page(paper:"a4",margin:1in,header:align(center,text(size:8pt,fill:teal,[Salud Colectiva | Artículo en revisión#linebreak()Información confidencial])),footer:context align(center,text(size:8pt,fill:teal,[Salud Colectiva – Instituto de Salud Colectiva – Universidad Nacional de Lanús#linebreak()febrero de 2023 | Página #counter(page).display() de #counter(page).final().first()])),background:pdf.artifact(align(center,rotate(-45deg,text(font:latin-sans,size:56pt,fill:rgb("#f2f2f2"),[CONFIDENCIAL])))))
  let front(t,a,k,l)={
    set par(first-line-indent:0pt,justify:false)
    if has(t){block(width:100%,sticky:true,strong(text(lang:l,t)))}
    if has(a){block(width:100%,sticky:true,strong(if l=="es"{[Resumen]}else{[Abstract]}));text(lang:l,a);parbreak()}
    if has(k){block(width:100%)[#strong(if l=="es"{[Palabras claves:]}else{[Keywords:]}) #k]}
  }
  if lang=="pt" and has(title){block(width:100%,sticky:true,strong(title))}
  if has(es-title){block(width:100%,sticky:true,strong(text(lang:"es",es-title)))}
  if has(en-title){block(width:100%,sticky:true,strong(text(lang:"en",en-title)))}
  if not blind and mode=="main"{details()}
  front("",es-abstract,es-keys,"es")
  front("",en-abstract,en-keys,"en")
  if lang=="pt"{field([Resumo],(s("abstract"),s("abstract-pt")).filter(has).join([ ]))}
  if lang!="pt" and has(s("abstract-pt")){field([Resumo],s("abstract-pt"))}
  let body-with-ethics(body)={
    let inserted=false
    let pending=false
    let markers=(metadata,(context none).func(),parbreak,[ ].func())
    for part in body.at("children",default:(body,)){
      if pending and part.func() not in markers{
        heading(level:2,tr([Ética en investigación],[Research ethics],[Ética em pesquisa]))
        s("ethics")
        parbreak()
        pending=false
        inserted=true
      }
      part
      if not inserted and part.func()==heading and ("métod" in lower(repr(part.body)) or "metod" in lower(repr(part.body)) or "method" in lower(repr(part.body))){
        pending=true
      }
    }
    if not inserted{field(tr([Ética en investigación],[Research ethics],[Ética em pesquisa]),s("ethics"))}
  }
  if has(s("ethics")) and has(s("body")){body-with-ethics(s("body"))}
  else{s("body");field(tr([Ética en investigación],[Research ethics],[Ética em pesquisa]),s("ethics"))}
  s("figures")
  s("tables")
  field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"))
  field(tr([Disponibilidad de datos],[Data availability],[Disponibilidade dos dados]),s("data-availability"))
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix],[Apêndice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,above:14pt,below:7.55pt,[#tr([Apéndice],[Appendix],[Apêndice]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if has(s("bibliography")){
    heading(tr([Referencias bibliográficas],[References],[Referências bibliográficas]))
    render-bib(s("bibliography"),size:10pt,leading:7.55pt,entry-spacing:7.55pt)
  }
  if not blind and mode=="main"{author-declarations()}
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"es-UY").split("-").first()
  let tr(es,en,pt)=if l=="en"{en}else if l=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let mode=m("document_mode",default:"main")
  let authors=if blind{()}else{m("authors",default:())}
  let title=m("title")
  let titles=(es:if l=="es"{title}else{m("title_es")},en:if l=="en"{title}else{m("title_en")},pt:if l=="pt"{title}else{m("title_pt")})
  let keys(k)=if k==l{m("keywords_list",default:()).join(", ")}else if k=="en"{m("keywords_en_list",default:()).join(", ")}else{m("keywords_"+k)}
  let abs(k)=if k==l{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let absnames=(es:[Resumen],en:[Abstract],pt:[Resumo])
  let keynames=(es:[Palabras clave:],en:[Keywords:],pt:[Palavras-chave:])
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:14.3pt,spacing:22.3pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:22.3pt,below:14.3pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>text(weight:"bold",[ #h.body. ])
  show heading.where(level:5):h=>text(weight:"bold",style:"italic",[ #h.body. ])
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){block(width:100%,sticky:true,above:10pt,below:6pt,[#strong(p.number) #linebreak() #emph(p.title)])}
      if has(p.translated){block(width:100%,emph(p.translated))}
      p.body
      if has(p.note){block(width:100%,above:5pt,p.note)}
      p.footnotes
    }else{p.body;if has(p.caption){p.caption};if has(p.note){p.note};p.footnotes}
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote:f=>context [ (#tr([Nota incorporada:],[Inline note:],[Nota incorporada:]) #f.body)]
  show footnote.entry:none
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){heading(numbering:none,label);v}
  let title-lines()={
    for k in (l,..("es","en","pt").filter(x=>x!=l)){
      if has(titles.at(k)){
        block(width:100%,above:6pt,below:6pt,sticky:true,align(center,text(weight:"bold",lang:k,titles.at(k))))
      }
    }
  }
  let author-lines(full:false)=if not blind{
    for a in authors{
      block(width:100%,sticky:true,align(center,a.name))
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name",default:"")){block(width:100%,align(center,u.name))}
      }
      if full{
        if has(a.at("email",default:"")){block(width:100%)[#tr([Correo electrónico:],[Email:],[E-mail:]) #a.email]}
        if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
      }
    }
    if full and has(m("academic_details")){block(width:100%,m("academic_details"))}
    if full and has(m("correspondence")){block(width:100%)[#tr([Correspondencia:],[Correspondence:],[Correspondência:]) #m("correspondence")]}
  }
  let abstracts()={
    for k in (l,..("es","en","pt").filter(x=>x!=l)){
      let a=abs(k)
      let ks=keys(k)
      if has(a) or has(ks){
        set text(lang:k)
        if has(a){
          block(width:100%,sticky:true,strong(absnames.at(k)))
          a
          parbreak()
        }
        if has(ks){block(width:100%)[#strong(keynames.at(k)) #ks]}
      }
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([Referencias],[References],[Referências]))
    render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:1.27cm)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Anexo],[Appendix],[Anexo]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Anexo],[Appendix],[Anexo]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let declaration()={
    set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)
    heading(numbering:none,tr([Declaración de contribución y disponibilidad de datos],[Contribution and data availability statement],[Declaração de contribuição e disponibilidade de dados]))
    title-lines()
    author-lines(full:true)
    if not blind{field(tr([Declaración de contribución de autores (CRediT)],[Authors’ contributions (CRediT)],[Contribuição dos autores (CRediT)]),s("author-contributions"))}
    field(tr([Disponibilidad de datos],[Data availability],[Disponibilidade de dados]),s("data-availability"))
    for a in authors{
      v(15mm)
      line(length:65%,stroke:.5pt)
      block(width:100%)[#tr([Firma:],[Signature:],[Assinatura:]) #a.name]
    }
  }
  if mode=="declaration"{declaration()}
  else{
    title-lines()
    author-lines()
    abstracts()
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("figures")
    s("tables")
    field(tr([Conclusión],[Conclusion],[Conclusão]),s("conclusions"))
    if not blind{
      field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
      if has(s("author-contributions")){block(width:100%,tr([La contribución de los autores se encuentra en la exportación de Declaración.],[Author contributions are in the Declaration export.],[A contribuição dos autores está na exportação da Declaração.]))}
    }
    field(tr([Disponibilidad de datos],[Data availability],[Disponibilidade de dados]),if blind{m("blind_data_availability")}else{s("data-availability")})
    refs()
    appendix()
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let lang=m("lang",default:"es-CL").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  let unit(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let title=m("title")
  let titles=(
    es:if lang=="es"{title}else{m("title_es")},
    en:if lang=="en"{title}else{m("title_en")},
    pt:if lang=="pt"{title}else{m("title_pt")},
  )
  let ab=(es:if lang=="es"{(s("abstract"),s("abstract-es")).filter(has).join([ ])}else{s("abstract-es")},en:if lang=="en"{(s("abstract"),s("abstract-en")).filter(has).join([ ])}else{s("abstract-en")},pt:if lang=="pt"{(s("abstract"),s("abstract-pt")).filter(has).join([ ])}else{s("abstract-pt")})
  let keys=(es:if lang=="es"{m("keywords_list",default:()).join(", ")}else{m("keywords_es")},en:if lang=="en"{m("keywords_list",default:()).join(", ")}else{m("keywords_en_list",default:()).join(", ")},pt:if lang=="pt"{m("keywords_list",default:()).join(", ")}else{m("keywords_pt")})
  let order=(lang,"en","es","pt").dedup()
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.25cm,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:20pt,below:15.6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show quote.where(block:true):set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){
        block(width:100%,sticky:true,above:12pt,below:6pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
          strong([#p.number.])
          linebreak()
          emph(p.title)
          if has(p.translated){linebreak();emph(p.translated)}
        })
      }
      p.body
      if has(p.note){
        block(width:100%,above:5pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false)
          p.note
        })
      }
      if has(p.footnotes){p.footnotes}
    }else{
      p.body
      if has(p.caption){p.caption}
      if has(p.note){p.note}
      if has(p.footnotes){p.footnotes}
    }
  })
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let field(t,v)=if has(v){
    heading(t)
    v
    parbreak()
  }
  let first-page()={
    set par(first-line-indent:0pt,justify:false)
    for l in order{
      let t=titles.at(l,default:"")
      if has(t){
        block(width:100%,sticky:true,align(center,[#strong(text(lang:l,t))#if l==lang and not blind and has(s("research-origin")){footnote(s("research-origin"))}]))
      }
    }
    if people.len()>0{
      for a in people{
        align(center,strong(a.name))
        parbreak()
        for u in unit(a){align(center,u);parbreak()}
        if has(a.at("email",default:"")){align(center,a.email);parbreak()}
        if has(a.at("orcid",default:"")){align(center,[ORCID: #a.orcid]);parbreak()}
      }
    }
    for l in order{
      let av=ab.at(l,default:none)
      let kv=keys.at(l,default:"")
      let lab=(es:([Resumen],[Palabras clave:]),en:([Abstract],[Keywords:]),pt:([Resumo],[Palavras-chave:])).at(l,default:([Resumen],[Palabras clave:]))
      if has(av){
        block(width:100%,sticky:true,strong(lab.first()))
        text(lang:l,av)
        parbreak()
      }
      if has(kv){block(width:100%)[#strong(lab.last()) #kv]}
    }
  }
  let coverletter()={
    set par(first-line-indent:0pt,justify:false)
    align(center,strong(title))
    if not blind{
      field(tr([Carta de presentación],[Cover letter],[Carta de apresentação]),s("cover-letter"))
      for a in people{
        strong(a.name)
        parbreak()
        for u in unit(a){u;parbreak()}
        if has(a.at("email",default:"")){a.email;parbreak()}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
      }
      field(tr([Declaración de contribución de autores (CRediT)],[Author contribution statement (CRediT)],[Declaração de contribuição dos autores (CRediT)]),s("author-contributions"))
    }
  }
  if mode=="cover-letter"{coverletter();return}
  first-page()
  s("body")
  s("figures")
  s("tables")
  field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"))
  if not blind{
    field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
    field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))
  }
  if has(s("bibliography")){
    heading(tr([Referencias bibliográficas],[References],[Referências bibliográficas]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix],[Apêndice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,above:20pt,below:15.6pt,align(left,[#tr([Apéndice],[Appendix],[Apêndice]) #counter(heading).display("A") #h.body]))
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if not blind and (has(s("cover-letter")) or has(s("author-contributions"))){
    if mode=="complete"{pagebreak(weak:true);coverletter()}
    else{block(width:100%,tr([La carta de presentación y la declaración CRediT están en la exportación Carta de presentación.],[The cover letter and CRediT statement are in the Cover letter export.],[A carta de apresentação e a declaração CRediT estão na exportação Carta de apresentação.]))}
  }
}

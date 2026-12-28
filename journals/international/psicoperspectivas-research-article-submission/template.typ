#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let lang=m("lang",default:"es-CL").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let mode=m("document_mode",default:"manuscript")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong(it.body). #h(0.2em)]
  show heading.where(level:5):it=>[#strong(emph(it.body)). #h(0.2em)]
  show quote.where(block:true):set text(size:11pt,style:"normal")
  show quote.where(block:true):set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  show quote.where(block:true):it=>block(width:100%,inset:(left:1.2cm))[#it.body]
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  set figure(gap:5pt)
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption.where(position:top):set block(width:100%,sticky:true)
  show figure.caption.where(position:top):it=>context block(width:100%,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)] #linebreak() #emph(it.body)]))
  show figure.caption.where(position:bottom):it=>context block(width:100%,align(center,[#strong[#it.supplement #it.counter.display(it.numbering)] #linebreak() #it.body]))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let titles()={title(m("title"));title(m("title_en"))}
  let authors(signature:false)=if people.len()>0{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,breakable:false,{
      block(width:100%,sticky:true,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){u.name;parbreak()}}
      if has(a.at("email",default:"")){a.email;parbreak()}
      if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
      if signature{v(12pt);block(width:100%)[#tr("Firma:","Signature:","Assinatura:") #h(4pt) #line(length:6cm,stroke:0.5pt)]}
      })
    }
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let abstracts()={
    set par(first-line-indent:0pt)
    if has(s("abstract")){heading(numbering:none,tr([Resumen],[Abstract],[Resumo]));s("abstract");parbreak()}
    let keys=m("keywords_list",default:())
    if keys.len()>0{block(width:100%)[#emph(tr([Palabras clave:],[Keywords:],[Palavras-chave:])) #keys.join("; ")]}
    if lang!="en" and has(s("abstract-en")){heading(numbering:none)[Abstract];text(lang:"en",s("abstract-en"));parbreak()}
    if lang!="en" and m("keywords_en_list",default:()).len()>0{block(width:100%)[_Keywords:_ #m("keywords_en_list",default:()).join("; ")]}
    if lang=="en" and has(s("abstract-en")){heading(numbering:none)[Resumen];text(lang:"es",s("abstract-en"));parbreak()}
    if lang=="en" and m("keywords_en_list",default:()).len()>0{block(width:100%)[_Palabras clave:_ #m("keywords_en_list",default:()).join("; ")]}
  }
  let letter()=if not blind{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt)
    show heading.where(level:1):set block(width:100%,sticky:true,above:9pt,below:4pt)
    title(tr([Carta de originalidad],[Originality letter],[Carta de originalidade]))
    if has(m("letter_place_date")){align(right,m("letter_place_date"))}
    titles()
    s("originality")
    field(tr([Aprobación ética],[Ethical approval],[Aprovação ética]),m("ethics_approval"))
    field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
    field(tr([Conflicto de intereses],[Conflict of interest],[Conflito de interesses]),s("conflict-of-interest"))
    field(tr([Contribución de autores (CRediT)],[Author contributions (CRediT)],[Contribuição de autores (CRediT)]),s("author-contributions"))
    field(tr([Declaración de IA],[AI statement],[Declaração de IA]),m("ai_statement"))
    field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))
    authors(signature:true)
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>[#tr([Apéndice],[Appendix],[Apêndice]) #numbering("A.1",..n.pos())],supplement:tr([Apéndice],[Appendix],[Apêndice]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="originality-letter"{if blind{titles()}else{letter()}}
  else{
    titles()
    if not blind{authors()}
    abstracts()
    if has(s("body")){
      pagebreak(weak:true)
      {
        show heading.where(level:1):it=>if lower(it.body.at("text",default:"")) not in ("introducción","introduction","introdução"){it}
        oni-run-in-headings(s("body"))
      }
    }
    if not blind and mode!="complete" and (has(s("originality")) or has(s("funding")) or has(s("conflict-of-interest")) or has(s("author-contributions")) or has(s("acknowledgements")) or has(m("ethics_approval")) or has(m("ai_statement"))){
      block(width:100%,tr([Las declaraciones y los agradecimientos se incluyen en la exportación «Carta de originalidad».],[Declarations and acknowledgements appear in the Originality letter export.],[As declarações e os agradecimentos constam da exportação Carta de originalidade.]))
    }
    if has(s("bibliography")){
      heading(level:2,numbering:none,tr([Referencias],[References],[Referências]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1cm)
    }
    appendix()
    if mode=="complete" and not blind {pagebreak(weak:true);letter()}
  }
}

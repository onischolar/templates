#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-CR").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  show: oni-figures
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:2.54cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:23pt,below:12pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong(it.body). ]
  show heading.where(level:5):it=>[#strong(emph(it.body)). ]
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,sticky:true)
  set figure.caption(position:top)
  show figure.caption:it=>context block(width:100%,sticky:true,align(center,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#strong(it.body)]))
  show figure.caption:set par(first-line-indent:0pt)
  
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let titles()={
    let spa=if lang=="en"{m("title_es")}else{m("title")}
    let eng=if lang=="en"{m("title")}else{m("title_en")}
    title(spa)
    if eng!=spa{title(eng)}
  }
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let people-info()=if people.len()>0{
    set par(first-line-indent:0pt)
    for a in people{
      a.name
      parbreak()
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name",default:"")){u.name;parbreak()}
      }
      if has(a.at("email",default:"")){a.email;parbreak()}
      if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
    }
  }
  let merge(a,b)={if has(a){a};if has(b) and b!=a{if has(a){parbreak()};b}}
  let front()={
    set par(first-line-indent:0pt)
    let es-ab=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en-ab=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let pt-ab=if lang=="pt"{merge(s("abstract"),s("abstract-pt"))}else{s("abstract-pt")}
    let es-keys=if lang=="es"{(m("keywords_list",default:()).join(", "),m("keywords_es")).filter(has).dedup().join(", ")}else{m("keywords_es")}
    let en-keys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()}else{m("keywords_en_list",default:())}
    let pt-keys=if lang=="pt"{m("keywords_list",default:())}else{()}
    let esp()={field([Resumen],if has(es-ab){text(lang:"es",es-ab)});if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys]}}
    let eng()={field([Abstract],if has(en-ab){text(lang:"en",en-ab)});if has(en-keys){block(width:100%)[#strong[Keywords:] #en-keys.join(", ")]}}
    let por()={field([Resumo],if has(pt-ab){text(lang:"pt",pt-ab)});if has(pt-keys){block(width:100%)[#strong[Palavras-chave:] #pt-keys.join(", ")]}}
    esp();eng()
  }
  let authorfile()={
    titles()
    people-info()
    if not blind{
      field(tr([Currículum breve],[Brief biographical details],[Currículo breve]),s("author-bio"))
      field(tr([Nota de investigación],[Research note],[Nota de pesquisa]),s("research-note"))
      field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix],[Apêndice]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context align(center,[#tr([Apéndice],[Appendix],[Apêndice]) #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if mode=="title-page"{authorfile()}else{
    titles()
    people-info()
    front()
    if not blind{field(tr([Nota de investigación],[Research note],[Nota de pesquisa]),s("research-note"))}
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("tables")
    s("figures")
    if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
    if not blind{field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))}
    field(tr([Conflictos de interés],[Conflicts of interest],[Conflitos de interesse]),s("conflict-of-interest"))
    field(tr([Consideraciones éticas],[Ethical considerations],[Considerações éticas]),s("ethics"))
    field(tr([Declaración sobre el uso de IA],[AI use declaration],[Declaração de uso de IA]),s("ai-declaration"))
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References],[Referências]))
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind{
      if mode=="complete" and (people.len()>0 or has(s("author-bio"))){pagebreak(weak:true);authorfile()}
      else if has(s("author-bio")){block(width:100%)[#tr("El currículum se incluye en la exportación «Título e información de autoría».","Biographical details are included in the title-and-author information export.","O currículo está na exportação de título e informação de autoria.")]}
    }
  }
}

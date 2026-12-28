#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-CR").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:22.5mm,right:22.5mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center,header:align(right,if has(m("short_title")){m("short_title")}else{m("title").split(" ").slice(0,calc.min(5,m("title").split(" ").len())).join(" ")}))
  set text(font:latin-sans,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:10mm,all:true),leading:(11pt*0.725),spacing:(11pt*0.725))
  set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:(11pt*1.725),below:(11pt*0.725),sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):it=>upper(it.body)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:(11pt*0.725),spacing:(11pt*0.725),justify:true)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(upper(t))))}
  let titles()={
    let eng=if lang=="en"{m("title")}else{m("title_en")}
    let spa=if lang=="es"{m("title")}else{m("title_es")}
    let por=if lang=="pt"{m("title")}else{m("title_pt")}
    title(m("title"))
    if eng!=m("title"){title(eng)}
    if spa!=m("title") and spa!=eng{title(spa)}
    if por not in (m("title"),eng,spa){title(por)}
    if not has(eng) and not has(spa) and not has(por){title(m("title"))}
  }
  let field(label,value)=if has(value){block(width:100%,sticky:true,above:6pt,below:4pt,strong(label));value;parbreak()}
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
    let pt-keys=if lang=="pt"{(m("keywords_list",default:()).join(", "),m("keywords_pt")).filter(has).dedup().join(", ")}else{m("keywords_pt")}
    let ab-field(label,value)=if has(value){block(width:100%,sticky:true,above:6pt,below:4pt,align(center,strong(upper(label))));value;parbreak()}
    let esp()={ab-field([Resumen],if has(es-ab){text(lang:"es",es-ab)});if has(es-keys){block(width:100%)[#strong[PALABRAS CLAVE:] #es-keys]}}
    let eng()={ab-field([Abstract],if has(en-ab){text(lang:"en",en-ab)});if has(en-keys){block(width:100%)[#strong[KEYWORDS:] #en-keys.join(", ")]}}
    let por()={ab-field([Resumo],if has(pt-ab){text(lang:"pt",pt-ab)});if has(pt-keys){block(width:100%)[#strong[PALAVRAS-CHAVE:] #pt-keys]}}
    if lang=="en"{eng();esp();por()}else if lang=="pt"{por();eng();esp()}else{esp();eng();por()}
  }
  let authorfile()=if not blind{
    titles()
    people-info()
    field(tr([Contribución de autores],[Author contributions],[Contribuição de autores]),s("author-contributions"))
    field(tr([Carta de originalidad y cesión],[Originality and copyright letter],[Carta de originalidade e cessão]),s("originality-letter"))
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
  if mode=="author-details"{if blind{titles()}else{authorfile()}}
  else if mode=="plain-language"{
    set par.line(numbering:none)
    titles()
    field(tr([Resumen en lenguaje sencillo],[Plain-language summary],[Resumo em linguagem simples]),s("plain-language-summary"))
  }else{
    titles()
    people-info()
    front()
    s("body")
    s("tables")
    s("figures")
    if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References],[Referências]))
      render-bib(s("bibliography"),size:11pt,leading:(11pt*0.725),entry-spacing:(11pt*0.725),hanging-indent:0.5in)
    }
    appendix()
    if has(s("plain-language-summary")){
      if mode=="complete"{field(tr([Resumen en lenguaje sencillo],[Plain-language summary],[Resumo em linguagem simples]),s("plain-language-summary"))}
      else{block(width:100%)[#tr("El resumen en lenguaje sencillo se encuentra en la exportación «Resumen en lenguaje sencillo».","The plain-language summary is included in the Plain-language summary export.","O resumo em linguagem simples está na exportação de resumo em linguagem simples.")]}
    }
    if not blind and (has(s("author-contributions")) or has(s("originality-letter"))){
      if mode=="complete"{pagebreak(weak:true);authorfile()}
      else{block(width:100%)[#tr("La información de autoría y originalidad está en su exportación independiente.","Author and originality information are in the separate author information export.","A informação de autoria e originalidade está na exportação independente.")]}
    }
  }
}

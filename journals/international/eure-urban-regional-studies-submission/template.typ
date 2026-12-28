#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-CL").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  show: oni-figures
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:("Adobe Garamond Pro",)+latin-serif,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:13pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let titles()={
    let esp=if lang=="es"{m("title")}else{m("title_es")}
    let eng=if lang=="en"{m("title")}else{m("title_en")}
    let por=if lang=="pt"{m("title")}else{m("title_pt")}
    title(esp)
    if por!=esp{title(por)}
    if eng!=esp and eng!=por{title(eng)}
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
    let pt-keys=if lang=="pt"{(m("keywords_list",default:()).join(", "),m("keywords_pt")).filter(has).dedup().join(", ")}else{m("keywords_pt")}
    let esp()={field([Resumen],if has(es-ab){text(lang:"es",es-ab)});if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys]}}
    let eng()={field([Abstract],if has(en-ab){text(lang:"en",en-ab)});if has(en-keys){block(width:100%)[#strong[Keywords:] #en-keys.join(", ")]}}
    let por()={field([Resumo],if has(pt-ab){text(lang:"pt",pt-ab)});if has(pt-keys){block(width:100%)[#strong[Palavras-chave:] #pt-keys]}}
    esp();por();eng()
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
  titles()
  people-info()
  front()
    s("body")
    s("tables")
    s("figures")
    if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References],[Referências]))
      render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6pt,hanging-indent:0.5in)
    }
    if has(s("appendix")){
      if mode=="complete"{appendix()}
      else{block(width:100%)[#tr("EURE no admite anexos. Este contenido se conserva en «Manuscrito completo»; incorpore lo imprescindible en tablas o figuras del cuerpo.","EURE does not accept appendices. This content is retained in Complete draft; integrate essential material into tables or figures in the text.","EURE não aceita anexos. Este conteúdo é mantido em «Manuscrito completo»; integre o material indispensável em tabelas ou figuras no texto.")]}
    }
}

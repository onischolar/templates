#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-AR").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  show: oni-figures.with(layout:p=>{
    if mode=="final-text" and p.kind==image{
      block(width:100%,sticky:true)[#p.captions — #tr("Imagen original en archivo separado.","Original image supplied separately.","Imagem original em arquivo separado.")]
      if has(p.note){p.note}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:13.8pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let title(t,origin:none)=if has(t){block(width:100%,sticky:true,align(center,[#strong(t)#if has(origin){footnote(origin)}]))}
  let titles(origin:none)={
    let esp=if lang=="es"{m("title")}else{m("title_es")}
    let eng=if lang=="en"{m("title")}else{m("title_en")}
    let por=if lang=="pt"{m("title")}else{m("title_pt")}
    title(m("title"),origin:origin)
    if esp!=m("title"){title(esp)}
    if eng!=m("title"){title(eng)}
    if por!=m("title"){title(por)}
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
    if lang=="en"{eng();esp();por()}else if lang=="pt"{por();eng();esp()}else{esp();eng();por()}
  }
  let authorfile()=if not blind{
    titles()
    people-info()
    field(tr([Procedencia del artículo],[Article origin],[Origem do artigo]),s("article-origin"))
    field(tr([Contribuciones de autoría (CRediT)],[Author contributions (CRediT)],[Contribuições de autoria (CRediT)]),s("contributions"))
    field(tr([Datos privados de contacto],[Private contact details],[Dados privados de contato]),s("author-contacts"))
    field(tr([Notas biográficas],[Author biographies],[Notas biográficas]),s("author-bio"))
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
  if mode=="title-page"{if blind{titles()}else{authorfile()}}else{
    titles(origin:if not blind{s("article-origin")}else{none})
    people-info()
    front()
    s("body")
    s("tables")
    s("figures")
    if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
    if not blind{field(tr([Contribuciones de autoría (CRediT)],[Author contributions (CRediT)],[Contribuições de autoria (CRediT)]),s("contributions"))}
    field(tr([Disponibilidad de datos],[Data availability],[Disponibilidade de dados]),s("data-availability"))
    field(tr([Uso de inteligencia artificial],[Artificial intelligence use],[Uso de inteligência artificial]),s("ai-declaration"))
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References],[Referências]))
      render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:6pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind{
      if has(s("author-bio")){field(tr([Acerca de los autores],[About the authors],[Sobre os autores]),s("author-bio"))}
      if has(s("author-contacts")){
        if mode=="complete"{pagebreak(weak:true);authorfile()}
        else{block(width:100%)[#tr("Los datos privados de contacto se incluyen en «Información de autoría».","Private contact details are in Author information.","Os dados privados de contato estão em «Informações de autoria».")]}
      }
    }
  }
}

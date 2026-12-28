#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-MX").split("-").first()
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"main")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:23pt,below:12pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong(it.body). ]
  show heading.where(level:5):it=>[#strong(emph(it.body)). ]
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],[Quadro]))
  show figure.where(kind:image):set figure(supplement:tr([Gráfica],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
  let titles()={
    let eng=if lang=="en"{m("title")}else{m("title_en")}
    let spa=if lang=="es"{m("title")}else{m("title_es")}
    let por=if lang=="pt"{m("title")}else{m("title_pt")}
    title(eng)
    if spa!=eng{title(spa)}
    if por!=eng and por!=spa{title(por)}
    if not has(eng) and not has(spa) and not has(por){title(m("title"))}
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
    let en-ab=if lang=="en"{merge(s("abstract"),s("abstract-en"))}else{s("abstract-en")}
    let es-ab=if lang=="es"{merge(s("abstract"),s("abstract-es"))}else{s("abstract-es")}
    let en-keys=if lang=="en"{(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()}else{m("keywords_en_list",default:())}
    let es-keys=if lang=="es"{(m("keywords_list",default:()).join(", "),m("keywords_es")).filter(has).dedup().join(", ")}else{m("keywords_es")}
    field([Abstract],if has(en-ab){text(lang:"en",en-ab)})
    if has(en-keys){block(width:100%)[#emph[Keywords:] #en-keys.join(", ")]}
    field([Resumen],if has(es-ab){text(lang:"es",es-ab)})
    if has(es-keys){block(width:100%)[#emph[Palabras clave:] #es-keys]}
    if lang=="pt"{
      field([Resumo],merge(s("abstract"),s("abstract-pt")))
      if has(m("keywords_list",default:())){block(width:100%)[#emph[Palavras-chave:] #m("keywords_list",default:()).join(", ")]}
    }else if has(s("abstract-pt")){field([Resumo],text(lang:"pt",s("abstract-pt")))}
    if has(m("jel_codes")){block(width:100%)[#emph[#tr("Clasificación JEL","JEL classification","Classificação JEL"):] #m("jel_codes")]}
  }
  let letter()=if not blind{
    titles()
    people-info()
    field(tr([Carta al Consejo Directivo],[Cover letter to the Editorial Board],[Carta ao Conselho Diretivo]),s("cover-letter"))
    field(tr([Datos de contacto],[Contact details],[Dados de contato]),s("author-contacts"))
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
  if mode=="cover-letter"{
    if blind{titles()}else{letter()}
  }else{
    titles()
    people-info()
    front()
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("tables")
    s("figures")
    if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias bibliográficas],[References],[Referências bibliográficas]))
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind and (has(s("cover-letter")) or has(s("author-contacts"))){
      if mode=="complete"{pagebreak(weak:true);letter()}
      else{block(width:100%)[#tr("La carta y los datos de contacto se incluyen en la exportación «Carta de presentación».","The cover letter and contact details are included in the cover letter export.","A carta e os dados de contato estão na exportação «Carta de apresentação».")]}
    }
  }
}

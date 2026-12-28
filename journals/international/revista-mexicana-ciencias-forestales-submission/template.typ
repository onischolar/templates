#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    p.words
    if p.above{p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{block(width:100%,above:4pt,align(center,text(size:12pt,p.note)))}
    p.footnotes
  })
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
  set text(font:("Verdana",)+latin-sans,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading:set align(center)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:13pt)
  show heading.where(level:4):set text(size:12pt)
  show heading.where(level:5):set text(size:12pt,style:"italic")
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],[Quadro]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(center)
  show figure.caption:set text(weight:"bold",size:12pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,text(size:14pt,weight:"bold",t)))}
  let titles()={
    title(m("title"))
    let alt=if lang=="en"{m("title_es")}else{m("title_en")}
    if alt!=m("title"){title(alt)}
    if m("title_pt") not in (m("title"),alt){title(m("title_pt"))}
  }
  let field(label,value)=if has(value){block(width:100%,sticky:true,above:8pt,below:4pt,strong(label));value;parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let people-info()=if people.len()>0{
    set par(first-line-indent:0pt)
    for a in people{
      [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in people{
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){[#tr("Autor para correspondencia","Corresponding author","Autor correspondente"): #a.email];parbreak()}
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
    field([Resumen:],if has(es-ab){text(lang:"es",es-ab)})
    if has(es-keys){block(width:100%)[#strong[Palabras clave:] #es-keys.split(", ").sorted().join(", ")]}
    field([Abstract:],if has(en-ab){text(lang:"en",en-ab)})
    if has(en-keys){block(width:100%)[#strong[Key words:] #en-keys.join(", ")]}
    field([Resumo:],if has(pt-ab){text(lang:"pt",pt-ab)})
    if has(pt-keys){block(width:100%)[#strong[Palavras-chave:] #pt-keys]}
  }
  let authorfile()=if not blind{
    titles()
    people-info()
    field(tr([Carta de originalidad],[Originality letter],[Carta de originalidade]),s("cover-letter"))
    field(tr([Cesión de derechos patrimoniales],[Copyright transfer],[Cessão de direitos]),s("copyright-transfer"))
    field(tr([Contribución por autor],[Author contributions],[Contribuição por autor]),s("contributions"))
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
  else{
    titles()
    people-info()
    front()
    s("body")
    s("tables")
    s("figures")
    if not blind{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))}
    field(tr([Conflicto de intereses],[Conflict of interest],[Conflito de interesses]),s("conflict-of-interest"))
    if not blind{field(tr([Contribución por autor],[Author contributions],[Contribuição por autor]),s("contributions"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References],[Referências]))
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
    }
    appendix()
    if not blind{
      if mode=="complete"{if people.len()>0 or has(s("cover-letter")) or has(s("copyright-transfer")){pagebreak(weak:true);authorfile()}}
      else if has(s("cover-letter")) or has(s("copyright-transfer")){block(width:100%)[#tr("La información complementaria se incluye en la exportación «Información de autoría y envío».","The supplementary author and submission information is in the Author and submission information export.","Os dados complementares estão na exportação de informações de autoria e envio.")]}
    }
  }
}

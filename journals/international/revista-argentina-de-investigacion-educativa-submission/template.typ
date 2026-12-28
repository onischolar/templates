#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang",default:"es-AR").split("-").first()
  let tr(es,pt)=if lang=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_mode",default:"manuscript")
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:0.5in,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show quote.where(block:true):set text(style:"normal")
  show quote.where(block:true):set par(first-line-indent:0pt)
  show quote.where(block:true):it=>block(width:100%,above:20.7pt,below:20.7pt,inset:(left:0.5in))[#it.body]
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Tabela]))
  set figure(gap:5pt)
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let title(t)=if has(t){block(width:100%,sticky:true,align(center,t))}
  let titles()={title(m("title"));title(m("title_en"))}
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let capwords(ks)=ks.map(k=>{let c=k.clusters();if c.len()>0{upper(c.first())+c.slice(1).join("")}else{k}}).join(", ")
  let identity()=if not blind{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,breakable:false,{
        a.name
        parbreak()
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){u.name;parbreak()}}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
        if has(a.at("email",default:"")){a.email;parbreak()}
      })
    }
    field(tr([Breve currículum],[Breve currículo]),s("author-bio"))
    field(tr([Conflicto de intereses],[Conflito de interesses]),s("conflict-of-interest"))
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    field(tr([Resumen],[Resumo]),s("abstract"))
    let keys=m("keywords_list",default:())
    if keys.len()>0{block(width:100%)[#tr("Palabras clave","Palavras-chave"): #capwords(keys)]}
    field([Abstract],if has(s("abstract-en")){text(lang:"en",s("abstract-en"))})
    let ke=m("keywords_en_list",default:())
    if ke.len()>0{block(width:100%)[Keywords: #capwords(ke)]}
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>[#tr([Anexo],[Apêndice]) #numbering("A.1",..n.pos())],supplement:tr([Anexo],[Apêndice]))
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
  if mode=="cover"{titles();identity()}
  else{
    if not blind and (people.len()>0 or has(s("author-bio")) or has(s("conflict-of-interest"))){
      titles()
      identity()
      if has(s("body")) or has(s("abstract")) or has(s("abstract-en")){pagebreak(weak:true);titles()}
    }else{titles()}
    abstracts()
    s("body")
    if not blind{field(tr([Agradecimientos],[Agradecimentos]),s("acknowledgements"))}
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[Referências]))
      render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
    }
    appendix()
  }
}

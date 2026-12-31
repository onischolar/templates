#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="pt"{pt}else if lang=="es"{es}else{en}
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  show: oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    if p.kind in (table,image) and p.note==none{block(above:5pt,align(left,text(size:11pt,tr([Fonte não informada.],[Source not provided.],[Fuente no indicada.]))))}
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show quote.where(block:true):set block(inset:(left:4cm,right:0pt))
  let title(v)=if has(v){block(width:100%,align(center,strong(v)))}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let notice(v)=block(width:100%,text(style:"italic",v))
  let abstract-block(lc)={
    let a=if lc==lang and has(s("abstract")){s("abstract")}else{s("abstract-"+lc)}
    let t=if lc==lang{meta.title}else{g("title_"+lc)}
    let kw=if lc==lang{meta.keywords_list.join("; ")}else{g("keywords_"+lc)}
    if has(t) or has(a) or has(kw){
      title(t)
      if has(a){heading(numbering:none,if lc=="pt"{[Resumo]}else if lc=="es"{[Resumen]}else{[Abstract]});a}
      if lc==lang and has(s("abstract")) and has(s("abstract-"+lc)) and s("abstract")!=s("abstract-"+lc){
        notice(tr([Resumo adicional no mesmo idioma:],[Additional abstract in the same language:],[Resumen adicional en el mismo idioma:]))
        s("abstract-"+lc)
      }
      if has(kw){block(width:100%)[#strong(if lc=="pt"{[Palavras-chave:]}else if lc=="es"{[Palabras clave:]}else{[Keywords:]}) #kw]}
    }
  }
  let identity()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)
        #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
        #if has(a.at("email",default:"")){linebreak();a.email}]
    }
  }
  let cover()={
    title(tr([Carta à Editora-chefe],[Cover letter],[Carta a la editora]))
    abstract-block(lang)
    for lc in ("pt","en","es"){if lc!=lang{abstract-block(lc)}}
    if named{
      identity()
      if has(g("preprint_url")){block([*Preprint:* #g("preprint_url")])}
      sec("author-bio",tr([Dados biográficos],[Author biographies],[Biografías]))
      sec("author-note",tr([Nota de autoria],[Author note],[Nota de autoría]))
      sec("cover-letter",tr([Apresentação],[Cover letter],[Presentación]))
      sec("responses-to-reviewers",tr([Respostas aos pareceres],[Responses to reviewers],[Respuestas a revisores]))
      sec("author-contributions",tr([Contribuições],[Author contributions],[Contribuciones]))
      sec("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
      sec("funding",tr([Financiamento],[Funding],[Financiación]))
    }
  }
  if mode=="cover"{cover();return}
  abstract-block(lang)
  if named{identity()}
  if mode=="complete"{for lc in ("pt","en","es"){if lc!=lang{abstract-block(lc)}}}
  else if ("pt","en","es").any(lc=>lc!=lang and (has(s("abstract-"+lc)) or has(g("title_"+lc)) or has(g("keywords_"+lc)))){
    notice(tr([Os resumos e títulos em outros idiomas estão na exportação da carta à editora.],[Translated titles and abstracts are included in the Cover letter export.],[Los títulos y resúmenes traducidos figuran en la exportación de la carta a la editora.]))
  }
  {
    set par(first-line-indent:(amount:1.25cm,all:true))
    s("body")
  }
  s("tables");s("figures")
  if has(s("appendix")){
    let material=s("appendix")
    let parts=if material.has("children"){material.children}else{(material,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix],[Apéndice]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:15.6pt,below:8.7pt,sticky:true,strong([#tr([Apêndice],[Appendix],[Apéndice]) #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Conflicts of interest],[Conflictos de intereses]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
  sec("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
  sec("supplementary",tr([Material suplementar],[Supplementary material],[Material suplementario]))
  if mode=="complete"{if named{cover()}}
  else if named and (has(s("cover-letter")) or has(s("author-contributions")) or has(s("funding")) or has(s("acknowledgements")) or has(s("author-bio")) or has(s("responses-to-reviewers"))){notice(tr([As informações da autoria e a carta estão na exportação da carta à editora.],[Author details and the letter are in the Cover letter export.],[Los datos de autoría y la carta están en la exportación de la carta a la editora.]))}
  if has(s("bibliography")){
    heading(numbering:none,tr([Bibliografia],[Bibliography],[Bibliografía]))
    set par(justify:false)
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)
  }
}

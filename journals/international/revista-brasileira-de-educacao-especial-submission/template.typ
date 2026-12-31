#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(quote-inset: (left: 1.27cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(pt,en,es,fr)=if lang=="pt"{pt}else if lang=="es"{es}else if lang=="fr"{fr}else{en}
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:24pt,below:10pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:10pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:10pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show:oni-figures
  set figure(gap:6pt)
  set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[#strong[#c.supplement #c.counter.display(c.numbering)]#linebreak()#emph(c.body)]))
  show figure:set block(above:10pt,below:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)

  show quote.where(block:true):set par(leading:1.8pt,spacing:10pt)
  let notice(x)=block(width:100%,text(style:"italic",x))
  let title(x)=if has(x){block(width:100%,sticky:true,align(left,strong(x)))}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let identity()=if named{
    for a in authors{
      block(width:100%,align(right,[#strong(a.name)
        #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
        #if has(a.at("email",default:"")){linebreak();a.email}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}]))
    }
  }
  let cover(copyright:false)={
    title(if copyright{tr([Carta de cessão de direitos autorais],[Copyright assignment],[Cesión de derechos de autor],[])}else{tr([Ofício de encaminhamento],[Cover letter],[Carta de presentación],[])})
    title(meta.title)
    if named{
      identity()
      if copyright{
        sec("copyright",tr([Cessão de direitos],[Copyright assignment],[Cesión de derechos],[]))
        sec("author-contributions",tr([Contribuição dos autores],[Author contributions],[Contribuciones],[]))
        sec("originality",tr([Originalidade],[Originality],[Originalidad],[]))
      }else{
        sec("cover-letter",tr([Ofício],[Letter],[Carta],[]))
        sec("ethics",tr([Ética],[Ethics],[Ética],[]))
        sec("funding",tr([Subvenção],[Funding],[Financiación],[]))
        sec("open-science",tr([Ciência aberta],[Open Science],[Ciencia abierta],[]))
      }
      for a in authors{block(width:100%,above:24pt)[#line(length:50%)#linebreak()#a.name]}
    }
  }
  let abstracts()={
    for lc in ("pt","en",lang,"es").dedup(){
      let a=if lc==lang and has(s("abstract")){s("abstract")}else{s("abstract-"+lc)}
      let kw=if lc==lang{meta.keywords_list.join(". ")}else{g("keywords_"+lc)}
      if has(a) or has(kw){
        block(width:100%,text(size:10pt)[#strong(if lc=="pt"{[RESUMO:]}else if lc=="en"{[ABSTRACT:]}else{[RESUMEN:]}) #a])
        if has(kw){block(width:100%,text(size:10pt)[#strong(if lc=="pt"{[PALAVRAS-CHAVE:]}else if lc=="en"{[KEYWORDS:]}else{[PALABRAS CLAVE:]}) #kw])}
        if lc==lang and has(s("abstract")) and has(s("abstract-"+lc)) and s("abstract")!=s("abstract-"+lc){s("abstract-"+lc)}
      }
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([Referências],[References],[Referencias],[Références]))
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:10pt,hanging-indent:1.27cm)
  }
  let appendix()=if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix],[Apéndice],[Annexe]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:24pt,below:10pt,sticky:true,strong([#tr([Apêndice],[Appendix],[Apéndice],[Annexe]) #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  let front()={
    block(width:100%,sticky:true,text(size:10pt,style:"italic",grid(columns:(1fr,1fr),g("short_title"),align(right,g("article_type")))))
    title(meta.title)
    for lc in ("pt","en","es"){if lc!=lang{title(g("title_"+lc))}}
  }
  if mode=="cover"{cover();return}
  if mode=="copyright"{cover(copyright:true);return}
  front()
  if named{identity();sec("qualifications",tr([Titulação],[Qualifications],[Titulación],[]))}
  if mode=="title"{return}
  if named{
    sec("funding",tr([Subvenção],[Funding],[Financiación],[]))
    if mode=="complete"{sec("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos],[]))}
    else if has(s("acknowledgements")){notice(tr([Os agradecimentos são incluídos após a aprovação; consulte a prova completa.],[Acknowledgments are included after acceptance; see the complete proof.],[Los agradecimientos se incluyen tras la aceptación; consulte la prueba completa.],[]))}
  }
  abstracts()
  {set par(first-line-indent:(amount:1.27cm,all:true));oni-run-in-headings(s("body"));s("tables");s("figures")}
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos],[]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Competing interests],[Conflictos de intereses],[]))
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética],[]))
  sec("ai-use",tr([Uso de IA],[AI use],[Uso de IA],[]))
  sec("supplementary",tr([Material suplementar],[Supplementary material],[Material suplementario],[]))
  refs()
  appendix()
  if mode=="complete" and named{
    pagebreak(weak:true);cover();pagebreak(weak:true);cover(copyright:true)
    sec("author-bio",tr([Biografia],[Biography],[Biografía],[]))
  }else if named and ("cover-letter","copyright","originality","author-contributions","open-science","author-bio").any(k=>has(s(k))){
    notice(tr([As declarações de autoria e documentos assinados estão nas exportações de carta e cessão de direitos ou na prova completa.],[Author declarations and signed documents are in the cover letter, copyright assignment or complete proof exports.],[Las declaraciones y documentos firmados se encuentran en la carta, cesión de derechos o prueba completa.],[]))
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="pt"{pt}else if lang=="es"{es}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let notice(x)=block(width:100%,text(style:"italic",x))
  let title(x,n:16pt)=if has(x){block(width:100%,align(center,text(size:n,weight:"bold",x)))}
  title(meta.title)
  let sec-lang=if lang=="en"{"pt"}else{"en"}
  title(g("title_"+sec-lang),n:13pt)
  if named{
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(has).dedup()
    let index(a)=a.affiliation_list.map(u=>units.position(x=>x==u.name)).filter(x=>x!=none).map(i=>str(i+1)).dedup().join(",")
    block(width:100%,align(center,authors.map(a=>[#a.name#if has(index(a)) or a.at("corresponding",default:false){super([#index(a)#if a.at("corresponding",default:false){[\*]}])}]).join(", ")))
    for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
    for a in authors{
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){block(width:100%,align(center,[\* #a.email]))}
      if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
    }
  }
  sec("abstract",tr([Resumo],[Abstract],[Resumen]))
  if meta.keywords_list.len()>0{block(width:100%)[#strong(tr([Palavras-chave:],[Keywords:],[Palabras clave:])) #meta.keywords_list.join("; ")]}
  let ab=if sec-lang=="en"{[Abstract]}else{[Resumo]}
  let kw=if sec-lang=="en"{[Keywords:]}else{[Palavras-chave:]}
  sec("abstract-"+sec-lang,ab)
  if has(g("keywords_"+sec-lang)){block(width:100%)[#strong(kw) #g("keywords_"+sec-lang)]}
  for lc in ("pt","en").filter(x=>x!=sec-lang and x!=lang){
    if has(s("abstract-"+lc)) or has(g("title_"+lc)){title(g("title_"+lc),n:13pt);sec("abstract-"+lc,if lc=="pt"{[Resumo]}else{[Abstract]})}
    if has(g("keywords_"+lc)){block(width:100%)[#strong(if lc=="pt"{[Palavras-chave:]}else{[Keywords:]}) #g("keywords_"+lc)]}
  }
  if has(s("abstract-"+lang)){notice(tr([Resumo adicional no mesmo idioma:],[Additional abstract in the same language:],[Resumen adicional en el mismo idioma:]));s("abstract-"+lang)}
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
  if named{
    sec("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
    sec("funding",tr([Financiamento],[Funding],[Financiación]))
    sec("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones]))
    sec("cover-letter",tr([Carta de apresentação],[Cover letter],[Carta de presentación]))
  }
  let data=if named{s("data-availability")}else{s("anonymous-data-availability")}
  if has(s("body")) or has(data){
    heading(numbering:none,tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
    if has(data){data}else{notice(tr([Declaração não preenchida.],[Statement not provided.],[Declaración no indicada.]))}
  }
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Competing interests],[Conflictos de intereses]))
  sec("supplementary",tr([Material suplementar],[Supplementary material],[Material suplementario]))
  if has(s("body")) or has(s("ai-use")){
    heading(numbering:none,tr([Uso de inteligência artificial],[Use of artificial intelligence],[Uso de inteligencia artificial]))
    if has(s("ai-use")){s("ai-use")}else{notice(tr([Declaração não preenchida.],[Statement not provided.],[Declaración no indicada.]))}
  }
  if has(s("bibliography")){
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="es"{es}else if lang=="en"{en}else{pt}
  let named=not meta.is_blind
  let mode=get("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:30mm),numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:12.5mm,all:true),justify:true)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(width:100%,above:15pt,below:8.7pt,sticky:true)
  show heading.where(level:1): set align(center)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): h=>[#strong(h.body). ]
  show heading.where(level:5): h=>[#strong(emph(h.body)). ]
  show heading.where(level:4).or(heading.where(level:5)):set block(above:0pt,below:0pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:linebreak())
  show figure.caption:set block(width:100%,above:8pt,below:4pt,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption:set align(left)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show: oni-figures.with(layout:p=>{
    p.captions
    p.body
    if p.note!=none{block(width:100%,above:5pt,align(left,p.note))}
    else{block(width:100%,above:5pt,align(left,text(style:"italic",tr([Fonte: indique a fonte da ilustração antes da submissão.],[Source: declare the source of this illustration before submission.],[Fuente: indique la fuente de la ilustración antes de la presentación.]))))}
    p.footnotes
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let heading-label(t)=heading(numbering:none,t)
  let section(k,t)=if has(s(k)){heading-label(t);s(k)}
  let title(t)=if has(t){block(width:100%,above:11pt,below:9pt,sticky:true,align(center,strong(t)))}
  let people()=if authors.len()>0{
    set par(first-line-indent:0pt,justify:false)
    for a in authors{
      block(strong(a.name))
      for inst in a.at("affiliation_list",default:()){
        if has(inst.at("name",default:"")){block(inst.name)}
      }
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
  }
  let words(code)=if code==lang{meta.keywords_list.join("; ")}
  else if code=="en"{meta.keywords_en_list.join("; ")}
  else{get("keywords_"+code)}
  let abstract(code)={
    let t=if code==lang{meta.title}else{get("title_"+code)}
    let ab=if code==lang{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let key=words(code)
    if has(t)or has(ab)or has(key){
      set text(lang:code)
      title(t)
      if code==lang and named{people()}
      if has(ab){
        heading-label(if code=="pt"{[Resumo]}else if code=="es"{[Resumen]}else{[Abstract]})
        ab
      }
      if has(key){
        block(width:100%,above:9pt,below:6pt)[#strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else{[Keywords:]}) #key]
      }
    }
  }
  let fronts()={
    abstract(lang)
    for code in ("pt","en","es").filter(x=>x!=lang){abstract(code)}
  }
  let declarations(include-ack:true)={
    heading-label(tr([Informações de submissão],[Submission information],[Información de envío]))
    title(meta.title)
    if named{
      people()
      section("correspondence",tr([Autor correspondente],[Corresponding author],[Autor de correspondencia]))
      section("author-contributions",tr([Contribuição de autoria (CRediT)],[Author contributions (CRediT)],[Contribución de autoría (CRediT)]))
      section("funding",tr([Financiamento],[Funding],[Financiación]))
      if include-ack{section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))}
    }
    section(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Competing interests],[Conflictos de intereses]))
    section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
    section(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
    section("ai-use",tr([Uso de inteligência artificial],[AI use],[Uso de inteligencia artificial]))
    section("open-science",tr([Ciência aberta],[Open science],[Ciencia abierta]))
  }
  let refs()=if has(s("bibliography")){
    heading-label(tr([Referências],[References],[Referencias]))
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)
  }
  if mode=="metadata"{declarations();return}
  fronts()
  if has(s("body")){oni-run-in-headings(s("body"))}
  s("figures")
  s("tables")
  if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(cuts.len(),1)){
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        let letter=numbering("A",i+1)
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix],[Apéndice]))
        show heading.where(level:1): h=>block(width:100%,sticky:true,strong[#tr([Apêndice],[Appendix],[Apéndice]) #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[#tr([Material adicional],[Additional material],[Material adicional])]}
        pieces.slice(begin,end).join()
      }
    }
  }
  if named{section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))}
  if mode=="complete"{pagebreak(weak:true);declarations(include-ack:false)}
  else if (named and ("correspondence","author-contributions","funding","competing-interests","data-availability","ethics").any(k=>has(s(k)))) or ("anonymous-competing-interests","anonymous-data-availability","anonymous-ethics","ai-use","open-science").any(k=>has(s(k))){
    block(width:100%,above:12pt,text(style:"italic",tr([As declarações de submissão estão em Informações de submissão.],[Submission declarations are in the Submission information export.],[Las declaraciones están en la exportación Información de envío.])))
  }
  refs()
}

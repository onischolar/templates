#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es,..rest)=if lang=="en"{en}else if lang=="es"{es}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:19.05mm,right:19.05mm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=1.65pt
  set par(leading:lead,spacing:lead+12pt,first-line-indent:(amount:10mm,all:true),justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading:set text(font:("Arial",)+latin-sans,size:14pt,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(size:11pt,style:"italic")
  
  show quote.where(block:true):q=>block(width:100%,inset:(left:12.7mm),above:12pt,below:12pt,{
    set par(first-line-indent:0pt,leading:1.65pt,spacing:3pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:3pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[ – ])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
    let caption=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{" - "}else{[]})+(if p.title!=none{p.title}else{[]})
    let label()=if caption!=[]{block(width:100%,above:6pt,below:4pt,sticky:true,align(center,caption))}
    if p.above{label();p.body}else{p.body;label()}
    if p.translated!=none{block(width:100%,above:4pt,align(center,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(center,p.note))}
    else{block(width:100%,above:4pt,align(center,emph(tr([Informe a fonte dos dados.],[Specify the data source.],[Indique la fuente de los datos.]))))}
    p.footnotes
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:3pt,justify:false)
  let section(k,t)=if has(s(k)){heading(t);s(k)}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let title(t,main:false)=if has(t){block(width:100%,above:8pt,below:8pt,sticky:true,align(left,par(justify: false, first-line-indent: 0pt, text(font:if main{("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif},size:if main{15pt}else{13pt},weight:if main{"bold"}else{"regular"},t))))}
  let people()=if named{
    set par(first-line-indent:0pt,leading:2pt,spacing:3pt,justify:false)
    for a in authors{
      block(width:100%,[#text(font:("Arial",)+latin-sans,size:12pt,weight:"bold",a.name)#if a.at("affiliation_list",default:()).len()>0{footnote([#for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){u.name;[. ]}}])}])
      if has(a.at("orcid",default:"")){block(text(font:("Arial",)+latin-sans,size:9pt,[ORCID: #a.orcid]))}
      if has(a.at("email",default:"")){block(text(size:9pt,a.email))}
    }
  }
  let abstract(code,main:false,with-title:true)={
    let t=if main{meta.title}else{g("title_"+code)}
    let ab=if main{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let keys=if main{meta.keywords_list.join("; ")}else if code=="en"{meta.keywords_en_list.join("; ")}else{g("keywords_"+code)}
    if has(t)or has(ab)or has(keys){
      set text(lang:code)
      if with-title{title(t,main:main)}
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:0.15em,spacing:4pt,justify:true)
      grid(columns:(67%,1fr),gutter:8pt,align:left+top,
        [#text(font:("Arial",)+latin-sans,size:11pt,if code=="pt"{[RESUMO:]}else if code=="es"{[RESUMEN:]}else{[ABSTRACT:]}) #parbreak() #ab],
        [#text(font:("Arial",)+latin-sans,size:11pt,if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras-clave:]}else{[Keywords:]}) #parbreak() #keys]
      )
    }
  }
  let fronts()={
    let kind=tr([ARTIGO],[ARTICLE],[ARTÍCULO])
    if g("article_type")=="review"{kind=tr([REVISÃO],[REVIEW],[REVISIÓN])}
    if g("article_type")=="discussion"{kind=tr([DISCUSSÃO],[DISCUSSION],[DISCUSIÓN])}
    if has(meta.title)or has(s("abstract")){
      align(right,text(font:("Arial",)+latin-sans,size:11pt,weight:"bold",kind))
      grid(columns:(24mm,1fr),gutter:5pt,align:left+top,
        image("journal-logo.png",width:24mm,alt:"Ensaio Pesquisa em Educação em Ciências"),
        [#title(meta.title,main:true)#if named{people()}]
      )
    }
    abstract(lang,main:true,with-title:false)
    for code in ("es","en","pt").filter(x=>x!=lang){abstract(code)}
    if has(s("abstract")) or has(s("abstract-en")) or has(s("abstract-es")) or has(s("abstract-pt")){line(length:100%,stroke:.75pt)}
  }
  let back-heading(t)={
    show heading:set text(font:("Times New Roman",)+latin-serif,size:13pt,weight:"bold")
    heading(t)
  }
  let refs()=if has(s("bibliography")){
    back-heading(tr([Referências Bibliográficas],[References],[Referencias bibliográficas]))
    set par(first-line-indent:0pt,justify:false,leading:1.65pt,spacing:5pt)
    render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:5pt,hanging-indent:0pt)
  }
  let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let chunks(c)=if not has(c){()}else{
    let out=()
    let run=[]
    for el in c.at("children",default:(c,)){
      if el.func()==parbreak or artwork-node(el){
        if has(run){out+=((body:run,art:false),);run=[]}
        if artwork-node(el){out+=((body:el,art:true),)}
      }else{run+=el}
    }
    if has(run){out+=((body:run,art:false),)}
    out
  }
  let references(c)={
    if c.func()==ref{return(c.target,)}
    if c.has("children"){return c.children.map(references).flatten()}
    if c.has("body"){return references(c.body)}
    if c.has("child"){return references(c.child)}
    ()
  }
  let inline-artwork(c)=context{
    let primary=chunks(c)
    let external=("tables","figures").map(k=>chunks(s(k))).flatten()
    if external.len()==0 and not primary.any(x=>x.art){c;return}
    let records=primary+external
    let observed=query(<bh-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bh-inline-art>])}
        f
      }
      records.at(i).body
      parbreak()
    }
    for i in range(primary.len()){
      if destinations.at(i)==none{emit(i)}
      for k in range(records.len()).filter(k=>destinations.at(k)==i){emit(k)}
    }
    for i in range(primary.len(),records.len()).filter(i=>destinations.at(i)==none){emit(i)}
  }

  let appendices()=if has(s("appendix")){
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
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix],[Apéndice],[Annexe]))
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#tr([Apêndice],[Appendix],[Apéndice],[Annexe]) #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[#tr([Material adicional],[Additional material],[Material adicional],[Matériel supplémentaire])]}
        pieces.slice(begin,end).join()
      }
    }
  }
  let safe(k,t)=section(if named{k}else{"anonymous-"+k},t)
  let declarations(private:true)={
    if named and private{
      section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de autoría]))
      section("author-responsibility",tr([Responsabilidade dos autores],[Author responsibility],[Responsabilidad de los autores]))
    }
    safe("ethics",tr([Ética],[Ethics],[Ética]))
    safe("data-availability",tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
    safe("conflicts",tr([Conflitos de interesse],[Competing interests],[Conflictos de intereses]))
    section("open-science",tr([Ciência aberta],[Open science],[Ciencia abierta]))
    section("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
  }
  let title-sheet()={
    title(meta.title,main:true)
    if lang!="en"{title(g("title_en"))}
    if named{people()}
  }
  let cover(include-funding:true)={
    heading(tr([Carta de apresentação],[Cover letter],[Carta de presentación]))
    title(meta.title,main:true)
    if named{people();section("cover-letter",tr([Carta],[Letter],[Carta]))}
    declarations()
    if named and include-funding{section("funding",tr([Financiamento],[Funding],[Financiación]))}
  }
  if mode=="title"{title-sheet();return}
  if mode=="cover"{cover();return}
  fronts()
  inline-artwork(s("body"))
  appendices()
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    back-heading(tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){s("funding")}
  }
  if mode=="complete"{
    refs()
    pagebreak(weak:true)
    cover(include-funding:false)
  }else{
    if (named and ("author-contributions","author-responsibility","cover-letter","ethics","data-availability","conflicts").any(k=>has(s(k)))) or ("anonymous-ethics","anonymous-data-availability","anonymous-conflicts","open-science","ai-use").any(k=>has(s(k))){
      block(emph(tr([As declarações de submissão estão na exportação Carta de apresentação.],[Submission declarations are in the Cover letter export.],[Las declaraciones de envío están en la exportación Carta de presentación.])))
    }
    refs()
  }
}

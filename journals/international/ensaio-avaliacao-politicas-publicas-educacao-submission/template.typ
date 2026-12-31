#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let lang=meta.lang_code
  let tr(pt,en,es,fr)=if lang=="en"{en}else if lang=="es"{es}else if lang=="fr"{fr}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(leading:lead,spacing:lead,first-line-indent:(amount:12.5mm,all:true),justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular",style:"normal")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:16pt,below:9pt,sticky:true)
  
  show quote.where(block:true):q=>block(width:100%,inset:(left:40mm),above:12pt,below:12pt,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:2pt)
    q.body
    if q.attribution != none { align(right,[— #q.attribution]) }
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla],[Tableau]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura],[Figure]))
  set figure.caption(position:top,separator:[. ])
  show:oni-figures.with(layout:p=>{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
    if p.number!=none or p.title!=none{
      let caption=(if p.number!=none{p.number}else{[]})+(if p.number!=none and p.title!=none{[. ]}else{[]})+(if p.title!=none{p.title}else{[]})
      block(width:100%,above:9pt,below:4pt,sticky:true,align(left,caption))
    }
    p.body
    if p.translated!=none{block(width:100%,above:4pt,p.translated)}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    else{block(width:100%,above:4pt,emph(tr([Informe a fonte dos dados.],[Specify the data source.],[Indique la fuente de los datos.],[Indiquez la source des données.])))}
    p.footnotes
  })
  let section(k,t)=if has(s(k)){heading(t);s(k)}
  let title(t)=if has(t){block(width:100%,above:10pt,below:10pt,sticky:true,align(center,t))}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let people()=if named{
    set par(leading:1.8pt,spacing:3pt,justify:false)
    for a in authors{
      block(strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if has(a.at("email",default:"")){block(a.email)}
    }
  }
  let abstract(code,main:false)={
    let t=if main{meta.title}else{g("title_"+code)}
    let ab=if main{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let keys=if main{meta.keywords_list.join("; ")}else if code=="en"{meta.keywords_en_list.join("; ")}else{g("keywords_"+code)}
    if has(t)or has(ab)or has(keys){
      set text(lang:code)
      set par(leading:1.8pt,spacing:5pt,first-line-indent:0pt)
      title(t)
      if main and named{people()}
      if has(ab){
        block(width:100%,above:8pt,below:3pt,sticky:true,if code=="pt"{[Resumo]}else if code=="es"{[Resumen]}else{[Abstract]})
        ab
      }
      if has(keys){block(width:100%,above:8pt,below:9pt)[#if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else if code=="fr"{[Mots-clés:]}else{[Keywords:]} #keys]}
    }
  }
  let fronts()={
    abstract(lang,main:true)
    for code in ("pt","en","es").filter(x=>x!=lang){abstract(code)}
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
  let refs()=if has(s("bibliography")){
    heading(tr([Referências],[References],[Referencias],[Références]))
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:5pt)
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:5pt)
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
        show heading.where(level:1):h=>block(width:100%,sticky:true,[#tr([Apêndice],[Appendix],[Apéndice],[Annexe]) #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[#tr([Material adicional],[Additional material],[Material adicional],[Matériel supplémentaire])]}
        pieces.slice(begin,end).join()
      }
    }
  }
  let safe(k,t)=section(if named{k}else{"anonymous-"+k},t)
  let metadata(include-ack:true)={
    heading(tr([Informações de submissão],[Submission information],[Información de envío],[Informations de soumission]))
    title(meta.title)
    if named{
      people()
      section("author-biographies",tr([Informações sobre os autores],[Author information],[Información sobre los autores],[Informations sur les auteurs]))
      section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de autoría],[Contributions des auteurs]))
      section("funding",tr([Financiamento],[Funding],[Financiación],[Financement]))
      if include-ack{section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos],[Remerciements]))}
    }
    safe("ethics",tr([Ética],[Ethics],[Ética],[Éthique]))
    safe("data-availability",tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos],[Disponibilité des données]))
    safe("conflicts",tr([Conflitos de interesse],[Competing interests],[Conflictos de interés],[Conflits d’intérêts]))
    section("open-science",tr([Ciência aberta],[Open science],[Ciencia abierta],[Science ouverte]))
    section("ai-use",tr([Uso de IA],[AI use],[Uso de IA],[Utilisation de l’IA]))
  }
  if mode=="metadata"{metadata();return}
  if g("article_type",d:"article")=="open-page"{block(width:100%,align(center,tr([Página Aberta],[Open Page],[Página Abierta],[Page ouverte])))}
  fronts()
  inline-artwork(s("body"))
  appendices()
  if named{section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos],[Remerciements]))}
  refs()
  if mode=="complete"{
    metadata(include-ack:false)
  }else{
    if named{
      section("author-biographies",tr([Informações sobre os autores],[Author information],[Información sobre los autores],[Informations sur les auteurs]))
      section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de autoría],[Contributions des auteurs]))
      section("funding",tr([Financiamento],[Funding],[Financiación],[Financement]))
    }
    safe("ethics",tr([Ética],[Ethics],[Ética],[Éthique]))
    safe("data-availability",tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos],[Disponibilité des données]))
    safe("conflicts",tr([Conflitos de interesse],[Competing interests],[Conflictos de interés],[Conflits d’intérêts]))
    section("open-science",tr([Ciência aberta],[Open science],[Ciencia abierta],[Science ouverte]))
    section("ai-use",tr([Uso de IA],[AI use],[Uso de IA],[Utilisation de l’IA]))
  }
}

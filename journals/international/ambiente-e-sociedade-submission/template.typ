#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="en"{en}else if lang=="es"{es}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let category=g("article_type",d:"article")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Georgia",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=8.4pt
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:lead,justify:true)
  
  set heading(numbering:none)
  show heading:set text(font:("Calibri",)+latin-sans,size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(size:12pt,style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:12.7mm),above:12pt,below:12pt,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[ – ])
  let alt-list(c)={
    if c==none{return ()}
    if c.func()==image{return(c.at("alt",default:none),)}
    let out=()
    if c.has("children"){for x in c.children{out+=alt-list(x)}}
    if c.has("body"){out+=alt-list(c.body)}
    out
  }
  show:oni-figures.with(layout:p=>{
    set align(left)
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:3.6pt,spacing:4pt,justify:false)
    if p.number!=none{block(width:100%,above:8pt,below:5pt,sticky:true,strong(p.number))}
    if p.title!=none{block(width:100%,below:4pt,sticky:true,emph(p.title))}
    if p.translated!=none{block(width:100%,below:4pt,sticky:true,p.translated)}
    if p.kind==table{context{
      if measure(p.body,width:159.2mm).height>235mm{block(emph(tr([A tabela excede uma página; divida-a antes de submeter.],[This table exceeds one page; divide it before submission.],[La tabla supera una página; divídala antes de enviar.])))}
    }}
    align(left,p.body)
    if p.note!=none{block(width:100%,above:5pt,p.note)}
    else{block(width:100%,above:5pt,emph(tr([Informe a fonte.],[Specify the source.],[Indique la fuente.])))}
    if p.kind==image{
      let cap=number-text(p.title)
      let vals=alt-list(p.body)
      let missing(x)=x==none or x=="" or x==cap
      let data=vals.filter(x=>not missing(x)).dedup()
      if data.len()>0{block(width:100%,above:4pt)[#tr([Descrição da imagem:],[Image description:],[Descripción de la imagen:]) #data.join("; ")]}
      if vals.len()==0 or vals.any(missing){block(width:100%,above:4pt,emph(tr([Acrescente uma descrição alternativa da imagem.],[Add an alternative description of the image.],[Añada una descripción alternativa de la imagen.])))}
    }
    p.footnotes
  })
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:10.4pt,spacing:5pt)
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let title(t)=if has(t){block(width:100%,above:6pt,below:10pt,sticky:true,align(center,text(font:("Calibri",)+latin-sans,size:18pt,weight:"bold",t)))}
  let people()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)]
      for u in a.affiliation_list{if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block(link("https://orcid.org/"+a.orcid))}
    }
    section("correspondence",tr([Correspondência],[Correspondence],[Correspondencia]))
  }
  let has-abstract(code,main:false)=has(if main{meta.title}else{g("title_"+code)}) or has(s("abstract-"+code)) or main and has(s("abstract"))
  let abs(code,main:false,with-title:true)={
    let t=if main{meta.title}else{g("title_"+code)}
    let a=if main{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let k=if main{meta.keywords_list.join("; ")}else if code=="en"{meta.keywords_en_list.join("; ")}else{g("keywords_"+code)}
    set text(lang:code)
    if with-title{title(t)}
    {
      set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt,justify:true)
      if has(a){block(width:100%)[#emph(strong(if code=="pt"{[Resumo:]}else if code=="es"{[Resumen:]}else{[Abstract:]})) #a]}
      if has(k){block(width:100%,above:8pt)[#emph(strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras-clave:]}else{[Keywords:]})) #k]}
    }
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    render-bib(s("bibliography"),size:12pt,leading:4.3pt,entry-spacing:9.3pt,hanging-indent:12.7mm)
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
    let observed=query(<bl-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bl-inline-art>])}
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

  let appendix-items(c)=if not has(c){()}else{
    let pieces=c.at("children",default:(c,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    range(calc.max(cuts.len(),1)).map(i=>{
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      (content:pieces.slice(begin,end).join(),add:cuts.len()==0)
    })
  }
  let appendix()={
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:tr([Apêndice],[Appendix],[Apéndice])))
    for (i,p) in items.enumerate(){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:p.caption)
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#p.caption #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if p.add{heading(level:1)[#tr([Material adicional],[Additional material],[Material adicional])]}
        p.content
      }
    }
  }
  let declarations()={
    if named{
      section("author-contributions",tr([Contribuição dos autores],[Author contributions],[Contribución de los autores]))
      section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
      section("funding",tr([Financiamento],[Funding],[Financiación]))
      section("open-science",tr([Ciência aberta],[Open science],[Ciencia abierta]))
      section("reviewers",tr([Avaliadores sugeridos],[Suggested reviewers],[Evaluadores sugeridos]))
    }
    section(if named{"conflicts"}else{"anonymous-conflicts"},tr([Conflitos de interesse],[Conflict of interest],[Conflicto de intereses]))
    section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
    section(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
    section("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
  }
  let authorship()={
    title(meta.title)
    people()
    declarations()
  }
  let supplement(with-refs:false)={
    section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))
    appendix()
    if with-refs{refs()}
  }
  
  if mode=="authorship"{authorship();return}
  if mode=="supplement"{supplement(with-refs:true);return}
    abs(lang,main:true)
  if named{people()}
  if has(s("body")) and category!="book"{pagebreak(weak:true)}
  {
    show heading:h=>{
      h
      if lower(number-text(h.body)) in ("método","métodos","material e métodos","metodologia","methods","materials and methods","method","metodología"){
        if has(s("ai-use")){block(width:100%,text(font:("Georgia",)+latin-serif,size:12pt,weight:"regular",style:"normal")[#strong(tr([Uso de IA:],[AI use:],[Uso de IA:])) #s("ai-use")])}
        let ethics=s(if named{"ethics"}else{"anonymous-ethics"})
        if has(ethics){block(width:100%,text(font:("Georgia",)+latin-serif,size:12pt,weight:"regular",style:"normal")[#strong(tr([Ética:],[Ethics:],[Ética:])) #ethics])}
      }
    }
    inline-artwork(s("body"))
  }
  context{
    if not query(heading).any(h=>lower(number-text(h.body)) in ("método","métodos","material e métodos","metodologia","methods","materials and methods","method","metodología")){
      section("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
      section(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
    }
  }
  if mode=="main"{context{
    if query(figure).filter(f=>f.kind in (image,table)).len()>5{
      block(emph(tr([O manuscrito excede cinco elementos gráficos; revise antes de submeter.],[The manuscript exceeds five graphic elements; revise before submission.],[El manuscrito supera cinco elementos gráficos; revise antes de enviar.])))
    }
  }}
  section("conclusions",tr([Conclusões],[Conclusions],[Conclusiones]))
    if has(s("book-reference")) or has(s("reviewed-author")){
    section("book-reference",tr([Livro resenhado],[Book reviewed],[Libro reseñado]))
    section("reviewed-author",tr([Autor da obra],[Author of reviewed book],[Autor de la obra]))
  }
  if mode=="main" and (has(s("appendix")) or has(s("supplementary-material"))){
    block(emph(tr([Os apêndices e o material suplementar estão na exportação Material suplementar.],[Appendices and supplementary material are in the Supplement export.],[Los apéndices y materiales complementarios se encuentran en la exportación Material complementario.])))
  }
  if mode=="main" and ("anonymous-conflicts","anonymous-data-availability").any(k=>has(s(k))){
    block(emph(tr([As declarações destinadas à revisão estão na exportação Autoria.],[Review-safe declarations are in the Authorship export.],[Las declaraciones para revisión se encuentran en la exportación Autoría.])))
  }
  if mode=="main" and named and ("author-contributions","acknowledgements","funding","open-science","conflicts","data-availability","reviewers").any(k=>has(s(k))){
    block(emph(tr([As informações complementares de autoria estão na exportação Autoria.],[Additional authorship information is in the Authorship export.],[La información adicional de autoría se encuentra en la exportación Autoría.])))
  }
  refs()
    let codes=if lang=="es"{("en","pt")}else if lang=="en"{("pt","es")}else{("en","es")}
  if codes.any(code=>has-abstract(code) or has(if code=="en"{meta.keywords_en_list}else{g("keywords_"+code)})){
    set page(margin:(top:25mm,bottom:25mm,left:30mm,right:30mm))
    for code in codes{
      if has-abstract(code) or has(if code=="en"{meta.keywords_en_list}else{g("keywords_"+code)}){
        pagebreak(weak:true)
        abs(code)
      }
    }
  }
  if mode=="complete"{
    if has(s("appendix")) or has(s("supplementary-material")){pagebreak(weak:true);supplement()}
    pagebreak(weak:true);authorship()
  }
}

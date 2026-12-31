#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(if meta.is_blind and k=="ai-use" {"ai-use-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="en"{en}else if lang=="es"{es}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[. ])
  show:oni-figures.with(layout:p=>{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let cap=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[. ]}else{[]})+if p.title!=none{p.title}else{[]}
    let title-line()=if has(cap){block(width:100%,above:6pt,below:4pt,sticky:true,align(left,cap))}
    if p.kind==table{title-line()}
    p.body
    if p.kind!=table{title-line()}
    if p.translated!=none{block(width:100%,above:4pt,align(left,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let people()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)]
      for u in a.affiliation_list{if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    if has(s("correspondence")){block(width:100%)[#strong(tr([Correspondência:],[Correspondence:],[Correspondencia:])) #s("correspondence")]}
  }
  let title(code,primary:false)={
    let t=if primary{meta.title}else{g("title_"+code)}
    if has(t){block(width:100%,above:6pt,below:8.7pt,sticky:true,align(center,text(weight:"bold",style:if primary{"normal"}else{"italic"},t)))}
  }
  let ai-abstract=if has(s("ai-use-abstract")){s("ai-use-abstract")}else{s("ai-use")}
  let ai-method=if has(s("ai-use")){s("ai-use")}else{s("ai-use-abstract")}
  let abstract(code,primary:false)={
    let a=if primary{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let specific=if code=="en"{meta.keywords_en_list}else{g("keywords_"+code).split(regex(";\\s*"))}
    let k=(if primary{meta.keywords_list+specific}else{specific}).filter(w=>w!="").dedup().join("; ")
    set text(lang:code)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:4pt)
    if has(a)or (primary and has(ai-abstract)){
      block(width:100%,above:8.7pt,below:4pt,sticky:true,strong(if code=="pt"{[Resumo]}else if code=="es"{[Resumen]}else{[Abstract]}))
      if has(a){a}
      if primary and has(ai-abstract){if has(a){[ ]};ai-abstract}
      parbreak()
    }
    if has(k){block(width:100%,above:8.7pt)[#strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else{[Keywords:]}) #k]}
  }
  let languages=if lang=="pt"{("pt","en","es")}else if lang=="en"{("en","pt","es")}else{("es","en","pt")}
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
    let observed=query(<bq-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bq-inline-art>])}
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
  let author-info()=if named{
    people()
    section("author-lattes",tr([Currículo Lattes],[Lattes CV],[Currículo Lattes]))
    section("author-qualifications",tr([Notas sobre os autores],[Author information],[Información sobre los autores]))
    section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de autoría]))
    section("funding",tr([Financiamento],[Funding],[Financiación]))
    section("acknowledgements",tr([Agradecimentos],[Acknowledgements],[Agradecimientos]))
  }
  let declarations()={
    section(if named{"conflicts"}else{"anonymous-conflicts"},tr([Conflitos de interesse],[Conflict of interest],[Conflictos de interés]))
    section(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
    section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
    if named{section("preprint",[Preprint])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    align(left,render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:0pt))
  }
  let supplement(with-refs:true)={
    section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))
    appendix()
    if with-refs{refs()}
  }
  let image-caption(x)={
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    if x.title!=none{
      block(width:100%,above:6pt,below:4pt,sticky:true)[#x.supplement #numbering(x.numbering,x.n). #x.title]
    }
    if x.translated!=none{block(width:100%,above:3pt,x.translated)}
    if x.note!=none{block(width:100%,above:3pt,x.note)}
    x.footnotes
  }
  let capture-image(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=f.counter.at(f.location()).first()
    let rec=(n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes)
    pdf.artifact([#metadata(rec)<ha-art>])
    if mode=="main"{
      block(width:100%,above:6pt,below:4pt,sticky:true,emph([#f.supplement #numbering(f.numbering,n) — #tr([arquivo de imagem na exportação Figuras.],[image file in the Figures export.],[archivo de imagen en la exportación Figuras.])]))
      image-caption(rec)
    }
  }
  let capture(c)={
    show figure.where(kind:image):capture-image
    c
  }
  let images()=context{
    for (i,x) in query(<ha-art>).map(v=>v.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      x.body
      image-caption(x)
      parbreak()
    }
  }
  let method-label=tr([Métodos],[Methods],[Métodos])
  let method-extra()=if has(ai-method){block(width:100%)[#strong(tr([Uso de IA:],[AI use:],[Uso de IA:])) #ai-method]}
  let with-method-add(c,extra,enabled)={
    if not enabled{return c}
    let plain(v)=if v.func()==text{v.text}else if v.has("children"){v.children.map(plain).join("")}else if v.has("body"){plain(v.body)}else{""}
    let match-methods(v)=lower(plain(v)) in ("methods","method","methodology","materials and methods","material and methods","methodological procedures","metodologia","método","métodos","materiais e métodos","material e métodos","procedimentos metodológicos","metodología","materiales y métodos","procedimientos metodológicos")
    let done=false
    let out=[]
    for it in c.at("children",default:(c,)){
      out+=it
      if not done and it.func()==heading and match-methods(it.body){
        out+=parbreak()+extra()+parbreak()
        done=true
      }
    }
    if not done{out+=heading(numbering:none,method-label)+parbreak()+extra()+parbreak()}
    out
  }
  if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<ha-hidden-note>).any(v=>v.value==e.note.location()){e}}
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,table):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ha-hidden-note>])}
      capture(inline-artwork(s("body")))
      capture(appendix())
    }
    images()
    return
  }
  if mode=="authorship"{title(lang,primary:true);author-info();declarations();section("ai-use",tr([Uso de IA],[AI use],[Uso de IA]));return}
  if mode=="supplement"{supplement();return}
  for code in languages{title(code,primary:code==lang)}
  if named{
    people()
    if has(s("funding")) or has(s("acknowledgements")){
      footnote({
        if has(s("funding")){strong(tr([Financiamento:],[Funding:],[Financiación:]));[ ];s("funding")}
        if has(s("acknowledgements")){if has(s("funding")){parbreak()};strong(tr([Agradecimentos:],[Acknowledgements:],[Agradecimientos:]));[ ];s("acknowledgements")}
      })
    }
  }
  for code in languages{abstract(code,primary:code==lang)}
  let body=with-method-add(s("body"),method-extra,has(ai-method))
  if mode=="main"{capture(inline-artwork(body))}else{inline-artwork(body)}
  section("conclusions",tr([Conclusões],[Conclusions],[Conclusiones]))
  declarations()
  if named{
    section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de autoría]))
    section("author-qualifications",tr([Notas sobre os autores],[Author information],[Información sobre los autores]))
    section("author-lattes",tr([Currículo Lattes],[Lattes CV],[Currículo Lattes]))
  }
  refs()
  if mode=="main"{capture(supplement(with-refs:false))}else{supplement(with-refs:false)}
}

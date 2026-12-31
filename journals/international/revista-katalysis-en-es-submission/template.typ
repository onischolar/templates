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
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  let font=("Arial",)+latin-sans
  set text(font:font,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  let block-heading=heading.where(level:1).or(heading.where(level:2),heading.where(level:3))
  show block-heading:set text(size:12pt,weight:"bold")
  show block-heading:set par(first-line-indent:0pt,justify:false)
  show block-heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>[#strong(h.body). ]
  show heading.where(level:5):h=>[#strong(emph(h.body)). ]
  show heading.where(level:4).or(heading.where(level:5)):set block(above:0pt,below:0pt)
  show quote.where(block:true):q=>block(width:100%,inset:(left:12.5mm),above:12pt,below:12pt,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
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
    if has(cap){block(width:100%,above:6pt,below:4pt,sticky:true,align(left,cap))}
    p.body
    if p.translated!=none{block(width:100%,above:4pt,align(left,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let field(t,v)=if has(v){block(width:100%)[#strong(t) #v]}
  let people()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)]
      for u in a.affiliation_list{if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    field(tr([Correspondência:],[Correspondence:],[Correspondencia:]),s("correspondence"))
  }
  let title(code,primary:false)={
    let t=if primary{meta.title}else{g("title_"+code)}
    if has(t){block(width:100%,above:6pt,below:8.7pt,sticky:true,align(center,text(weight:"bold",style:if primary{"normal"}else{"italic"},t)))}
  }
  let initial(w)=if w==""{""}else{
    let chars=w.clusters()
    upper(chars.first())+chars.slice(1).join()
  }
  let abstract(code,primary:false)={
    let a=if primary{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let k=(if primary{meta.keywords_list}else if code=="en"{meta.keywords_en_list}else{g("keywords_"+code).split(regex(";\\s*"))}).map(initial).filter(w=>w!="").join(". ")
    set text(lang:code)
    set par(first-line-indent:0pt)
    if has(a){block(width:100%,above:8.7pt)[#strong(if code=="pt"{[Resumo:]}else if code=="es"{[Resumen:]}else{[Abstract:]}) #a]}
    if has(k){block(width:100%,above:8.7pt)[#strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else{[Keywords:]}) #k.]}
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
    let observed=query(<bn-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bn-inline-art>])}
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

  let record(f,external:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,n:n,external:external,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<bn-digital-assets>])
    if false and not external{
      block(width:100%,above:8pt,below:8pt,align(center,emph([#f.supplement #numbering(f.numbering,n) — #tr([após as referências.],[after the references.],[después de las referencias.])])))
    }
  }
  let capture(c,external:false)={
    show figure.where(kind:image):f=>record(f,external:external)
    show figure.where(kind:table):f=>record(f,external:external)
    show table:t=>context{
      pdf.artifact([#metadata((kind:table,n:none,external:external,numbering:none,supplement:[Tabela],body:t,title:none,translated:none,note:none,footnotes:[]))<bn-digital-assets>])
    }
    c
  }
  let artwork()=context{
    for x in query(<bn-digital-assets>).map(m=>m.value){
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      if x.title!=none{block(width:100%,above:8pt,below:4pt,sticky:true)[#strong[#x.supplement #numbering(x.numbering,x.n).] #x.title]}
      x.body
      if x.translated!=none{block(above:4pt,x.translated)}
      if x.note!=none{block(above:4pt,x.note)}
      x.footnotes
    }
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
  let private-fields()=if named{
    people()
    section("author-qualifications",tr([Qualificação das autorias],[Author qualifications],[Cualificación de los autores]))
    section("author-contributions",tr([Contribuições das autorias],[Author contributions],[Contribuciones de autoría]))
    section("acknowledgements",tr([Agradecimentos],[Acknowledgements],[Agradecimientos]))
    section("funding",tr([Financiamento],[Funding],[Financiación]))
  }
  let declarations()={
    section(if named{"conflicts"}else{"anonymous-conflicts"},tr([Conflitos de interesse],[Conflict of interest],[Conflictos de interés]))
    section(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
    section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
    section("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    align(left,render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:12.7mm))
  }
  let supplement(with-refs:true)={
    section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))
    appendix()
    if with-refs{refs()}
  }
  if mode=="artwork"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<bn-suppressed-note>).any(m=>m.value==e.note.location()){e}}
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bn-suppressed-note>])}
      capture(s("body"),external:true)
      capture(s("figures"),external:true)
      capture(s("tables"),external:true)
    }
    artwork()
    return
  }
  if mode=="authorship"{title(lang,primary:true);private-fields();declarations();return}
  if mode=="supplement"{supplement();return}
  if mode=="documents"{
    title(lang,primary:true)
    section(if named{"open-science"}else{"anonymous-open-science"},tr([Declaração de conformidade com a Ciência Aberta],[Open Science compliance statement],[Declaración de conformidad con la Ciencia Abierta]))
    section(if named{"ethics"}else{"anonymous-ethics"},tr([Parecer ético],[Ethics approval],[Dictamen ético]))
    return
  }
  for code in languages{title(code,primary:code==lang)}
  if named{people();section("author-qualifications",tr([Qualificação das autorias],[Author qualifications],[Cualificación de los autores]))}
  if languages.any(c=>has(s("abstract-"+c))) or has(s("abstract")){v(12pt)}
  for code in languages{abstract(code,primary:code==lang)}
  inline-artwork(oni-run-in-headings(s("body")))
  section("conclusions",tr([Considerações finais],[Final considerations],[Consideraciones finales]))
  if named{
    section("funding",tr([Financiamento],[Funding],[Financiación]))
    section("acknowledgements",tr([Agradecimentos],[Acknowledgements],[Agradecimientos]))
    section("author-contributions",tr([Contribuições das autorias],[Author contributions],[Contribuciones de autoría]))
  }
  declarations()
  if has(s(if named{"open-science"}else{"anonymous-open-science"})){block(emph(tr([A declaração de Ciência Aberta está na exportação Documentos.],[The Open Science statement is in the Documents export.],[La declaración de Ciencia Abierta está en la exportación Documentos.]))) }
  refs()
  supplement(with-refs:false)
}

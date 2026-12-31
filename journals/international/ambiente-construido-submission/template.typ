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
  set page(paper:"a4",margin:(top:30mm,left:30mm,bottom:20mm,right:20mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=1.8pt
  set par(first-line-indent:(amount:0pt,all:true),leading:lead,spacing:7.8pt,justify:true)
  set par.line(numbering:if g("line_numbers",d:"on")=="on" and mode in ("main","complete"){n=>text(size:9pt,str(n))}else{none},numbering-scope:"document",number-clearance:7pt)
  set heading(numbering:none)
  show heading:set text(font:("Times New Roman",)+latin-serif,size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:14pt,below:7pt,sticky:true,upper(h.body))
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(size:12pt,weight:"regular")
  show quote.where(block:true):q=>block(width:100%,inset:(left:12.7mm),above:12pt,below:12pt,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set par.line(numbering:none)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[ – ])
  
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:3.6pt,spacing:4pt,justify:false)
    let cap=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[ – ]}else{[]})+if p.title!=none{p.title}else{[]}
    if cap!=[]{block(width:100%,above:8pt,below:4pt,sticky:true,align(center,cap))}
    p.body
    if p.translated!=none{block(width:100%,above:4pt,align(center,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(center,p.note))}
    p.footnotes
  })
  set footnote(numbering:"i")
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"Eq. 1",number-align:right)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering=="Eq. 1"{
      link(r.target,[#tr([Equação],[Equation],[Ecuación]) #counter(math.equation).at(e.location()).first()])
    }else{r}
  }
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let title(t)=if has(t){block(width:100%,above:6pt,below:10pt,sticky:true,align(center,text(font:("Times New Roman",)+latin-serif,size:14pt,weight:"bold",t)))}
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
    let k=if main{meta.keywords_list.join(". ")}else if code=="en"{meta.keywords_en_list.join(". ")}else{g("keywords_"+code)}
    set text(lang:code)
    if with-title{title(t)}
    {
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
      if has(a){heading(numbering:none,if code=="pt"{[RESUMO]}else{[ABSTRACT]});a}
      if has(k){block(width:100%,above:8pt)[#emph(strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras-clave:]}else{[Keywords:]})) #k]}
    }
  }
  let refs()=if has(s("bibliography")){
    
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:7.8pt,hanging-indent:0pt)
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
  let supplement()={
    section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))
    appendix()
    refs()
  }
    let letter()={
    title(meta.title)
    heading(numbering:none,tr([Carta ao editor],[Letter to the editor],[Carta al editor]))
    s(if named{"editor-letter"}else{"anonymous-editor-letter"})
  }
  if mode=="letter"{letter();return}
  if mode=="authorship"{authorship();return}
  if mode=="supplement"{supplement();return}
  title(if lang=="pt"{meta.title}else{g("title_pt")})
  title(if lang=="en"{meta.title}else{g("title_en")})
  if named{people()}
  abs("pt",main:lang=="pt",with-title:false)
  abs("en",main:lang=="en",with-title:false)
    {
    show heading:h=>{
      h
      let key=lower(number-text(h.body))
      if key in ("método","métodos","material e métodos","methods","materials and methods","method"){
        if has(s("ai-use")){block(width:100%,text(font:("Times New Roman",)+latin-serif,size:12pt,weight:"regular",style:"normal")[#strong(tr([Uso de IA:],[AI use:],[Uso de IA:])) #s("ai-use")])}
        let ethics=s(if named{"ethics"}else{"anonymous-ethics"})
        if has(ethics){block(width:100%,text(font:("Times New Roman",)+latin-serif,size:12pt,weight:"regular",style:"normal")[#strong(tr([Ética:],[Ethics:],[Ética:])) #ethics])}
      }
    }
    inline-artwork(s("body"))
  }
  context{
    if not query(heading).any(h=>lower(number-text(h.body)) in ("método","métodos","material e métodos","methods","materials and methods","method")){
      section("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
      section(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
    }
  }
  section("conclusions",tr([Conclusões],[Conclusions],[Conclusiones]))
  
  if mode=="main" and has(s("supplementary-material")){
    block(emph(tr([O material suplementar está na exportação Material suplementar.],[Supplementary material is in the Supplement export.],[El material complementario se encuentra en la exportación Material complementario.])))
  }
  if mode=="main" and ("anonymous-conflicts","anonymous-data-availability").any(k=>has(s(k))){
    block(emph(tr([As declarações destinadas à revisão estão na exportação Autoria.],[Review-safe declarations are in the Authorship export.],[Las declaraciones para revisión se encuentran en la exportación Autoría.])))
  }
  if mode=="main" and named and ("author-contributions","acknowledgements","funding","open-science","conflicts","data-availability").any(k=>has(s(k))){
    block(emph(tr([As informações complementares de autoria estão na exportação Autoria.],[Additional authorship information is in the Authorship export.],[La información adicional de autoría se encuentra en la exportación Autoría.])))
  }
  if mode=="main" and has(s(if named{"editor-letter"}else{"anonymous-editor-letter"})){block(emph(tr([A resposta ao editor está na exportação Carta ao editor.],[The response is in the Letter to editor export.],[La respuesta está en la exportación Carta al editor.])))}
  refs()
  appendix()
  if mode=="complete"{
    if has(s("supplementary-material")){pagebreak(weak:true);section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))}
    pagebreak(weak:true);authorship()
    if has(s(if named{"editor-letter"}else{"anonymous-editor-letter"})){pagebreak(weak:true);letter()}
  }
}

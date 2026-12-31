#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let en=meta.lang_code.starts-with("en")
  let tr(es,eng)=if en{eng}else{es}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:30mm,numbering:"1",number-align:bottom+center)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:12.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>block(width:100%,sticky:true,{it;v(3pt)})
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  for k in ("es","en"){
    let title=if (k=="en" and en) or (k=="es" and not en){meta.title}else{m("title_"+k)}
    if has(title){block(width:100%,sticky:true,below:8.7pt,align(center,[#strong(title)#if ((k=="en" and en) or (k=="es" and not en)) and has(s("ai-disclosure")){footnote([#tr([Uso de inteligencia artificial generativa:],[Use of generative artificial intelligence:]) #s("ai-disclosure")])}]))}
  }
  if not has(meta.title) and has(s("ai-disclosure")){block(width:100%)[#strong(tr([Uso de inteligencia artificial generativa:],[Use of generative artificial intelligence:])) #s("ai-disclosure")]}
  if named and authors.len()>0{
    for a in authors{
      block(width:100%,align(center,[#a.name #for u in a.at("affiliation_list",default:()){[ · #u.name]} #if has(a.at("orcid",default:"")){[ · #a.orcid]} #if has(a.at("email",default:"")){[ · #a.email]}]))
    }
  }
  let abstract(k)={
    let native=s("abstract-"+k)
    let current=(k=="es" and not en) or (k=="en" and en)
    let normal=if current{s("abstract")}else{none}
    let keys=if current{meta.keywords_list.join("; ")}else{""}
    let extra=m("keywords_"+k)
    if has(normal) or has(native){
      heading(if k=="es"{[Resumen]}else{[Abstract]})
      set text(lang:k)
      if has(normal){normal;parbreak()}
      if has(native){native;parbreak()}
    }
    if has(keys) or has(extra){block(width:100%,[#strong[#{if k=="es"{[Palabras clave]}else{[Keywords]}}:] #keys#if has(keys) and has(extra) and extra!=keys{[; ]}#if has(extra) and extra!=keys{extra}])}
  }
  abstract("es");abstract("en")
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
    let observed=query(<rdu-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and i>=primary.len() and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<rdu-art>])}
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


  inline-artwork(s("body"))
  if has(s("conclusion")) or has(s("conclusions")){heading(tr([Conclusiones],[Conclusions]));s("conclusion");s("conclusions")}
  if named and has(s("acknowledgements")){heading(tr([Agradecimientos],[Acknowledgments]));s("acknowledgements")}
  if has(s("bibliography")){heading(tr([Referencias],[References]));render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:12.7mm)}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr([Anexo],[Appendix]) #numbering("A",n.first())]}else{numbering("A.1",..n)}
    },supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure:set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
}

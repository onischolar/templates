#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(x:6.3mm))
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let en=meta.lang_code.starts-with("en")
  let tr(es,en-text)=if en{en-text}else{es}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let affiliations=authors.map(affs).flatten().dedup()
  let title(k)=if (k=="es" and not en) or (k=="en" and en){meta.title}else{m("title_"+k)}
  let running=m("short_title")
  let mode=m("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:("Century Schoolbook",)+latin-serif,size:10pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:6.3mm,all:true),leading:1.5pt,spacing:5.5pt)
  set page(paper:"us-letter",margin:20mm,header-ascent:50%,header:context{
    if has(running){set text(size:8pt);align(left,upper(running))}
  })
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:14pt,below:10pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:10pt,below:10pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:10pt,below:10pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong[#it.body. ]
  show heading.where(level:5):it=>strong(emph[#it.body. ])
  show quote.where(block:true):set block(above:4pt,below:4pt)
  show figure:set block(above:22pt,below:22pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      align(left,[#strong[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering)]}]#linebreak()#emph(it.body)])
      if it.kind==table{v(3pt)}
    })
  }else{it}
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:(x:3pt,y:2pt))
  show table.cell:set text(size:if m("table_size",d:"10")=="8"{8pt}else if m("table_size",d:"10")=="9"{9pt}else{10pt},number-width:"tabular")
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let titles()={
    for k in ("es","en"){
      let t=title(k)
      if has(t){block(width:100%,sticky:true,above:if k=="en" and has(title("es")){14pt}else{0pt},{set par(first-line-indent:0pt);align(center,text(size:14pt,weight:"bold",t))})}
    }
  }
  let author-lines()=if named{
    if authors.len()>0{
      v(16pt)
      align(center,{
        set text(size:11pt)
        set par(first-line-indent:0pt)
        authors.map(a=>if affiliations.len()>1 and affs(a).len()>0{[#a.name#super(affs(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(", "))]}else{a.name}).join([, ],last:[ #tr([y],[and]) ])
      })
      if affiliations.len()>0{
        v(10pt)
        for (i,a) in affiliations.enumerate(){block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt);if affiliations.len()>1{super(str(i+1));[ ]};a}))}
      }
    }
    let note-parts=(s("affiliation-change"),s("author-note"),s("acknowledgements"),s("funding"),s("conflict-of-interest"),s("author-contributions")).filter(has)
    let orchids=authors.filter(a=>has(a.at("orcid",default:"")))
    let addr=(m("corresponding_author"),m("corresponding_address")).filter(has).join(", ")
    let mail=m("corresponding_email")
    if note-parts.len()>0 or orchids.len()>0 or has(addr) or has(mail){
      v(22pt)
      block(width:100%,inset:(x:3.2mm),{
        set text(size:8pt)
        set par(first-line-indent:(amount:6.3mm,all:true),leading:1.2pt,spacing:3.2pt)
        for a in orchids{[#a.name #a.orcid];parbreak()}
        for val in note-parts{val;parbreak()}
        if has(addr){[#tr([La correspondencia relativa a este artículo debe ser dirigida a],[Correspondence concerning this article should be addressed to]) #addr.]}
        if has(mail){[ Email: #mail]}
      })
    }
  }
  let abstract(k)={
    let is-main=(k=="es" and not en) or (k=="en" and en)
    let vals=(if is-main{s("abstract")}else{none},s("abstract-"+k)).filter(has)
    let keys=if is-main{meta.keywords_list.join("; ")}else{""}
    let extra=m("keywords_"+k)
    if vals.len()>0 or has(keys) or has(extra){
      block(width:100%,above:22pt,inset:(x:12.5mm),{
        set text(size:8pt,lang:k)
        set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
        if vals.len()>0{[#strong[#{if k=="es"{[Resumen]}else{[Abstract]}}:] #vals.join([ ])]}
        if has(keys) or has(extra){
          block(width:100%,above:10pt,{
            set par(first-line-indent:(amount:6.3mm,all:true))
            [#emph[#{if k=="es"{[Palabras clave]}else{[Keywords]}}:] #keys#if has(extra) and has(keys) and extra!=keys{[; ]}#if has(extra) and extra!=keys{extra}]
          })
        }
      })
    }
  }
  let note-counter=counter("psykhe-endnotes")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#metadata((index:i,body:n.body))<psykhe-note>#link(label("psykhe-note-"+str(i)),super(str(i)))]
    }
  }
  let notes()=context{
    let items=query(<psykhe-note>).map(x=>x.value)
    if items.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(tr([Notas de pie de página],[Footnotes]))
      set par(first-line-indent:0pt,hanging-indent:3mm,leading:1.5pt,spacing:3.5pt)
      for n in items{block(width:100%,[#metadata(none)#label("psykhe-note-"+str(n.index)) #super(str(n.index)) #n.body])}
      s("notes")
    }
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
    let observed=query(<psykhe-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and i>=primary.len() and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<psykhe-art>])}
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


  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr([Anexo],[Appendix]) #numbering("A",n.first())]}
      else{numbering("A.1",..n)}
    },supplement:tr([Anexo],[Appendix]))
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A1",counter(heading).get().first(),n))])
    oni-run-in-headings(s("appendix"))
  }
  let titlepage()={
    set page(paper:"us-letter",margin:(x:30mm,y:25mm),header:if has(running){align(left,text(size:8pt,upper(running)))})
    titles();author-lines()
  }
  if mode=="title-page"{titlepage()}
  else{
    let main-not-empty=("abstract","abstract-es","abstract-en","body","conclusion","conclusions","figures","tables","bibliography","appendix","notes").any(k=>has(s(k)))
    let has-identity=authors.len()>0 or ("corresponding_author","corresponding_address","corresponding_email").any(k=>has(m(k))) or ("author-note","affiliation-change","acknowledgements","funding","conflict-of-interest","author-contributions").any(k=>has(s(k)))
    if named and has-identity and main-not-empty{titlepage();pagebreak(weak:true)}
    titles()
    if named and not main-not-empty{author-lines()}
    abstract("es");abstract("en")
    if has(s("body")){
      if ("abstract","abstract-es","abstract-en").any(k=>has(s(k))){v(10pt);align(center,text(size:14pt,weight:"bold",title(if en{"en"}else{"es"})));v(10pt)}
      inline-artwork(oni-run-in-headings(s("body")))
    }
    if has(s("conclusion")) or has(s("conclusions")){heading(tr([Conclusiones],[Conclusions]));s("conclusion");s("conclusions")}
    if not has(s("body")){inline-artwork([])}
    if has(s("bibliography")){
      heading(tr([Referencias],[References]))
      render-bib(slots.bibliography,size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:6.3mm)
    }
    appendix();notes()
  }
}

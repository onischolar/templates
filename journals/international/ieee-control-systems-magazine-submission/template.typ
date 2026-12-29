#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let mode=g("document_part",d:"submission")
  let complete=mode=="complete"
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:5.34pt,spacing:12pt,justify:true,first-line-indent:(amount:28.3pt,all:true))
  set par.line(numbering:n=>if calc.even(n){text(size:6pt,str(n))},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:9pt,sticky:true)
  show heading.where(level:1):h=>align(center,h)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5.34pt,justify:false)
  show figure.caption:set text(size:12pt)
  set figure.caption(separator:[ ])
  show figure.caption:cap=>context {
    if cap.numbering!=none{strong[#upper(cap.supplement) #cap.counter.display(cap.numbering)]}
    h(.35em)
    cap.body
  }
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
  set footnote.entry(separator:if complete{line(length:25%,stroke:.5pt)}else{none})
  show footnote:f=>if complete{f}else{emph[ (Footnotes are not permitted in the submission; their content is retained in the complete review copy.)]}
  show footnote.entry:f=>if complete{f}
  let heading-block(t)=heading(level:1,numbering:none,t)
  let sec(k,t)=if has(s(k)){heading-block(t);s(k)}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading-block([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:5.34pt,entry-spacing:5.34pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let art-item(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,num:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p!=none{p.title}else if f.caption!=none{f.caption.body},translated:if p!=none{p.translated},note:if p!=none{p.note},footnotes:if p!=none{p.footnotes}))<csm-art>])
    block(width:100%,above:6pt,below:6pt,[#f.supplement #n is placed on a separate page after the references.])
  }
  let collect(doc)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>art-item(f)
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<csm-art>#block(width:100%,[The unnumbered table is placed on a separate page after the references.])])
    doc
  }
  let table-body(body)=context{
    let start=here()
    counter("csm-note").update(0)
    {
      show footnote:f=>{
        counter("csm-note").step()
        context [#super(numbering("a",counter("csm-note").get().first()))#metadata((mark:numbering("a",counter("csm-note").get().first()),body:f.body))<csm-table-note>]
      }
      body
    }
    for m in query(selector(<csm-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
  }
  let replay(kind)=context{
    for x in query(<csm-art>).map(m=>m.value).filter(v=>v.kind==kind){
      pagebreak(weak:true)
      let cap=if has(x.title) or has(x.num){block(width:100%,sticky:x.kind==table,above:6pt,below:8pt,[#strong[#upper(x.supplement) #if has(x.num){x.num}] #x.title])}
      if kind==table{cap;table-body(x.body)}
      else{align(center,x.body);cap}
      if has(x.translated){x.translated}
      if has(x.note){x.note}
      if has(x.footnotes){x.footnotes}
    }
  }
  let front()={
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:7pt)
    if has(meta.title){align(center,block(width:100%,below:6pt,text(size:24pt,meta.title)))}
    if has(g("subtitle")){align(center,block(width:100%,below:18pt,text(size:17pt,g("subtitle"))))}
    if a.len()>0{
      align(center,text(size:14pt,a.map(x=>x.name).join(", ",last:" and ")))
      let corresponding=a.filter(x=>x.at("corresponding",default:false))
      let em=a.filter(x=>has(x.at("email",default:"")))
      let focal=if corresponding.len()>0{corresponding}else if em.len()>0{(em.first(),)}else{()}
      for x in focal{
        align(center,text(size:14pt,[POC: #x.name#if has(x.at("email",default:"")){[ (#x.email)]}]))
      }
    }
  }
  let details(newpage:true)=if named and (a.len()>0 or ("acknowledgements","funding","contact-details","author-note","author-contributions","competing-interests").any(k=>has(s(k)))){
    if newpage{pagebreak(weak:true)}
    heading-block([Author affiliations and acknowledgments])
    for x in a{
      let units=x.at("affiliation_list",default:()).map(u=>u.name).filter(has)
      block(width:100%,[#strong(x.name)#if units.len()>0{[: #units.join("; ")]}])
      if has(x.at("address",default:"")){block(x.address)}
      if x.at("corresponding",default:false) and has(x.at("email",default:"")){block(x.email)}
      if has(x.at("note",default:"")){block(x.note)}
    }
    s("contact-details");s("author-note")
    sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding]);sec("author-contributions",[Author contributions]);sec("competing-interests",[Competing interests])
  }
  let sidebar-pages()={
    let summary=has(s("summary")) or has(s("abstract"))
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if summary{
      pagebreak(weak:true)
      heading-block([Sidebar: Summary])
      s("summary")
      s("abstract")
    }
    for k in ("sidebar","appendix","supplementary"){
      if has(s(k)){
        pagebreak(weak:true)
        if k!="appendix"{heading-block(if k=="sidebar"{[Sidebar]}else{[Additional sidebar material]})}
        let piece=s(k)
        let children=if piece.has("children"){piece.children}else{(piece,)}
        let seen=false
        for el in children{
          if el.func()==heading and el.at("depth",default:1)==1{
            if seen{pagebreak(weak:true)}
            seen=true
          }
          el
        }
      }
    }
  }
  if mode=="author-details"{front();details(newpage:false);return}
  if mode=="sidebars"{sidebar-pages();refs();return}
  front()
  if has(s("summary")) or has(s("abstract")){block(above:10pt,below:8pt,[See the Summary sidebar.])}
  if meta.keywords_list.len()>0{
    if complete{block(width:100%,[Indexing keywords: #meta.keywords_list.join("; ")])}
    else{block(width:100%,text(style:"italic")[Indexing keywords are supplied as submission metadata.])}
  }
  {
    show heading.where(level:1):h=>if h.body in ([Introduction],[INTRODUCTION],[introduction]){[] }else{align(center,h)}
    collect(s("body"))
  }
  collect(s("figures"))
  collect(s("tables"))
  sec(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
  sec(if named{"ai-declaration"}else{"ai-declaration-blind"},[Declaration of AI use])
  if not named{sec("competing-interests-blind",[Competing interests])}
  refs()
  replay(image)
  replay(table)
  if has(s("figure-legends")){pagebreak(weak:true);sec("figure-legends",[Figure captions])}
  sidebar-pages()
  details()
  if named and (has(s("biography")) or has(s("author-biographies"))){
    pagebreak(weak:true)
    heading-block([Author information])
    s("biography")
    s("author-biographies")
  }
}

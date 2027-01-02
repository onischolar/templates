#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(if meta.is_blind and k in ("ethics","consent-publication","data-availability","competing-interests","funding","author-contributions","ai-declaration"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:9pt) if mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(leading:4pt,spacing:4pt)
  let sec(k,title,required:false)=if has(s(k)) or required{heading(outlined:false,numbering:none,title);s(k)}
  let title-page()={
    if has(meta.title){block(width:100%,below:12pt,align(center,strong(meta.title)))}
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let orgs=authors.map(units).flatten().dedup()
      if authors.len()>0{
        block(width:100%,align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(v=>u==v)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join(", ")))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      }
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let emails=authors.filter(a=>has(a.at("email",default:"")))
      if selected.len()==0 and emails.len()>0{selected=(emails.first(),)}
      if selected.len()>0{let a=selected.first(); block(width:100%,[*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
      s("contact-details")
    }
    if has(s("abstract")) or ("abstract-background","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      heading(outlined:false,numbering:none)[Abstract]
      s("abstract")
      for (k,title) in (("abstract-background",[Background]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions])){
        if has(s(k)) or not has(s("abstract")){block(width:100%,[#strong(title): #s(k)])}
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else{s("bib_manual")}
  }
  let collect(body,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<ep-art>])
      if not source-only{if inline or f.kind==table{f}else{block(width:100%,above:6pt,below:6pt,[#f.supplement#if n!=none{[ #n]} is supplied separately.])}}
    }
    if source-only{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<ep-art>])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<ep-hidden-note>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let art(kind,images:false)=context{
    let items=query(<ep-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not images and items.len()>0{heading(outlined:false,numbering:none,if kind==table{[Table captions]}else{[Figure legends]})}
    for (i,x) in items.enumerate(){
      if images and i>0{pagebreak(weak:true)}
      if kind==table and x.title!=none{block(width:100%,below:6pt,[#strong[Table#if x.n!=none{[ #x.n]}.] #x.title])}
      if images{if kind==table{x.body}else{align(center,x.body)}}
      if kind==image and not images and x.title!=none{block(width:100%,above:6pt,[#strong[Fig.#if x.n!=none{[ #x.n]}.] #x.title])}
      if not images or kind==table{
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
    if not images and kind==image{sec("figure-legends",[Additional figure legends])}
  }
  let appendices()=if has(s("appendix")){
    let material=s("appendix")
    let nodes=material.at("children",default:(material,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,above:22pt,below:15.6pt,sticky:true,strong([Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  let manuscript-text()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let at=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology"))
    if at!=none and has(s("ai-declaration")){
      let next=nodes.slice(at+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{at+1+next}
      nodes.slice(0,stop).join()
      block(width:100%,[#strong[AI use declaration:] #s("ai-declaration")])
      nodes.slice(stop).join()
    }else{body;sec("ai-declaration",[AI use declaration])}
  }
  let main-content()={manuscript-text();sec("abbreviations",[List of abbreviations]);s("tables");s("figures");appendices()}
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{if named{title-page();s("cover-letter")};return}
  if mode=="supplement"{sec("supplement",[Supplementary material]);sec("supplementary-caption",[Additional file captions]);refs();return}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<ep-hidden-note>).any(m=>m.value==f.note.location()){f}
    collect(main-content(),source-only:true)
    if mode=="captions"{art(table);art(image)}
    else{art(if mode=="tables"{table}else{image},images:true)}
    return
  }
  title-page()
  collect(main-content(),inline:mode=="complete")
  heading(outlined:false,numbering:none)[Declarations]
  for (k,title) in (("ethics",[Ethics approval and consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Availability of data and materials]),("competing-interests",[Competing interests]),("funding",[Funding]),("author-contributions",[Authors' contributions]),("acknowledgements",[Acknowledgements])){
    if named or k!="acknowledgements"{
      heading(level:2,outlined:false,numbering:none,title)
      s(k)
    }
  }
  if named and has(s("authors-information")){heading(level:2,outlined:false,numbering:none)[Authors' information];s("authors-information")}
  refs()
  if mode=="main"{
    art(image)
    if has(s("supplement")) or has(s("supplementary-caption")){block(width:100%,above:6pt,[Supplementary material is supplied separately.])}
  }else{
    sec("figure-legends",[Additional figure legends])
    sec("supplement",[Supplementary material])
    sec("supplementary-caption",[Additional file captions])
    if named{sec("cover-letter",[Cover letter])}
  }
}

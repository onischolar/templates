#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","ai-declaration"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6.4pt,spacing:6.4pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:6.4pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(leading:4pt,spacing:4pt)
  show footnote.entry:e=>context{
    if not query(<pga-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<pga-hidden-note>).any(m=>m.value==e.note.location()){e}
  }
  let table-body(body)=context{
    let owner=here()
    counter("pga-table-note").update(0)
    {
      show footnote:f=>{
        counter("pga-table-note").step()
        context{
          let mark=numbering("a",counter("pga-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<pga-table-note>#super(mark)]
        }
      }
      body
    }
    context for m in query(<pga-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{p.captions}
      if p.note!=none{block(p.note)}
    }else{oni-figure-layout(p)}
  })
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
      for a in selected{if has(a.at("email",default:"")){block(width:100%,[*Corresponding author:* #a.name, #a.email])}}
      for a in authors{
        let details=("department","location","address","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
        if a not in selected and has(a.at("email",default:"")){details.push(a.email)}
        if details.len()>0{block(width:100%,[#a.name: #details.join("; ")])}
      }
      s("contact-details")
      s("consortium-name")
    }
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6.4pt,entry-spacing:6.4pt)}
    else{s("bib_manual")}
  }
  let collect(body,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<pga-art>])
      if not source-only{if inline or f.kind==table{f}else{block(width:100%,above:6pt,below:6pt,[#f.supplement#if n!=none{[ #n]} is supplied separately.])}}
    }
    if source-only{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<pga-art>])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<pga-hidden-note>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let art(kind,images:false)=context{
    let items=query(<pga-art>).map(m=>m.value).filter(x=>x.kind==kind)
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
        show heading.where(level:1):h=>block(width:100%,above:14pt,below:6.4pt,sticky:true,strong([Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  let main-content()={s("body");s("tables");s("figures");appendices();if named{sec("consortium-members",[Group authorship])}}
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{if named{title-page();s("cover-letter")};return}
  if mode=="supplement"{sec("supplement-description",[Supplementary material captions]);sec("supplement",[Supplementary material]);refs();return}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<pga-hidden-note>).any(m=>m.value==f.note.location()){f}
    collect(main-content(),source-only:true)
    if mode=="captions"{art(table);art(image)}
    else{art(if mode=="tables"{table}else{image},images:true)}
    return
  }
  title-page()
  collect(main-content(),inline:mode=="complete")
  if named{
    sec("funding",[Funding])
    sec("author-contributions",[CRediT authorship contribution statement],required:has(s("body")))
  }
  if not named{sec("author-contributions-blind",[CRediT authorship contribution statement])}
  sec("competing-interests",[Declaration of competing interests])
  sec("data-availability",[Data availability])
  sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])
  if named{sec("acknowledgements",[Acknowledgements])}
  refs()
  if mode=="main"{
    art(image)
    if has(s("supplement")) or has(s("supplement-description")){block(width:100%,above:6pt,[Supplementary material is supplied separately.])}
    if named and has(s("cover-letter")){block(width:100%,above:6pt,[Cover letter is supplied separately.])}
  }else{
    sec("figure-legends",[Additional figure legends])
    sec("supplement-description",[Supplementary material captions])
    sec("supplement",[Supplementary material])
    if named{sec("cover-letter",[Cover letter])}
  }
}

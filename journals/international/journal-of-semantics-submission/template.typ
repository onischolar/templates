#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(x:2em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  
  set enum(numbering:"1.")
  set heading(numbering:none)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:left)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:(10pt * 1.15 * 1.15 - 10pt),spacing:(10pt * 1.15 * 1.15 - 2pt),justify:false)
  set footnote.entry(gap:8pt,clearance:12pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"bold",meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Department","department"),("Location","location"),("ORCID","orcid")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
    }
  }
  let addresses()=if named and (authors.any(a=>("email","address","phone","present_address","note").any(k=>has(a.at(k,default:"")))) or available("contact-details")){
    heading(numbering:none)[Author's address]
    for a in authors{
      let details=("address","email","phone","present_address","note").map(k=>a.at(k,default:""))
      if details.any(has){
        block(width:100%,[#strong[#a.name]#if a.at("corresponding",default:false){[ (Corresponding author)]}])
        for (label,k) in (("Postal address","address"),("Email","email"),("Telephone","phone"),("Present address","present_address"),("Author note","note")){
          let v=a.at(k,default:"")
          if has(v){block([#label: #v])}
        }
      }
    }
    s("contact-details")
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let private()=if named{
    sect("Acknowledgements","acknowledgements")
    sect("Funding","funding")
    sect("Competing interests","conflicts")
    sect("Author contributions","author-contributions")
    sect("Author note","author-note")
    sect("AI use statement","ai-declaration")
  }
  let public()={
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("Code availability",if named{"code-availability"}else{"code-availability-blind"})
    sect("Preregistration",if named{"preregistration"}else{"preregistration-blind"})
    sect("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    if not named{sect("Competing interests","conflicts-blind");sect("AI use statement","ai-declaration-blind")}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((
          kind:f.kind,n:n,body:if p==none{f.body}else{p.body},
          title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},
          note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},
          supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<ajil-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n: INSERT TABLE #n ABOUT HERE\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n: INSERT FIGURE #n ABOUT HERE]))}
        }
      }else if not source-only{f}else{pdf.artifact([])}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<ajil-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Table supplied separately.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        set heading(outlined:false,bookmarked:false)
        show heading:none
        show ref:none
        set math.equation(alt:"Equation")
        show math.equation:e=>pdf.artifact([])
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<ajil-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<ajil-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==table and r.n!=none{block(width:100%,text(size:10pt,[#strong[#r.supplement #r.n:] #r.title]))}
      if kind==table{r.body}else{align(center,r.body)}
      if kind==image and r.n!=none{
        block(width:100%,text(size:10pt,[#strong[#r.supplement #r.n:] #r.title]))
      }else if kind==image and r.title!=none{block(width:100%,text(size:10pt,r.title))}
      if kind==image{block(width:100%,text(size:10pt,[#strong[Alt text:] #if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{r.alt}else{[A meaningful image description is needed.]}]))}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let image-layout(p)={
    p.body
    p.words
    p.captions
    let originals=graphic-alt(p.body)
    let a=originals.filter(v=>has(v) and number-text(v)!=number-text(p.title) and number-text(v)!="Figure").dedup()
    if a.len()>0{block(width:100%,[#strong[Alt text:] #a.join("; ")])}
    if a.len()==0 or originals.any(v=>not has(v) or number-text(v)==number-text(p.title) or number-text(v)=="Figure"){block(width:100%,[Alt text: A meaningful image description is required.])}
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  let main()={
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()<=3{ns.pos().map(str).join(".")})
    s("body")
    s("tables")
    s("figures")
  }
  let appendices()=if available("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #ns.pos().first()]}else{ns.pos().map(str).join(".")})
    let material=s("appendix")
    let children=material.at("children",default:(material,))
    if not children.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[ ]}
    material
  }
  let artwork()={main();appendices()}
  if mode=="title"{title();ident();addresses();private()}
  else if mode=="figures" or mode=="tables"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<ajil-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture(artwork(),source-only:true)
    deferred(if mode=="figures"{image}else{table},break-first:false)
    sect(if mode=="figures"{"Figure legends"}else{"Table legends"},if mode=="figures"{"figure-legends"}else{"table-legends"})
  }
  else if mode=="supplement"{title();sect("Supporting material","supplement");refs()}
  else{
    title()
    if named{ident()}
    front()
    show:oni-figures.with(layout:p=>if p.kind==image{image-layout(p)}else{oni-figure-layout(p)})
    main()
    addresses()
    private()
    public()
    appendices()
    sect("Notes","notes")
    sect("Figure legends","figure-legends")
    sect("Table notes","table-legends")
    if mode=="review-copy"{sect("Supporting material","supplement")}
    else if available("supplement"){block([Supporting material accompanies the submission separately.])}
    refs()
  }
}

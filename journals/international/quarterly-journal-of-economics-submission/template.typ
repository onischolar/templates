#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let alt-required(values,title)={
    let cap=number-text(title)
    let missing(x)=x==none or x=="" or x==cap
    let a=values.filter(x=>not missing(x)).dedup()
    if a.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #a.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
  }

  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let authors=if meta.is_blind{()}else{meta.authors}
  let describe-a(a)={
    strong(a.name)
    for field in (aff(a),a.at("address",default:""),a.at("email",default:"")){if has(field){linebreak();field}}
  }
  let section(c,k)={
    if available(k){heading(numbering:none,c);s(k);parbreak()}
  }
  let refs(lead:12pt,gap:12pt)={
    if available("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:gap)
    }
  }
  let first-title(..args)={
    let c=args.pos().first(default:meta.title)
    if has(c){block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong(c)))}
  }
  let flow(x,levels:())={
    if has(x){if levels.len()>0{oni-run-in-headings(x,levels:levels)}else{x}}
  }
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block

  set page(numbering:"1",number-align:bottom+center)
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:authors.map(a=>a.name))
  let mode=g("document_part",d:"manuscript")
  let markers=true
  set figure(numbering:"I")
  set table(stroke:(x,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set text(size:12pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  if mode=="supplement"{
    first-title([SUPPLEMENTARY MATERIAL])
    if available("supplement"){flow(s("supplement"))}
    if available("appendix"){flow(s("appendix"))}
    if available("supplement") or available("appendix"){refs(lead:15.6pt,gap:15.6pt)}
  }else{
    {
      set par(first-line-indent:0pt)
      let acknowledgments=if not meta.is_blind{
        (s("acknowledgements"),s("funding"),s("author-note")).filter(has).join(parbreak())
      }else{[]}
      let title=if has(meta.title){upper(meta.title)}else{[]}
      if has(acknowledgments){
        first-title([#title#footnote(numbering:n=>"*",acknowledgments)])
        counter(footnote).update(0)
      }else{first-title(title)}
      if authors.len()>0 {
        if authors.len()<=2{align(center,authors.map(a=>a.name).join([      ]))}
        else{
          align(center,{
            set par(leading:2.4pt,spacing:2.4pt)
            for a in authors { a.name;linebreak() }
          })
        }
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0{contacts=authors.filter(a=>a.at("email",default:"")!="")}
        if contacts.len()>0 {
          let a=contacts.first()
          [Correspondence: #a.name]
          if a.at("address",default:"")!=""{[, #a.address]}
          if a.at("email",default:"")!=""{[, #a.email]}
          parbreak()
        }
        section("Correspondence details","contact-details")
      }
      if g("word_count")!=""{[Word count: #g("word_count")];parbreak()}
      if available("abstract"){section("Abstract","abstract")}
      if g("jel_codes")!=""{[JEL Codes: #g("jel_codes")];parbreak()}
      if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    }
    if available("body") or available("bibliography"){pagebreak(weak:true)}

  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let flabel(f)=numbering(f.numbering,fnum(f))
  let dest(k,n)=label("final-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<deferred-display>).any(x=>x.value.at("origin",default:none)==f.location()){
      let name=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,fnum(f)),[#if name!=none{[#name ]}#flabel(f)])
    }else{r}
  }
  let mark(f)=context{
    let parts=oni-parts(f)
    if parts==none{return f}
    let n=fnum(f)
    if markers{
      block(width:100%,above:12pt,below:12pt,align(center,link(dest(f.kind,n),[Insert #f.supplement #flabel(f) about here])))
    }
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:flabel(f),body:parts.body,title:parts.title,translated:parts.translated,note:parts.note,supplement:f.supplement,raw:false,footnotes:parts.footnotes))<deferred-display>]
  }
  let record-table(t)=pdf.artifact([
    #metadata((kind:table,raw:true,body:t))<deferred-display>
    #if markers{block(width:100%,above:12pt,below:12pt,align(center,[Insert table about here]))}
  ])
  let graphic-alt(c) = {
    if c==none {return ()}
    if c.func()==image {return (c.at("alt",default:none),)}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  let deferred(k)=context{
    for item in query(<deferred-display>).map(x=>x.value).filter(x=>x.kind==k){
      pagebreak(weak:true)
      if item.at("raw",default:false){item.body;continue}
      let content-caption=if item.title==none{none}else{[ #item.title ]}
      if content-caption!=none{
        block(width:100%,above:0pt,below:7pt,sticky:true,align(center,strong([#item.supplement #item.lab])))
        block(width:100%,below:7pt,sticky:true,align(center,item.title))
      }
      if k==image{alt-required(graphic-alt(item.body),item.title)}
      [#metadata(none)#dest(k,item.n)]
      item.body
      if item.translated!=none{block(above:6pt,item.translated)}
      if item.note!=none{block(above:5pt,text(size:10pt,item.note))}
      if item.at("footnotes",default:none)!=none{item.footnotes}
    }
  }

    {
      show figure.where(kind:image):mark
      show figure.where(kind:table):mark
      show table:record-table
      set heading(numbering:"I.A.1.")
      flow(s("body"))
      if authors.len()>0{
        for a in authors{
          let u=aff(a)
          if u!=""{block(emph(u))}
        }
      }
      if available("appendix"){
        set heading(numbering:none)
        section("Appendix","appendix")
      }
    }
    section("Ethics statement","ethics")
    if not meta.is_blind{section("Conflict of interest","conflicts");section("Author contributions","author-contributions")}
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
    refs(lead:15.6pt,gap:15.6pt)
    section("Notes","notes")
    deferred(table)
    deferred(image)
    if mode=="review-copy" and available("supplement"){pagebreak(weak:true);section("Supplementary material","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
  }
}

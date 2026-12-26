#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
    if has(c){block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong(upper(c))))}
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
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table:set text(size:12pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block

  show heading.where(level:1):h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong(upper(h.body))))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):h=>strong([#h.body. ])
  let named-manuscript=false

  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and (mode in ("title","review-copy","accepted") or named-manuscript)
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  let raw-head=if g("short_title")!=""{g("short_title")}else{meta.title}
  let head-words=raw-head.split(" ")
  let short-head=""
  for word in head-words{
    let candidate=if short-head==""{word}else{short-head+" "+word}
    if candidate.len()<=50{short-head=candidate}else{break}
  }
  set page(numbering:none,header:context{align(right,[#short-head #h(1em) #counter(page).display("1")])})
  let ident()={
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors{
      describe-a(a)
      if a.at("corresponding",default:false){linebreak();[Corresponding author]}
      parbreak()
    }
    if g("short_title")!=""{[Short title: #g("short_title")];parbreak()}
    if g("word_count")!=""{[Word count: #g("word_count")];parbreak()}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let private()={
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Competing interests","conflicts")
    section("Author contributions","author-contributions")
  }
  let public()={
    section("Ethics statement","ethics")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
  }
  let abstract()={
    if available("abstract"){section("Abstract","abstract")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  }
  let suppl()={
    first-title([Supplementary material])
    if named {for a in authors{block(a.name)}}
    first-title()
    section("Supplementary material","supplement")
    if available("appendix"){section("Appendix","appendix")}
  }


  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:it=>context{
    endnote-counter.step()
    context{
      let i=endnote-counter.get().first()
      [#metadata((index:i,body:it.body))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      heading(numbering:none)[FOOTNOTES]
      for e in entries{
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if available("notes"){s("notes")}
    }
  }

  let markers=true

  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let flabel(f)=numbering(f.numbering,fnum(f))
  let dest(k,n)=label("final-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<deferred-display>).any(x=>x.value.origin==f.location()){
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
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:flabel(f),body:parts.body,title:parts.title,translated:parts.translated,note:parts.note,supplement:f.supplement))<deferred-display>]
  }
  let deferred(k)=context{
    for item in query(<deferred-display>).map(x=>x.value).filter(x=>x.kind==k){
      pagebreak(weak:true)
      let content-caption=if item.title==none{none}else{[ #item.title ]}
      if content-caption!=none{
        block(width:100%,above:0pt,below:7pt,sticky:true,align(center,strong([#item.supplement #item.lab])))
        block(width:100%,below:7pt,sticky:true,align(center,item.title))
      }
      [#metadata(none)#dest(k,item.n)]
      item.body
      if item.translated!=none{block(above:6pt,item.translated)}
      if item.note!=none{block(above:5pt,text(size:10pt,item.note))}
    }
  }

  if mode=="title"{first-title();if named{ident();private()}}
  else if mode=="abstract"{first-title();abstract();if g("word_count")!=""{[Word count: #g("word_count")]}}
  else if mode=="supplement"{suppl()}
  else {
    first-title()
    if named{ident()}
    if mode=="review-copy"{abstract()}
    {
      show figure.where(kind:image):mark
      show figure.where(kind:table):mark
    flow(s("body"),levels:(3,))
    }
    public()
    if named{private()}
    refs(lead:15.6pt,gap:15.6pt)
    endnotes()
    deferred(table)
    deferred(image)
    if available("appendix"){pagebreak(weak:true);section("Appendix","appendix")}
    if mode=="review-copy"{section("Supplementary material","supplement")}
  }
}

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
    if has(c){block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong(c)))}
  }
  let flow(x,levels:(),numbered:false)={
    if numbered{set heading(numbering:"1.1"); if has(x){oni-run-in-headings(x,levels:levels)}}else if has(x){if levels.len()>0{oni-run-in-headings(x,levels:levels)}else{x}}
  }
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:4),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>context{
    block(width:100%,above:4pt,below:4pt,sticky:c.kind==table,align(center,[#strong(upper(c.supplement)) #if c.numbering!=none{c.counter.display(c.numbering)} #c.body]))
  }
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  show: oni-figures

  show heading.where(level:1):h=>context block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#upper(h.body)])))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"normal")
  show heading.where(level:4):set text(weight:"bold",style:"normal")
  show heading.where(level:5):h=>context strong([#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#h.body. ])
  show heading.where(level:6):set text(weight:"regular",style:"italic")

  let selected-file=g("document_part",d:"manuscript")

  let mode=selected-file
  let named=not meta.is_blind and mode in ("title","review-copy","cover","manuscript")
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  set page(numbering:"1",number-align:top+right)
  let person-page()={
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    first-title()
    if named {
      for a in authors {
        describe-a(a)
        if a.at("phone", default:"")!=""{linebreak();a.phone}
        if a.at("corresponding",default:false){linebreak();[Corresponding author]}
        parbreak()
      }
      let short=g("short_title")
      if short!=""{[Short title: #short];parbreak()}
      for (key,label) in (("contact-details","Author contact details"),("author-note","Author note"),("acknowledgements","Acknowledgments"),("funding","Funding"),("conflicts","Conflict of interest"),("author-contributions","Author contributions")){
        if mode!="review-copy" or key not in ("acknowledgements","funding"){section(label,key)}
      }
    }
  }
  let is-content=available("body") or available("abstract") or available("bibliography") or available("appendix")

  let captioned(f)=context{
    let parts=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,body:if parts==none{f.body}else{parts.body},title:if parts==none{if f.caption==none{none}else{f.caption.body}}else{parts.title},translated:if parts==none{none}else{parts.translated},note:if parts==none{none}else{parts.note},footnotes:if parts==none{none}else{parts.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<sms-art>])
    if mode!="artwork"{
      block(width:100%,above:12pt,below:12pt,align(center,[INSERT #upper(f.supplement) #n HERE]))
    }
  }
  let raw-table(t)=pdf.artifact([
    #metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<sms-art>
    #if mode!="artwork"{block(width:100%,above:12pt,below:12pt,align(center,[INSERT TABLE HERE]))}
  ])
  let capture(x,source-only:false)={
    show figure.where(kind:image):captioned
    show figure.where(kind:table):captioned
    show table:raw-table
    if source-only{
      show text:none
      show raw:none
      show quote:q=>q.body
      show line:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<sms-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      pdf.artifact(x)
    }else{x}
  }
  let deferred()=context{
    for (i,r) in query(<sms-art>).map(m=>m.value).enumerate(){
      if i>0 or mode!="artwork"{pagebreak(weak:true)}
      if r.n==none{r.body}
      else{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if mode=="artwork" and r.kind==image{none}else if has(r.alt){r.alt}else{(if r.kind==table{"Table "}else{"Figure "})+str(r.n)})
          oni-figure(r.body,kind:r.kind,caption:r.title)
        }
      }
      if r.translated!=none{block(above:6pt,r.translated)}
      if r.note!=none{block(above:5pt,text(size:10pt,r.note))}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let appendix()={
    let x=s("appendix")
    if not has(x){return}
    pagebreak(weak:true)
    let nodes=x.at("children",default:(x,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"A")
    set math.equation(numbering:"(A1)")
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let stop=if cuts.len()>0{cuts.at(i+1,default:nodes.len())}else{nodes.len()}
      let tag=if cuts.len()>1{[Appendix #(i+1)]}else{[Appendix]}
      show heading.where(level:1):h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([#tag#if h.body!=[Appendix]{[. #h.body]}])))
      if cuts.len()==0{heading(level:1)[Appendix]}
      nodes.slice(start,stop).join()
    }
  }
  let cover()={
    first-title([Cover letter])
    first-title()
    if named{for a in authors{describe-a(a);parbreak()}}
    s("cover-letter")
    for (question,key) in (
      ("Has another manuscript using the same or overlapping data been accepted or published?", "cover-overlap-accepted"),
      ("Has a manuscript using the same or overlapping data been submitted before, or is one under review?", "cover-overlap-submitted"),
      ("Does this manuscript cite all relevant published work of all authors?", "cover-all-cited"),
    ){
      block(width:100%,above:8pt,below:4pt,strong(question))
      if available(key){s(key)}else{emph[Answer and explain any overlap, where applicable.]}
      parbreak()
    }
    section("AI use statement","ai-declaration")
  }
  if mode=="title" {person-page()}
  else if mode=="cover"{cover()}
  else if mode=="artwork"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<sms-source-note>).any(m=>m.value==e.note.location()){e}}
    first-title([Figures and tables])
    capture({flow(s("body"),levels:(5,),numbered:true);s("tables");s("figures");appendix()},source-only:true)
    deferred()
  }
  else if mode=="supplement"{
    first-title([ONLINE APPENDIX])
    if available("supplement"){flow(s("supplement"));refs(lead:1.8pt,gap:1.8pt)}
    else{emph[Fill the Supplement slot to export the online appendix. In-paper appendices remain in the main manuscript.]}
  } else {
    if mode=="review-copy" and named{person-page();if is-content{pagebreak(weak:true)}}
    first-title()
    if named and mode!="review-copy"{for a in authors{describe-a(a);parbreak()}}
    if available("abstract"){heading(numbering:none)[Research Summary];s("abstract");parbreak()}
    section("Managerial Summary","managerial-summary")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    if (available("abstract") or available("managerial-summary")) and available("body"){pagebreak(weak:true)}
    capture({flow(s("body"),levels:(5,),numbered:true);s("tables");s("figures")})
    if named{
      section("Ethics statement","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Data availability","data-availability")
      section("AI Use Statement","ai-declaration")
      section("Funding","funding")
      section("Acknowledgments","acknowledgements")
    }else{
      section("Ethics statement","anonymous-ethics")
      section("Data availability","anonymous-data-availability")
      if available("anonymous-ai-declaration"){section("AI Use Statement","anonymous-ai-declaration")}else{section("AI Use Statement","ai-declaration")}
    }
    refs(lead:1.8pt,gap:1.8pt)
    capture(appendix())
    deferred()
    if mode=="review-copy"{section("Supplementary materials","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is supplied separately.")}
  }
}

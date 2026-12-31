#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.5pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let endnote-counter=counter("snr-note")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<snr-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(left,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sect("Contact details","contact-details")
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    sect("Author note","author-note")
    sect("Acknowledgements","acknowledgements")
    sect("Funding information","funding")
    sect("Competing interests","conflicts")
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
    sect("Author biography","biography")
  }
  let declarations()={
    sect("Data Accessibility",if named{"data-availability"}else{"data-availability-blind"})
    sect("Data and code accessibility",if named{"code-availability"}else{"code-availability-blind"})
    sect("Restrictions on access",if named{"data-restriction"}else{"data-restriction-blind"})
    if available("supplementary-caption"){s("supplementary-caption")}
    else if available("supplement"){block([Supplementary material is supplied separately.])}
    sect("Ethics and consent",if named{"ethics"}else{"ethics-blind"})
    sect("Consent",if named{"consent-participate"}else{"consent-blind"})
    if named{
      sect("Acknowledgements","acknowledgements")
      sect("Funding Information","funding")
      sect("Competing interests","conflicts")
      sect("Authors’ contributions","author-contributions")
      sect("Preregistration","preregistration")
      sect("AI use statement","ai-declaration")
      sect("AI use disclosure","ai-disclosure")
    }else{
      sect("Competing interests","conflicts-blind")
      sect("AI use statement","ai-declaration-blind")
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let endnotes()=context{
    let entries=query(<snr-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("snr-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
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
          supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<snr-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n is supplied separately.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n is supplied separately.]))}
        }
      }else if not source-only{f}else{pdf.artifact([])}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<snr-art>]}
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
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<snr-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<snr-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==table and r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:8pt,sticky:true,emph(r.title))}
      }
      if kind==table{r.body}else{align(center,r.body)}
      if kind==image and r.n!=none{block(width:100%,[#strong[#r.supplement #r.n.] #r.title])
        block(width:100%,[#strong[Alt text:] #if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{r.alt}else{[A meaningful image description is needed.]}])}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let flow(body)=if has(body){
    let ai=if named{s("ai-methods")}else{s("ai-methods-blind")}
    if has(ai){
      let children=body.at("children",default:(body,))
      let j=children.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
      if j==none{body;block([AI use in methods: #ai])}
      else{children.slice(0,j+1).join();block([AI use in methods: #ai]);children.slice(j+1).join()}
    }else{body}
  }
  let main()={flow(s("body"));s("tables");s("figures");if available("appendix"){heading(numbering:none)[Appendix];s("appendix")}}
  let titlepage()={title();ident();if named{sect("Author note","author-note");sect("Author biography","biography");sect("Preregistration","preregistration")}}

  let image-preview(p)={
    p.body
    p.words
    p.captions
    let desc=graphic-alt(p.body).filter(v=>has(v) and number-text(v)!=number-text(p.title) and number-text(v)!="Figure").dedup()
    block(width:100%,[Alt text: #if desc.len()>0{desc.join("; ")}else{[A brief description of the image is needed.]}])
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  let legends()=context{
    let rows=query(<snr-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rows.len()>0 or available("figure-legends"){
      heading(numbering:none)[Figure titles and legends]
      for r in rows{
        if r.n!=none{block(width:100%,[#strong[#r.supplement #r.n:] #r.title])}
        if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{block([Alt text: #r.alt])}
        else{block([Alt text: A brief description of the image is needed.])}
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
      if available("figure-legends"){s("figure-legends")}
    }
  }
  let with-notes(body)={
    show footnote:it=>context{
      endnote-counter.step()
      context{
        let i=endnote-counter.get().first()
        [#metadata((index:i,body:it.body,origin:it.location()))<snr-endnote>#link(label("snr-note-"+str(i)),super(str(i)))]
      }
    }
    body
  }
  if mode=="title"{titlepage();front()}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="figures"{
    show footnote.entry:e=>context{if not query(<snr-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture(main(),source-only:true,tables:false,images:true)
    deferred(image,break-first:false)
    sect("Figure legends","figure-legends")
  }
  else if mode=="supplement"{title();sect("Supplementary material","supplement");refs()}
  else{
    title()
    if named{ident();sect("Author biography","biography");sect("Author note","author-note")}
    front()
    with-notes({
      if mode=="review-copy"{show:oni-figures.with(layout:p=>if p.kind==image{image-preview(p)}else{oni-figure-layout(p)});main()}else{capture(main(),tables:false,images:true)}
      declarations()
    })
    endnotes()
    refs()
    if mode=="review-copy"{
      sect("Figure legends","figure-legends")
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named{sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}
    }else{legends()}
  }
}

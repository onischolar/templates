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
  let revision=g("submission_stage",d:"initial")=="revision"
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:revision)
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
  let table-with-notes(body,key)=context {
    counter("po-local-table-note").update(0)
    {
      show footnote:f=>{
        counter("po-local-table-note").step()
        context{
          let n=counter("po-local-table-note").get().first()
          let mark=range(calc.floor((n - 1)/4)+1).map(_=>("†","‡","§","¶").at(calc.rem(n - 1,4))).join()
          [#super(mark)#metadata((key:key,loc:f.location(),mark:mark,body:f.body))<po-table-note>]
        }
      }
      body
    }
    for item in query(<po-table-note>).filter(m=>m.value.key==key){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
  }
  show footnote.entry:e=>context if not query(<po-table-note>).any(m=>m.value.loc==e.note.location()){e}
  show: oni-figures.with(layout:p=>if p.kind==table{oni-figure-layout((..p,body:table-with-notes(p.body,p.number)))}else{oni-figure-layout(p)})
  show table:set footnote(numbering:n=>("†","‡","§","¶").at(calc.rem(n - 1,4))*(calc.floor((n - 1)/4)+1))
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:(10pt * 1.15 * 1.15 - 10pt),spacing:(10pt * 1.15 * 1.15 - 2pt),justify:revision)
  set footnote.entry(gap:8pt,clearance:12pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"bold",meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    let pieces=authors.enumerate().map(((i,a))=>[#emph(a.name)#super(str(i+1))])
    if pieces.len()>0{
      block(width:100%,[#if pieces.len()==1{pieces.first()}else if pieces.len()==2{pieces.join(" & ")}else{pieces.slice(0,pieces.len()-1).join(", ")+[ and ]+pieces.last()}])
    }
    for (i,a) in authors.enumerate(){
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      block(width:100%,[#super(str(i+1)) #units.join("; ")])
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")){
        let v=a.at(k,default:"")
        if has(v){block(if k=="email"{text(size:10pt,[#v])}else{[#label: #v]})}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sect("Contact details","contact-details")
  }
  let front()={
    let sections=(("Background",("abstract-background",)),("Aims",("abstract-aims","abstract-objective","abstract-objectives")),("Methods",("abstract-method","abstract-methods")),("Results",("abstract-results",)),("Conclusions",("abstract-conclusion","abstract-conclusions")))
    if available("abstract") or sections.any(pair=>pair.at(1).any(available)) or available(if named{"trial-registration"}else{"trial-registration-blind"}){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract");parbreak()}
      for (label,keys) in sections{
        let contents=keys.filter(available).map(s)
        if contents.len()>0{block(width:100%,[#strong[#label:] #contents.join(parbreak())])}
      }
      let reg=if named{"trial-registration"}else{"trial-registration-blind"}
      if available(reg){block(width:100%,[*Trial registration:* #s(reg)])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.sorted(key:lower).join("; ")])}
  }
  let private()=if named{
    sect("Author contributions","author-contributions")
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
    sect("Conflicts of interest","conflicts")
    sect("AI disclosure","ai-declaration")
    sect("Author note","author-note")
  }
  let public()={
    sect("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    sect("Consent to participate",if named{"consent-participate"}else{"consent-blind"})
    sect("Consent for publication",if named{"consent-publication"}else{"consent-publication-blind"})
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"))}else{s("bib_manual")}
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
      if kind==table{table-with-notes(r.body,("replay",i))}else{align(center,r.body)}
      if kind==image and r.n!=none{
        block(width:100%,text(size:10pt,[#strong[#r.supplement #r.n:] #r.title]))
      }else if kind==image and r.title!=none{block(width:100%,text(size:10pt,r.title))}
      if kind==image{block(width:100%,text(size:10pt,[#strong[Alt text:] #if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{r.alt}else{[A meaningful image description is needed.]}]))}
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
  let main()={flow(s("body"));s("tables");s("figures")}
  let titlepage()={title();ident()}
  if mode=="title"{titlepage()}
  else if mode=="figures" or mode=="tables"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<ajil-source-footnote>).any(m=>m.value==e.note.location()) and not query(<po-table-note>).any(m=>m.value.loc==e.note.location()){e}}
    capture(main(),source-only:true)
    deferred(if mode=="figures"{image}else{table},break-first:false)
    sect(if mode=="figures"{"Figure legends"}else{"Table legends"},if mode=="figures"{"figure-legends"}else{"table-legends"})
  }
  else if mode=="supplement"{title();sect("Appendix","appendix");sect("Supporting material","supplement");refs()}
  else{
    titlepage()
    front()
    if mode=="review-copy" or not revision{main()}else{capture(main())}
    sect("Notes","notes")
    private()
    public()
    refs()
    sect("Figure legends","figure-legends")
    sect("Table legends","table-legends")
    if mode=="review-copy"{sect("Appendix","appendix");sect("Supporting material","supplement")}
    else if available("appendix") or available("supplement"){block([Appendices and supporting material accompany the submission separately.])}
  }
}

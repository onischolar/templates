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
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.5pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let endnote-counter=counter("syntax-note")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<syntax-endnote>).any(m=>m.value.origin==e.note.location()){e}}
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
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Author note","note")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block([Corresponding author#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])}
      else if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    sect("Contact details","contact-details")
  }
  let front()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    if ("acknowledgements","funding","ai-declaration","ai-disclosure").any(available){
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements")
      if available("funding"){block([Funding: #s("funding")])}
      if available("ai-declaration"){block([AI use: #s("ai-declaration")])}
      if available("ai-disclosure"){block([AI disclosure: #s("ai-disclosure")])}
    }
    sect("Competing interests","conflicts")
    sect("Author note","author-note")
    sect("Author contributions","author-contributions")
  }
  let declarations()={
    sect("Data accessibility",if named{"data-availability"}else{"data-availability-blind"})
    sect("Ethics",if named{"ethics"}else{"ethics-blind"})
    if not named{sect("Competing interests","conflicts-blind");sect("AI use statement","ai-declaration-blind")}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let endnotes()=context{
    let entries=query(<syntax-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      heading(numbering:none)[Endnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("syntax-note-"+str(e.index))#super(str(e.index)) #e.body])}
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
          supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<syntax-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n appears after the references.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n is supplied separately.]))}
        }
      }else if not source-only{f}else{pdf.artifact([])}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<syntax-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Table appears after the references.\]]))}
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
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<syntax-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<syntax-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==table and r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:8pt,sticky:true,emph(r.title))}
      }
      if kind==table{
        counter(footnote).update(0)
        let marks=("†","‡","§","¶")
        set footnote(numbering:n=>marks.at(calc.rem(n - 1,4)) * (calc.floor((n - 1)/4) + 1))
        r.body
      }else{align(center,r.body)}
      if kind==image and r.n!=none{block(width:100%,[#strong[#r.supplement #r.n.] #r.title])
        block(width:100%,[#strong[Alt text:] #if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{r.alt}else{[A meaningful image description is needed.]}])}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let main()={
    counter(heading).update(0)
    set heading(numbering:"1.1")
    s("body")
    s("tables")
    s("figures")
  }
  let titlepage()={title();ident();private()}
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
    let rows=query(<syntax-art>).map(m=>m.value).filter(r=>r.kind==image)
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
        [#metadata((index:i,body:it.body,origin:it.location()))<syntax-endnote>#link(label("syntax-note-"+str(i)),super(str(i)))]
      }
    }
    body
  }
  if mode=="title"{titlepage()}
  else if mode=="figures"{
    show footnote.entry:e=>context{if not query(<syntax-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture(main(),source-only:true,tables:false,images:true)
    deferred(image,break-first:false)
    sect("Figure legends","figure-legends")
  }
  else if mode=="appendix"{title();sect("Appendix","appendix")}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");refs()}
  else{
    title()
    if named{ident();private()}
    front()
    with-notes({capture(main(),tables:true,images:true);declarations()})
    endnotes()
    refs()
    deferred(table)
    sect("Table notes","table-legends")
    legends()
    if mode=="review-copy"{
      deferred(image)
      sect("Appendix","appendix")
      sect("Supplementary material","supplement")
    }else{
      if available("appendix"){block([Appendices are supplied separately.])}
      if available("supplement"){block([Supporting information accompanies the submission separately.])}
    }
  }
}

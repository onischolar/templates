#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let images-inline=mode=="complete" or g("submission_stage")=="initial-inline"
  let tables-inline=mode=="complete" or g("submission_stage")=="initial-inline"
  let named=not meta.is_blind and mode in ("title","complete","manuscript","cover","toc")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    align(right,str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>emph(it.body)
  show heading.where(level:5):it=>emph(it.body)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)

  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k,required:false)=if available(k) or required{heading(numbering:none,t);if available(k){s(k)};parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let abs()={
    if available("abstract") or g("article_type",d:"original") in ("original","review","brief"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);if available("abstract"){s("abstract")};parbreak()}}
    keys()

  }
  let person(a)={
    {
      show footnote:f=>f
      show footnote.entry:e=>e
      block([#strong(a.name)#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}])
    }
    let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
    if units.len()>0{block(units.join("; "))}
    for (label,v) in (("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Fax",a.at("fax",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#label: #v])}}
    if a.at("corresponding",default:false){block([Corresponding author])}
  }
  let titlepage()={
    title()
    if named{
      if has(g("short_title")){block([Running title: #g("short_title")])}
      if has(g("word_count")){block([Word count: #g("word_count")])}
      for a in authors{person(a)}
      sect("Author details","contact-details")
        if available("acknowledgements") or available("funding") or available("ai-declaration"){heading(numbering:none)[Acknowledgements];s("acknowledgements");if available("ai-declaration"){parbreak();s("ai-declaration")}}
      if available("funding"){block([Funding: #s("funding")])}
      sect("Data availability statement","data-availability",required:true)
      sect("Conflict of interest disclosure","conflicts",required:true)
      sect("Ethics approval statement","ethics")
      sect("Consent statement","consent")
      sect("Permissions","permission")
      sect("Clinical trial registration","trial-registration")
      sect("Author contributions","author-contributions")
      abs()
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let heading-text(x)=if x.func()==text{x.text}else if x.has("children"){x.children.map(heading-text).join("")}else if x.has("body"){heading-text(x.body)}else{""}
  let main-flow(x)={
    let ai=if named{s("ethics-methods")}else{s("ethics-blind")}
    if not has(ai){flow(x);if g("article_type",d:"original") in ("original","brief"){heading(numbering:none)[IRB statement]};return}
    let pieces=if has(x){x.at("children",default:(x,))}else{()}
    let hi=pieces.position(h=>h.func()==heading and heading-text(h.body).match(regex("(?i)^(method|methods|methodology|materials and methods|research methods)$"))!=none)
    if hi==none{flow(x);heading(numbering:none)[IRB statement];ai}
    else{
      let depth=pieces.at(hi).depth
      let stop=range(hi+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth<=depth)
      let idx=if stop==none{pieces.len()}else{stop}
      flow(pieces.slice(0,idx).join()+parbreak()+heading(level:calc.min(4,depth+1),numbering:none,[IRB statement])+ai+parbreak()+pieces.slice(idx).join())
    }
  }
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let note-mark(n)=numbering("a",n)
  let table-body(body,after:none)={
    let entries=find-notes(body)
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context [#metadata(f.location())<export-table-note>#super(note-mark(counter("export-table-note").get().first()))]
      }
      body
    }
    if after!=none{after}
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,[#super(note-mark(i+1)) #f.body])}
  }

  set footnote.entry(gap:15.6pt,clearance:12pt)
  show footnote.entry:e=>context{if mode not in ("figures","tables","captions") and not query(<export-table-note>).any(m=>m.value==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[#v(6pt,weak:true)#p.captions]})
      if p.note!=none{block(p.note)}
    }else{oni-figure-layout(p)}
  })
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
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==image and images-inline or f.kind==table and tables-inline{f}
          else if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — table supplied separately.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — figure supplied separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables-inline and not source-only{t}else{pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table supplied separately.\]]))}
      ])}
      if source-only{
        set heading(bookmarked:false)
        show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:15.6pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:15.6pt,sticky:true,emph(r.title))}
      }
      if r.kind==table{table-body(align(center,r.body))}else{align(center,r.body)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let captions()=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rows.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Figure captions]
      for r in rows{
        block(width:100%,above:15.6pt,below:8pt,[#strong[#r.supplement #r.n] #if r.title!=none{r.title}])
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }

  let body()={main-flow(s("body"));s("tables");s("figures")}
  let appendix()=if available("appendix"){heading(numbering:none)[Appendix];s("appendix")}
  let toc()={
    title()
    if named and authors.len()>0{block(align(center,authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    if available("toc-text"){s("toc-text");parbreak()}
    if available("toc-graphic"){
      show figure:f=>f.body
      show image:set image(width:50mm,height:60mm,fit:"contain")
      align(center,block(width:50mm,height:60mm,{show image:i=>context{let size=measure(i);let factor=calc.min(1,50mm/calc.max(size.width,1pt),60mm/calc.max(size.height,1pt));scale(x:factor*100%,y:factor*100%,reflow:true,i)};s("toc-graphic")}))
    }
  }
  if mode=="toc"{toc()}
  else if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();for a in authors{person(a)};sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supporting information","supplement");if available("supplement"){refs()}}
  else if mode=="appendix"{title();appendix();refs()}
  else if mode in ("figures","tables","captions"){
    capture({s("body");s("tables");s("figures")},source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="captions"{captions();sect("Figure legends","figure-legends")}else{deferred(if mode=="figures"{image}else{table},break-first:false)}
  }
  else{
    if named{titlepage();pagebreak(weak:true)}
    title()
    abs()
    capture(body())
    if not named and available("ai-declaration-blind"){sect("AI disclosure","ai-declaration-blind")}
    refs()
    if mode=="manuscript" and g("submission_stage",d:"initial")=="initial"{deferred(table)}
    captions()
    sect("Figure legends","figure-legends")
    if available("appendix"){if mode=="complete"{pagebreak(weak:true);appendix()}else{block([Appendices are supplied separately.])}}
    if available("supplement"){
      if mode=="complete"{pagebreak(weak:true);sect("Supporting information","supplement")}
      else{block([Supporting information is supplied separately.])}
    }
    if mode=="complete" and (available("toc-text") or available("toc-graphic")){pagebreak(weak:true);toc()}
    else if available("toc-text") or available("toc-graphic"){block([Graphical table of contents entry is supplied separately.])}
    if mode=="complete" and named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","cover","complete","manuscript","acknowledgements")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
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
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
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
  let sect(t,k,always:false)=if available(k) or always{heading(numbering:none,t);if available(k){s(k)};parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let abs()={
    heading(numbering:none)[Abstract]
    {set par(first-line-indent:0pt);s("abstract");parbreak()}
    keys()
  }
  let person(a)={
    let deg=a.at("degrees",default:a.at("degree",default:""))
    block(strong([#a.name#if has(deg){[, #deg]}]))
    let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
    if units.len()>0{block(units.join("; "))}
    for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#label: #v])}}
    if a.at("corresponding",default:false){block([Corresponding author])}
  }
  let titlepage()={
    title()
    if named{
      for a in authors{person(a)}
      sect("Author note","author-note")
      sect("Sources of support","funding",always:true)
      sect("Conflicts of interest","conflicts",always:true)
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — table appears after the references.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — #if mode=="complete"{[figure appears after the references.]}else{[figure supplied separately.]}]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table appears after the references.\]]))}
      ])
      if source-only{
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
      align(center,r.body)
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
  let cover()={
    title()
    if named{
      sect("Cover letter","cover-letter")
      for a in authors{person(a)}
      sect("Originality statement","originality-statement",always:true)
      sect("Lead author signature","cover-signature")
    }
  }
  let content()={
    capture({flow(s("body"));s("tables");s("figures");if available("appendix"){pagebreak(weak:true);heading(numbering:none)[Appendix];flow(s("appendix"))}})
    sect("Ethics statement",if named{"ethics"}else{"anonymous-ethics"},always:true)
    if not named{sect("Funding statement","anonymous-funding",always:true)}
    sect("Consent to participate",if named{"consent-participate"}else{"anonymous-consent"})
    sect("Data availability",if named{"data-availability"}else{"anonymous-data-availability"})
    if named{sect("AI disclosure","ai-declaration")}else{sect("AI disclosure","anonymous-ai-declaration")}
    refs()
    deferred(table)
    if mode=="complete"{deferred(image)}else{captions()}
    if available("supplement"){
      if mode=="complete"{pagebreak(weak:true);sect("Supplementary materials","supplement")}
      else{block([Supplementary materials are supplied separately.])}
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{cover()}
  else if mode=="acknowledgements"{if named{sect("Acknowledgments","acknowledgements")}}
  else if mode=="supplement"{title();sect("Supplementary materials","supplement");if available("supplement"){refs()}}
  else if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({s("body");s("tables");s("figures");s("appendix")},source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="captions"{captions()}else{deferred(if mode=="figures"{image}else{table},break-first:false)}
  }
  else{
    titlepage()
    if named and available("acknowledgements"){pagebreak(weak:true);sect("Acknowledgments","acknowledgements")}
    if available("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true);abs()}
    if available("body"){pagebreak(weak:true);title()}
    content()
    if mode=="complete" and named and ("cover-letter","originality-statement","cover-signature").any(available){pagebreak(weak:true);cover()}
  }
}

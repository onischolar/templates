#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let final=g("stage",d:"initial")=="accepted" and mode=="manuscript"
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show ref:it=>if it.element!=none and it.element.func()==heading{link(it.target,it.element.body)}else{it}
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show footnote:f=>[ (#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry:none
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(text(size:16pt,meta.title))))}
  let sect(t,k,required:false)=if available(k) or required{heading(numbering:none,t);if available(k){s(k)};parbreak()}
  let identity()=if named{
    let cor=authors.filter(a=>a.at("corresponding",default:false))
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in (("Address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#lab: #v])}}
      if a in cor or mode=="complete"{
        let em=a.at("email",default:"")
        if has(em){block([Email: #em])}
      }
    }
    sect("Correspondence","contact-details")
  }
  let abs()={
    if available("abstract"){heading(numbering:none)[Summary];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(g("short_title")){block([Short heading: #g("short_title")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:18pt)}else{s("bib_manual")}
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
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — table appears after the references.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — #[figure appears after the references.]]))}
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
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:8.7pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none and kind!=image{block(width:100%,below:8.7pt,sticky:true,emph(r.title))}
      }
      align(center,r.body)
      if kind!=image{if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};if r.footnotes!=none{r.footnotes}}
    }
  }

  let captions()=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rows.len()>0{
      pagebreak(weak:true)
      heading(numbering:none)[Figure captions]
      for r in rows{
        block(width:100%,above:8.7pt,below:8pt,[#strong[#r.supplement #r.n] #if r.title!=none{r.title}])
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }

  let body()={s("body");s("tables");s("figures")}
  if mode=="title"{title();identity()}
  else if mode=="supplement"{
    title()
    sect("Supplementary material","supplement")
    if available("appendix"){set figure(numbering:"A");sect("Supplementary appendix","appendix")}
    if available("supplement") or available("appendix"){refs()}
  }
  else if mode=="cover"{title();identity();if named{sect("Cover letter","cover-letter");sect("Suggested reviewers","suggested-reviewers")}}
  else{
    title()
    identity()
    abs()
    if final{capture(body())}else{body()}
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"},required:true)
    if named and (available("acknowledgements") or available("funding")){
      heading(numbering:none)[Acknowledgements]
      {set text(style:"italic");s("acknowledgements");parbreak();s("funding");parbreak()}
    }
    if named{sect("Author contribution","author-contributions",required:true)}
    refs()
    sect("Info on the web","web-resources")
    if final{deferred(table);deferred(image);captions()}
    sect("Figure legends","figure-legends")
    if available("appendix") or available("supplement"){
      if mode=="complete"{pagebreak(weak:true);set figure(numbering:"A");sect("Supplementary appendix","appendix");sect("Supplementary material","supplement")}
      else{block([Supplementary material is supplied separately.])}
    }
    if mode=="complete" and named{sect("Suggested reviewers","suggested-reviewers");sect("Cover letter","cover-letter")}
  }
}

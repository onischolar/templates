#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title(note:none)=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,[#strong(meta.title)#note]))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      if a.at("corresponding",default:false){block([Correspondence to: #a.name#if has(a.at("email",default:"")){[: #a.email]}])}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
  }
  let paired(t,k,safe,fallback:none)={
    let value=if named and available(k){s(k)}else{s(safe)}
    if has(value) or has(fallback){heading(numbering:none,t);if has(value){value}else{fallback};parbreak()}
  }
  let statements()={
    paired("Data availability","data-availability","data-availability-blind",fallback:if g("data_status")=="none"{[No data were generated or analysed.]}else{[Data availability statement not provided.]})
    paired("Acknowledgements","acknowledgements","acknowledgements-blind")
    paired("Funding","funding","funding-blind")
    paired("Author contributions","author-contributions","author-contributions-blind",fallback:[Author contributions statement not provided.])
    heading(numbering:none)[Competing interests]
    let normal=("conflicts","competing-interests").map(s).filter(has).dedup()
    let safe=("conflicts-blind","competing-interests-blind").map(s).filter(has).dedup()
    let conflict-text=if named and normal.len()>0{normal}else{safe}
    if conflict-text.len()>0{conflict-text.join(parbreak())}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}else{[Competing interests statement not provided.]}
    parbreak()
    paired("Ethical approval","ethics","ethics-blind",fallback:if g("ethics_status")=="not-required"{[Ethical approval was not required.]}else{[Ethical approval statement not provided.]})
    paired("Informed consent","consent-participate","consent-blind")
    if named{sect("Consent for publication","consent-publication");sect("Permissions","permissions");sect("Credits","credits")}
  }
  let ai-statement()=paired("AI use disclosure","ai-declaration","anonymous-ai-declaration")
  let abs()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    keys()
  }

  let body-methods()={
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let target=parts.position(x=>x.func()==heading and lower(number-text(x.body)) in ("method","methods","materials and methods","methodology","materials & methods"))
    if target!=none{
      let depth=parts.at(target).depth
      let later=range(target+1,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).depth<=depth)
      let stop=if later==none{parts.len()}else{later}
      parts.slice(0,stop).join();ai-statement();parts.slice(stop).join()
    }else{body;ai-statement()}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){x}
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for e in entries {block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n appears in the tables section.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Fig. #n is supplied separately; see the figure legends.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table appears after the references.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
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
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:8pt,sticky:true,emph(r.title))}
      }
      r.body
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let legends()=context{
    let entries=query(<submission-art>).map(x=>x.value).filter(r=>r.kind==image)
    if entries.len()>0 or available("figure-legends"){
      heading(numbering:none)[Figure legends]
      for r in entries{
        if r.n!=none{block(width:100%,above:8pt,below:6pt,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
        else if r.title!=none{block(r.title)}
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
      s("figure-legends")
    }
  }
  let supplement()={
    title();heading(numbering:none)[Supplementary information]
    {
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      s("appendix");s("supplement");s("supplementary")
      sect("Supplementary captions","supplementary-caption")
    }
  }
  let cover()=if named{
    title();author-block();sect("Cover letter","cover-letter");sect("Author note","author-note");statements();ai-statement()
  }
  if mode=="cover"{cover()}
  else if mode=="supplement"{supplement();if ("appendix","supplement","supplementary").any(available){refs()}}
  else{
    title();author-block();abs()
    {
      show footnote:it=>context{
        endnote-counter.step()
        context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      capture({s("introduction");body-methods();s("figures");s("tables")})
    }
    refs();endnotes();legends();{set footnote.entry(separator:none,clearance:0pt,gap:0pt);show footnote.entry:none;show footnote:f=>[ (#f.body)];deferred(table)};statements()
    if mode=="complete"{
      deferred(image);if ("appendix","supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);supplement()}
      if named{sect("Cover letter","cover-letter");sect("Author note","author-note")}
    }else{
      if ("appendix","supplement","supplementary","supplementary-caption").any(available){notice([Appendices and supplementary material are supplied as a separate document.])}
      if named and ("cover-letter","author-note").any(available){notice([Cover letter and author-identifying additional material are supplied separately.])}
    }
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let get(k,default:"")=meta.at(k,default:default)
  let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
  let mode=get("document_part",default:"submission")
  let filled(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind {()}else{meta.authors}
  let author-name(a)={let en=a.at("name_en",default:"");if en in (none,""){a.name}else{en}}
  let unit-name(u)={let en=u.at("name_en",default:"");if en in (none,""){u.name}else{en}}
  let units=authors.map(a=>a.affiliation_list.map(unit-name)).flatten().filter(u=>u not in ("",none)).dedup()
  set document(title:meta.title,author:authors.map(author-name))
  set page(paper:"us-letter",margin:1in,numbering:none,footer:context align(right,counter(page).display("1")))
  set text(font:latin-serif,size:12pt,top-edge:0.8em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:18pt,spacing:18pt)
  set heading(numbering:if get("headings",default:"unnumbered")=="numbered"{"1.1"}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:31.8pt,below:18pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
  let major(body)=heading(level:1,numbering:none,body)
  show quote.where(block:true):q=>block(width:100%,inset:(x:0.4in),{q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
  show raw:set text(size:12pt)
  set figure(numbering:"1",gap:18pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set block(above:18pt,below:18pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  set table(align:left+top,fill:none,inset:(x:4pt,y:9pt),stroke:(_,y)=>(top:if y==0{0.8pt},bottom:if y==0{0.5pt}))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:18pt,spacing:18pt)
  let main-note-number(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==main-note-number and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own+1).filter(it=>it.numbering==main-note-number).len()}
    numbering("1",k)
  }
  set footnote(numbering:main-note-number)
  show table:t=>{
    let table-key=t
    let table-note-number(n)={
      let _key=table-key
      let notes=query(footnote.entry).map(it=>it.note)
      let own=notes.position(it=>it.numbering==table-note-number and counter(footnote).at(it.location()).first()==n)
      let k=if own==none{n}else{notes.slice(0,own+1).filter(it=>it.numbering==table-note-number).len()}
      numbering("a",k)
    }
    set footnote(numbering:table-note-number)
    t
  }
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:18pt,below:18pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:18pt,spacing:18pt)
  show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
  set footnote.entry(clearance:18pt,gap:18pt)

  let title-page()={
  // Separate title leaf; all manuscript components use twelve point type.
  block(width:100%,below:18pt,text(weight:"bold",meta.title))
  if authors.len()>0 {
    block(width:100%,below:18pt,{
      for (i,a) in authors.enumerate(){
        if i>0 {[, ]}
        author-name(a)
        let nums=a.affiliation_list.map(u=>units.position(v=>v==unit-name(u))).filter(n=>n!=none).map(n=>str(n+1)).dedup()
        if nums.len()>0 {super(nums.join(","))}
      }
    })
    for (i,u) in units.enumerate(){block(width:100%,above:0pt,below:18pt)[#super(str(i+1)) #u]}
    for a in authors {
      let email=a.at("email",default:"")
      let orcid=a.at("orcid",default:"")
      if email not in ("",none) or orcid not in ("",none) {
        [#author-name(a)#if email not in ("",none){[: #email]}#if orcid not in ("",none){[; ORCID: #orcid]}]
        parbreak()
      }
    }
  }
  if get("short_title") not in ("",none){[*Running title:* #get("short_title")];parbreak()}
  if authors.len()>0 {
    let i=get("corresponding_index",default:none)
    let mails=authors.enumerate().filter(((n,a))=>a.at("email",default:none) not in (none,""))
    let chosen=if i!=none and i>=1 and i<=authors.len(){authors.at(int(i)-1)}else if mails.len()==1{mails.first().last()}else{none}
    if chosen!=none {
      [*Corresponding author:* #author-name(chosen)#if chosen.at("email",default:"") not in ("",none){[, #chosen.email]}]
      parbreak()
      if get("correspondence_address") not in ("",none){get("correspondence_address");parbreak()}
    } else if get("correspondence_address") not in ("",none) {
      [*Correspondence address:* #get("correspondence_address")];parbreak()
    }
  } else if not meta.is_blind and get("correspondence_address") not in ("",none) {
    [*Correspondence address:* #get("correspondence_address")];parbreak()
  }

  }
  let capture(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ar-art>])
      if not source-only{block(width:100%,[\[#f.supplement #n is included at the end of the manuscript.\]])}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<ar-art>#if not source-only{block(width:100%,[\[This table is included at the end of the manuscript.\]])}])
    }
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ar-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<ar-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    for (i,item) in query(<ar-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if filled(item.num) or filled(item.title){block(width:100%,above:18pt,below:18pt,sticky:kind==table,[#strong(item.num). #item.title])}else{none}
      if kind==table{cap;block(width:6.33in,breakable:true,item.body)}
      else if legends{cap}
      else{align(center,item.body);if mode=="figures"{cap}else{block(width:100%,[#strong(item.num)])}}
      if legends or kind==table{
        if filled(item.translated){block(width:100%,item.translated)}
        if filled(item.note){block(width:100%,item.note)}
        if filled(item.footnotes){item.footnotes}
      }else if mode=="figures"{
        if filled(item.translated){block(width:100%,item.translated)}
        if filled(item.note){block(width:100%,item.note)}
        if filled(item.footnotes){item.footnotes}
      }
    }
  }
  let main-text()={
  if has("abstract"){major[Abstract];{set par(spacing:31.8pt);slots.abstract};parbreak()}
  if get("keywords") not in ("",none){[*Keywords:* #get("keywords")];parbreak()}
  counter(heading).update(0)
  set par(spacing:31.8pt)
  slots.at("body",default:[])
  if has("summary-points"){major[Summary Points];slots.at("summary-points")}
  if has("future-issues"){major[Future Issues];slots.at("future-issues")}
  if not meta.is_blind and has("disclosure"){major[Disclosure Statement];slots.disclosure}
  if not meta.is_blind and has("funding"){major[Funding];slots.funding}
  if not meta.is_blind and has("acknowledgements"){major[Acknowledgments];slots.acknowledgements}

  }
  let components()={
  if has("terms-definitions"){major[Terms and Definitions];slots.at("terms-definitions")}
  if has("reference-annotations"){major[Reference Annotations];slots.at("reference-annotations")}
  if has("related-resources"){major[Related Resources];slots.at("related-resources")}
  if has("sidebar"){major[Sidebar];slots.sidebar}
  if has("appendix"){major[Appendix];slots.appendix}

  }
  let source()={
    main-text()
    components()
    slots.at("figure-legends",default:[])
    slots.at("tables",default:[])
    slots.at("figures",default:[])
  }
  if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    title-page()
    pagebreak(weak:true)
    replay(if mode=="figures"{image}else{table})
    capture(source(),source-only:true)
  }else{
    title-page()
  if has("abstract") or has("body") or has("bibliography") or slots.at("bib_entries",default:()).len()>0 or get("keywords") not in ("",none) {pagebreak(weak:true)}
    if mode=="complete"{main-text()}else{capture(main-text())}
    if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
      pagebreak(weak:true)
      major[Literature Cited]
      if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
        render-bib(slots.at("bibliography",default:[]),size:12pt,hanging-indent:1.5em,leading:18pt,entry-spacing:18pt)
      }else{slots.at("bib_manual")}
    }
    if mode=="complete"{
      components()
      if has("figure-legends"){pagebreak(weak:true);major[Figure Captions];slots.at("figure-legends")}
      if has("tables"){pagebreak(weak:true);slots.tables}
      if has("figures"){pagebreak(weak:true);slots.figures}
    }else{
      capture(components())
      if has("tables"){capture(slots.tables)}
      if has("figures"){capture(slots.figures)}
      if has("figure-legends"){pagebreak(weak:true);major[Figure Captions];capture(slots.at("figure-legends"))}
      context if query(<ar-art>).any(v=>v.value.kind==image){
        if not has("figure-legends"){pagebreak(weak:true);major[Figure Captions]}
        replay(image,legends:true)
      }
      context if query(<ar-art>).any(v=>v.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<ar-art>).any(v=>v.value.kind==image){pagebreak(weak:true);replay(image)}
    }
  }
}

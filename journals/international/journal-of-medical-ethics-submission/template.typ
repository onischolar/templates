#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots=if meta.is_blind {
    let out=slots
    for k in ("ethics","consent-publication","data-availability") {
      let redacted=slots.at(k+"-blind",default:none)
      out.insert(k,if k=="ethics" and redacted in (none,[],[ ]) and slots.at(k,default:none) not in (none,[],[ ]) {[Redacted for peer review.]}else{redacted})
    }
    out
  } else {slots}
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "manuscript")
  let is-title = false
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let degrees = str(get("author_degrees",default:"")).split(";")
  let part(k, title, allow:true) = {
    if allow and has(k) {
      let content = slot(k)
      let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let sections = ()
  let has-abstract = has("abstract")
  let has-body = has("body") or ("introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:1): it => { upper(it) }
  show heading.where(level:2): set text(weight:"bold",style:"normal")
  show heading.where(level:3): set text(weight:"regular",style:"normal")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  set footnote(numbering:"i")
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  // Capture only figure legends for the formal manuscript, leaving review-copy artwork intact.
  show figure.where(kind:image):set figure(alt:"Legend for a separately supplied figure; the original image is intentionally omitted.") if is-main
  show figure.where(kind:image):it=>context {
    if not is-main{it}else{
      let parts=oni-parts(it)
      let n=if it.numbering==none{none}else{numbering(it.numbering,..it.counter.at(it.location()))}
      pdf.artifact([#metadata((parts:parts,caption:it.caption,n:n,supplement:it.supplement))<bmj-legend>])
      if n!=none {block(width:100%,above:4pt,below:4pt,[#it.supplement #n is supplied separately.])}
    }
  }
  let end-legends()=context {
    for q in query(<bmj-legend>) {
      let v=q.value
      let p=v.parts
      if p==none {
        if v.caption!=none{v.caption}
      }else{
        block(width:100%,above:8pt,below:8pt,sticky:p.body.func()==grid or p.translated!=none or p.note!=none,align(left,{
          if p.number!=none{p.number}
          if p.title!=none{if p.number!=none{[. ]};p.title}
        }))
        if p.body.func()==grid {
          show image:none
          show figure.where(kind:"oni-subfigure"):set figure(alt:"Legend for a separately supplied panel; the original panel image is omitted.")
          p.body
        }
        if p.translated!=none{block(width:100%,above:0.35em,sticky:p.note!=none,align(left,p.translated))}
        if p.note!=none{block(width:100%,above:0.35em,align(left,text(size:0.85em,p.note)))}
        p.footnotes
      }
    }
  }
  if mode == "cover" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    part("cover-letter","Cover letter",allow:named)
  } else if mode == "response" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    part("reviewer-response","Response to reviewers")
  } else if mode == "supplement" {
    if meta.title != "" { block(below:12pt,text(size:14pt,weight:"bold",meta.title)) }
    part("appendix","Supplementary material")
    if has("appendix") and has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16pt)
    }
  } else {
  let paragraphs(c,art:false)=if c==none{()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)) {out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let table-chunk(i,c)={
    show figure.where(kind:table):f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<table-position>])}#f]
    c
    parbreak()
  }
  let place-tables(c)=context {
    let chunks=if has("tables") {paragraphs(slot("tables"),art:true).enumerate().map(((i,c))=>table-chunk(i,c))} else {()}
    let labels=query(<table-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next {chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used) {chunk}
  }
  if not is-main or not false {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,{
          for (i,a) in authors.enumerate() {
            if i>0 { [, ] }
            a.name
            let deg=degrees.at(i,default:"")
            if deg!="" { [, #deg] }
            let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
            if marks.len()>0 { super(marks.join(",")) }
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        for a in authors {
          if a.at("present_address",default:"") not in ("",none) {[#strong(a.name): Present address: #a.present_address];parbreak()}
          if a.at("note",default:"") not in ("",none) {[#strong(a.name): #a.note];parbreak()}
        }
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          parbreak()
        }
      }
      if named {
        field("correspondence_address",[Correspondence address:])
        if has("correspondence") { slot("correspondence"); parbreak() }
        field("short_title",[Short title:])
        field("word_count",[Text word count:])
        field("abstract_word_count",[Abstract word count:])
      }
      if named { for (k,title) in sections { part(k,title) } }
    }
  } else {
    if meta.title!="" { block(below:12pt, text(size:14pt,weight:"bold",meta.title)) }
  }
  if not is-title {
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      slot("abstract"); parbreak()
    }
  }
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  place-tables({
    let keys=("introduction","methods","results","discussion")
    let titles=([Introduction],[Methods],[Results],[Discussion])
    let pieces=if has("body"){slot("body").at("children",default:(slot("body"),))}else{()}
    let rank(h)=if h.func()==heading and h.depth==1{
      if h.body in ([Introduction],[INTRODUCTION]){0}else if h.body in ([Methods],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]){1}else if h.body in ([Results],[RESULTS]){2}else if h.body in ([Discussion],[DISCUSSION]){3}else{none}
    }else{none}
    let ethics()=if has("ethics"){block([#strong[Ethics approval:] #slot("ethics")]);parbreak()}
    let addition(j,own-heading:true)={
      if own-heading{part(keys.at(j),titles.at(j))}else if has(keys.at(j)){slot(keys.at(j));parbreak()}
      if j==1{ethics()}
    }
    let current=none
    let done=()
    for h in pieces{
      let j=rank(h)
      if j!=none{
        if current!=none and current not in done{addition(current,own-heading:false);done.push(current)}
        for i in range(j).filter(i=>i not in done){addition(i);done.push(i)}
        current=j
      }
      h
    }
    if current!=none and current not in done{addition(current,own-heading:false);done.push(current)}
    for i in range(4).filter(i=>i not in done){addition(i)}
  })
  part("author-contributions","Author contributions",allow:named)
  part("funding","Funding",allow:named)
  part("competing-interests","Competing interests",allow:named)
  part("consent-publication","Consent for publication")
  part("data-availability","Availability of data and materials")
  part("acknowledgements","Acknowledgments",allow:named)
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
  }
  if is-main{
    if has("figures"){slot("figures")}
    context if query(<bmj-legend>).len()>0 or has("figure-legends"){
      if has("figure-legends"){part("figure-legends","Figure legends")}else{heading(numbering:none)[Figure legends]}
      end-legends()
    }
  }else{
    part("figure-legends","Figure legends")
    part("figures","Figures")
  }
  if not is-main { part("appendix","Supplementary material");part("reviewer-response","Response to reviewers",allow:named);part("cover-letter","Cover letter",allow:named) } else if has("appendix") {
      oni-export-notice("Appendix material: Submit this separately.", "附录需另交。", "附錄須另行提交。")
    }
  }
  }
}

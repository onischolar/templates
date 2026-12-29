#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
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

  let mode = get("document_mode", default: "review-copy")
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
  let abs-parts = (("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-discussion", "Discussion"),)
  let has-abstract = has("abstract") or has("abstract-background") or has("abstract-objectives") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular")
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
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  let capture(content)={
    if not is-main{content}else{
      show figure.where(kind:image).or(figure.where(kind:table)):it=>context{
        let p=oni-parts(it)
        let n=if it.numbering==none{none}else{numbering(it.numbering,..it.counter.at(it.location()))}
        if p==none{it}else{
          pdf.artifact([#metadata((kind:it.kind,p:p,n:n,supplement:it.supplement))<aan-art>])
          if n!=none {block(width:100%,above:4pt,below:4pt,[#it.supplement #n #if it.kind==table{[follows References.]}else{[is supplied separately.]}])}
        }
      }
      show table:it=>pdf.artifact([#metadata((kind:table,p:(body:it,number:none,title:none,note:none,translated:none,footnotes:none),n:none,supplement:[Table]))<aan-art>])
      show image:it=>pdf.artifact([#metadata((kind:image,p:(body:it,number:none,title:none,note:none,translated:none,footnotes:none),n:none,supplement:[Figure]))<aan-art>])
      content
    }
  }
  show footnote.entry:e=>context if not query(<aan-table-note>).any(q=>q.value.loc==e.note.location()){e}
  let table-notes(p,i)={
    counter("aan-table-note-local").update(0)
    {show footnote:f=>context{
      counter("aan-table-note-local").step()
      context{
        let mark=numbering("a",counter("aan-table-note-local").get().first())
        [#super(mark)#metadata((i:i,mark:mark,loc:f.location(),body:f.body))<aan-table-note>]
      }
    };p.body}
    if p.translated!=none{block(p.translated)}
    if p.note!=none{block(p.note)}
    p.footnotes
    context for n in query(<aan-table-note>).filter(q=>q.value.i==i){block(width:100%,above:4pt,[#super(n.value.mark) #n.value.body])}
  }
  let replay(kind)=context{
    for (i,v) in query(<aan-art>).map(q=>q.value).filter(v=>v.kind==kind).enumerate(){
      let p=v.p
      if kind==table{pagebreak(weak:true)}
      if p.number!=none or p.title!=none{
        block(width:100%,above:8pt,below:8pt,sticky:kind==table or p.body.func()==grid or p.translated!=none or p.note!=none,align(left,{
          if p.number!=none{p.number}
          if p.title!=none{if p.number!=none{[. ]};p.title}
        }))
      }
      if kind==table{table-notes(p,i)}else{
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
  if not is-main {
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
  }
  if not is-title {
  if not is-main and (meta.title!="" or authors.len()>0) and (has-abstract or has-body) { pagebreak(weak:true) }
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      if has("abstract-background") or has("abstract-objectives") {
        [*Background and Objectives* #if has("abstract-background"){slot("abstract-background")} #if has("abstract-objectives"){slot("abstract-objectives")}]
        parbreak()
      }
      for (key,title) in abs-parts {
        if has(key) { [#strong(title) #slot(key)]; parbreak() }
      }
    }
  }
  part("classification-of-evidence","Classification of Evidence")
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  part("trial-registration","Trial registration")
  if has-abstract and has-body { pagebreak(weak:true) }
  capture({
    part("introduction","Introduction")
    part("methods","Methods")
    part("results","Results")
    if has("body") { slot("body"); parbreak() }
    part("discussion","Discussion")
  })
  part("take-home-points","Take-home Points")
  part("ethics","Ethics approval and consent to participate")
  part("data-availability","Availability of data and materials")
  part("acknowledgements","Acknowledgments",allow:named)
  part("author-contributions","Author contributions",allow:named)
  part("funding","Funding",allow:named)
  part("competing-interests","Competing interests",allow:named)
  if has("bibliography") {
    pagebreak(weak:true)

    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
  }
  if is-main {
    capture({slot("tables");slot("figures")})
    context if query(<aan-art>).any(q=>q.value.kind==table){replay(table)}
    context if query(<aan-art>).any(q=>q.value.kind==image) or has("figure-legends"){
      pagebreak(weak:true)
      if has("figure-legends"){part("figure-legends","Figure legends")}else{heading(numbering:none)[Figure legends]}
      replay(image)
    }
  }else{
    if has("tables") { pagebreak(weak:true); part("tables","Tables") }
    if has("figure-legends") { pagebreak(weak:true); part("figure-legends","Figure legends") }
    if has("figures") { pagebreak(weak:true); part("figures","Figures") }
  }
  if has("appendix") { pagebreak(weak:true); part("appendix","Supplementary material") }
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout:alt-layout)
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
  let abs-parts = ()
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)
  set document(title:if meta.title=="" { "Untitled manuscript" } else { meta.title },author:authors.map(a=>a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if get("line_numbers",default:true) and mode in ("review-copy","manuscript")
  show selector(figure).or(raw,footnote.entry):set par.line(numbering:none)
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
  let capture-art(content,source-only:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<gsa-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,if f.kind==image{[#f.supplement #n: Figure artwork is supplied separately.]}else{[Insert #f.supplement #n here.]})}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<gsa-art>#if not source-only{block(width:100%,[Insert unnumbered table here.])}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<table-export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<gsa-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
      if not legends and (i>0 or mode=="manuscript"){pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        x.body
      }else{
        if not legends{align(center,x.body)}
        if not images-only{if cap!=none{block(width:100%,cap)};alt-line(meaningful-alt(x.body,x.title))}
      }
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        x.footnotes
      }
    }
  }
  let appendix()=if has("appendix"){
    let a=slot("appendix")
    let nodes=a.fields().at("children",default:(a,))
    if not nodes.any(n=>n.func()==heading and n.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..ns)=>{let vs=ns.pos();if vs.len()==1{[Appendix #numbering("A",vs.first()).]}else{numbering("A.1",..vs)}},supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    show heading.where(level:1): h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    a;parbreak()
  }
  set footnote.entry(separator:none) if mode in ("tables-file","figures-file")
  show footnote.entry:e=>context {
    if not query(<table-export-hidden-note>).any(m=>m.value==e.note.location()){e}
  }
  if mode in ("tables-file","figures-file") {
    capture-art({for k in ("abstract","article-summary","introduction","methods","results","body","discussion","data-availability","acknowledgements","funding","author-contributions","competing-interests","tables","figure-legends","figures"){slot(k)};appendix()},source-only:true)
    deferred(if mode=="tables-file"{table}else{image},images-only:mode=="figures-file")
  } else if mode=="graphical-abstract"{
    set page(numbering:none)
    set figure(numbering:none)
    show: oni-figures
    show figure.caption:none
    slot("graphical-abstract")
  } else if mode == "supplement" {
    if meta.title != "" { block(below:12pt,text(size:14pt,weight:"bold",meta.title)) }
    part("supporting-information","Supplementary material")
    if not has("supporting-information"){appendix()}
    if (has("appendix") or has("supporting-information")) and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
    }
  } else {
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
            if a.at("corresponding",default:false) { super("*") }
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
  } else {
    if meta.title!="" { block(below:12pt, text(size:14pt,weight:"bold",meta.title)) }
  }
  if not is-title {
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  let manuscript-content()={
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (key,title) in abs-parts {
        if has(key) { [#strong(title) #slot(key)]; parbreak() }
      }
    }
  }
  part("article-summary","Article summary")
  part("introduction","Introduction")
  part("methods","Materials and methods")
  part("results","Results")
  if has("body") { slot("body"); parbreak() }
  part("discussion","Discussion")
  if has("data-availability"){part("data-availability","Data availability")}else{heading(numbering:none)[Data availability]}
  part("acknowledgements","Acknowledgments",allow:named)
  part("funding","Funding",allow:named)
  part("author-contributions","Author contributions",allow:named)
  part("competing-interests","Competing interests",allow:named)
  if has("bibliography") {

    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
  }
  part("tables","Tables")
  part("figure-legends","Figure legends")
  part("figures","Figures")
  appendix()
  }
  if is-main{capture-art(manuscript-content());deferred(table);deferred(image,legends:true)}
  else{manuscript-content()}
  if not is-main {part("supporting-information","Supplementary material");part("graphical-abstract","Graphical abstract")}
  else{
    if has("supporting-information"){block[Supplementary material is supplied separately.]}
    if has("graphical-abstract"){block[Graphical abstract is supplied separately.]}
  }
  }
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"), ("ethics","ethics-blind"),("ai-disclosure","ai-disclosure-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(image-alt-values(p.body).filter(a=>a not in (none,"") and a!=number-text(p.title)).dedup())
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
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
  let variant = get("journal_variant", default: "JCEM")
  let other-journal = variant != "JCEM"
  let sections = (("reprint-address", "Reprint requests"), ("disclosure-summary", "Disclosure summary"))
  let abs-parts = (("abstract-context", "Context"), ("abstract-objective", "Objective"), ("abstract-design", "Design"), ("abstract-setting", "Setting"), ("abstract-participants", "Participants"), ("abstract-intervention", "Intervention"), ("abstract-outcomes", "Main Outcome Measures"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)
  set document(title:if meta.title == "" { "Untitled manuscript" } else { meta.title },author:authors.map(a=>a.name))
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
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes,alt:if f.kind==image{image-alt-values(p.body).filter(a=>a not in (none,"") and a!=number-text(p.title)).dedup()}else{()}))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item appears after the references.]}else{[#f.supplement #n appears after the references.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],alt:()))<export-art>#if main{block(above:6pt,below:6pt)[An unnumbered table appears after the references.]}])}
    if main{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=str(n)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else{
        table-body({if not legends{align(center,x.body)};captions})
        if kind==image{alt-line(x.alt)}
        if x.note!=none{block(x.note)}
      }
      if kind==table and x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  if mode=="supplement"{
    if meta.title!=""{heading(numbering:none,meta.title)}
    part("appendix","Supplementary material")
    part("supplementary","Supplementary material")
    if has("bibliography"){heading(numbering:none)[References];render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)}
    else if has("bib_manual"){part("bib_manual","References")}
    return
  }
  {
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
            if a.at("equal_contribution",default:false){super("*")}
            if a.at("corresponding",default:false){footnote([Corresponding author])}
            if a.at("present_address",default:"")!=""{footnote([Present address: #a.present_address])}
            if a.at("note",default:"")!=""{footnote(a.note)}
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        let equal=authors.filter(a=>a.at("equal_contribution",default:false))
        if equal.len()>0{block([#super("*") #equal.map(a=>a.name).join(", ") contributed equally.])}
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          if a.at("orcid",default:"") not in ("",none){[, ORCID: #a.orcid]}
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
      if named {
        for (k,title) in sections { part(k,title) }
        part("funding","Grant or fellowship support")
        part("competing-interests","Disclosure statement")
      }
      part("trial-registration","Clinical trial registration")
    }
  }
  {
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
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  let main-body()={
    part("introduction","Introduction")
    part("methods", if other-journal { "Materials and Methods" } else { "Methods" })
    if has("methods"){part("ethics","Ethics approval and consent to participate");part("ai-disclosure","Disclosure of AI use")}
    part("results","Results")
    if has("body") {
      let pieces=slot("body").at("children",default:(slot("body"),))
      let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Materials and Methods],[Materials and methods]))
      let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
      let stop=if cut==none{pieces.len()}else{cut}
      pieces.slice(0,stop).join()
      if not has("methods"){part("ethics","Ethics approval and consent to participate");part("ai-disclosure","Disclosure of AI use")}
      pieces.slice(stop).join()
      parbreak()
    }else if not has("methods"){part("ethics","Ethics approval and consent to participate");part("ai-disclosure","Disclosure of AI use")}
    part("discussion","Discussion")
  }
  if is-main{source-art(main-body(),main:true)}else{main-body()}
  part("author-contributions","Author contributions",allow:named)
  part("acknowledgements","Acknowledgments",allow:named)
  heading(numbering:none)[Data Availability]
  if has("data-availability"){slot("data-availability")}else{
    let status=get("data_availability_status",default:"statement")
    if status=="published"{[Original data generated and analyzed during this study are included in this article or in the data repositories listed in References.]}
    else if status=="on-request"{[Some or all datasets generated during and/or analyzed during the current study are not publicly available but are available from the corresponding author on reasonable request.]}
    else if status=="not-applicable"{[Data sharing is not applicable to this article as no datasets were generated or analyzed during the current study.]}
    else if status=="restricted"{[Restrictions apply to some or all data generated or analyzed during this study. The corresponding author will on request detail the restrictions and any conditions for access.]}
  }
  if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)}else{slot("bib_manual")}
  }
  if is-main{
    source-art({if has("tables"){slot("tables")};if has("figures"){slot("figures")}},main:true)
    context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];separate-art(table)}
    part("figure-legends","Figure legends")
    context if query(<export-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];separate-art(image)}
    if has("appendix") or has("supplementary"){block([Supplementary material is supplied separately.])}
  }else{
    part("tables","Tables")
    part("figure-legends","Figure legends")
    part("figures","Figures")
    part("appendix","Supplementary material")
    part("supplementary","Supplementary material")
  }
  }
}

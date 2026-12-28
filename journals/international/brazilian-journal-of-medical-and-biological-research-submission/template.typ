#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let s(k) = slots.at(k,default:none)
  let g(k,d:"") = meta.at(k,default:d)
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let keys=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
  let abstract-present=keys.any(k=>has(s(k)))
  let main-keys=("introduction","methods","results","discussion","conclusions","body","figures","tables")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:none,header:context {
    set text(size:11pt)
    grid(columns:(1fr,auto),align:(left,right),g("running_title"),counter(page).display("1"))
  })
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
  set heading(numbering:none)
  show heading: set text(size:11pt,weight:"bold")
  show heading: set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:9pt,weight:"bold")
  show heading.where(level:3):h=>emph[#h.body. ]
  show heading.where(level:4).or(heading.where(level:5)):set text(size:11pt,weight:"regular",style:"italic")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table.header:set text(weight:"bold")
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title) {block(width:100%,below:12pt,sticky:true,strong(meta.title))}
  let pair(label,v)=if has(v) {block(width:100%,above:6pt,[*#label* #v])}
  let field(label,v)=if has(v) {heading(label);v;parbreak()}
  let private(k,label)=if named {field(label,s(k))}
  let safe(k,label)=field(label,if named and has(s(k)) {s(k)} else {s("anonymous-"+k)})
  let author-info()={
    let abbreviations=g("author_abbreviations").split("; ")
    for (i,a) in authors.enumerate() {
      let words=a.name.split(" ").filter(x=>x!="")
      let initials=if words.len()>1 {words.slice(0,words.len()-1).map(x=>x.first()+".").join()+ " "+words.last()} else {a.name}
      let short=abbreviations.at(i,default:"")
      block(width:100%)[#if has(short) {short} else {initials}#if units(a).len()>0 {super(units(a).map(x=>str(orgs.position(y=>y==x)+1)).join(","))}]
    }
    for (i,u) in orgs.enumerate() {block(width:100%)[#super(str(i+1)) #u]}
    if has(g("corresponding_author")) {pair([Corresponding author:],g("corresponding_author"))}
  }
  let title-sheet()={
    title()
    pair([Article type:],g("article_type"))
    pair([Running title:],g("running_title"))
    if named {author-info()}
  }
  let abstract-block()={
    if abstract-present {
      heading[Abstract]
      keys.filter(k=>has(s(k))).map(s).join([ ])
      parbreak()
    }
    if meta.keywords_list.len()>0 {block(width:100%,above:12pt)[*Key words:* #meta.keywords_list.join("; ")]}
  }
  let body-content()={
    let method-details()={
      safe("ethics",[Ethics])
      safe("data-availability",[Data availability])
    }
    let method-done=false
    let conclusion-done=false
    let conclusion=s("conclusions")
    let conclusion-content()=if has(conclusion) {
      parbreak()
      oni-run-in-headings(conclusion,levels:(3,))
    }
    for (k,hd) in (("introduction",[Introduction]),("methods",[Material and Methods]),("body",none),("results",[Results]),("discussion",[Discussion])) {
      if has(s(k)) {
        let c=s(k)
        if hd!=none and not c.at("children",default:(c,)).any(x=>x.func()==heading and x.depth==1) {heading(hd)}
        if k=="body" {
          let els=c.at("children",default:(c,))
          let discussion=if not has(s("discussion")) and has(conclusion) {
            let found=els.enumerate().filter(((i,e))=>e.func()==heading and e.depth==1 and lower(repr(e.body)).contains("discussion")).map(x=>x.first())
            if found.len()>0{found.last()}
          }
          let start=if not method-done {els.position(e=>e.func()==heading and e.depth==1 and lower(repr(e.body)).contains("method"))} else {none}
          let section-end(i)=if i==none {none} else {
            let next=els.slice(i+1).position(e=>e.func()==heading and e.depth==1)
            if next==none {els.len()} else {i+1+next}
          }
          let cut-method=section-end(start)
          let cut-discussion=section-end(discussion)
          let cuts=(cut-method,cut-discussion).filter(x=>x!=none).dedup().sorted()
          let offset=0
          for cut in cuts {
            oni-run-in-headings(els.slice(offset,cut).join(),levels:(3,))
            if cut==cut-method {method-details();method-done=true}
            if cut==cut-discussion {conclusion-content();conclusion-done=true}
            offset=cut
          }
          if offset < els.len(){oni-run-in-headings(els.slice(offset).join(),levels:(3,))}
        } else {
          oni-run-in-headings(c,levels:(3,))
        }
        if k=="methods" {method-details();method-done=true}
        if k=="discussion" and has(conclusion) {conclusion-content();conclusion-done=true}
      }
    }
    if has(conclusion) and not conclusion-done {heading[Discussion];conclusion-content()}
    if not method-done {method-details()}
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")) {
    heading[References]
    render-bib(slots.bibliography,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:0pt)
  }
  let appendix()={
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context [Appendix #numbering(h.numbering,..counter(heading).at(h.location())). #h.body]
      let a=s("appendix")
      if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) {heading(level:1,[Additional material])}
      a
    }
  }
  let has-supp=has(s("supplementary"))
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none {return f}
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode=="main" {
      block(above:6pt,below:6pt)[#f.supplement #numbering(f.numbering,n) #if f.kind==table {[is placed after the references and acknowledgments.]} else {[is included in Export file: artwork; its legend is below.]}]
    }
  }
  let record-table(t)={
    pdf.artifact([#metadata(t)<submission-table>])
    if mode=="main" {block(above:6pt,below:6pt)[This table is placed after the references and acknowledgments.]}
  }
  let table-with-notes(t)=context {
    let key=here()
    {
      show footnote:n=>context {
        pdf.artifact([#metadata((key:key,location:n.location(),body:n.body))<bjmbr-table-note>])
        let notes=query(<bjmbr-table-note>).filter(m=>m.value.key==key)
        let i=notes.position(m=>m.value.location==n.location())
        if i!=none {super(numbering("a",i+1))}
      }
      t
    }
    for (i,m) in query(<bjmbr-table-note>).filter(m=>m.value.key==key).enumerate() {
      block(width:100%,above:3pt)[#super(numbering("a",i+1)) #m.value.body]
    }
  }
  let artwork(kind,content:true)=context {
    for item in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind) {
      block(width:100%,above:12pt,below:5pt,sticky:kind==table)[*#item.supplement #numbering(item.numbering,item.n).* #if item.title!=none {item.title}]
      if content {if kind==table {table-with-notes(item.body)} else {item.body}}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
      parbreak()
    }
    if kind==table and content {
      for t in query(<submission-table>) {table-with-notes(t.value);parbreak()}
    }
  }
  let collected()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    for k in main-keys {
      if has(s(k)) {s(k)}
    }
  }
  show footnote.entry:e=>context {
    if not query(<art-suppressed-note>).any(m=>m.value==e.note.location()) {e}
  }
  let standalone-art()={
    set footnote.entry(separator:[])
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-suppressed-note>])}
      collected()
    }
    if mode!="tables" {artwork(image)}
    if mode!="artwork" or true {artwork(table)}
    if mode!="tables" {field([Figure legends],s("figure-legends"))}
  }
  let statements()={
    private("funding",[Funding])
    private("author-contributions",[Author contributions])
    safe("competing-interests",[Competing interests])
  }
  let note-id="bjmbr-note-"
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:e=>if mode not in ("main","complete","artwork") {e}
  show footnote:n=>if mode not in ("main","complete") {n} else {context {
    let table-notes=query(<bjmbr-table-note>).map(m=>m.value.location)
    let i=query(footnote).filter(x=>x.location() not in table-notes).position(x=>x.location()==n.location())
    if i!=none {super(link(label(note-id+str(i+1)),str(i+1)))}
  }}
  let notes-page()=context {
    let table-notes=query(<bjmbr-table-note>).map(m=>m.value.location)
    let notes=query(footnote).filter(x=>x.location() not in table-notes)
    if notes.len()>0 {
      heading[Footnotes]
      for (i,n) in notes.enumerate() {
        block(width:100%)[#metadata(none)#label(note-id+str(i+1))#super(link(n.location(),str(i+1))) #n.body]
      }
      pagebreak(weak:true)
    }
  }
  if mode=="title-page" {title-sheet()}
  else if mode=="artwork" or mode=="tables" {standalone-art()}
  else if mode=="supplement" {title();appendix();field([Supplementary material],s("supplementary"))}
  else if mode=="cover-letter" {title-sheet();if named {field([Cover letter],s("cover-letter"))}}
  else {
    if named {title-sheet();if abstract-present {pagebreak(weak:true)}} else {title()}
    abstract-block()
    if abstract-present and main-keys.any(k=>has(s(k))) {pagebreak(weak:true)}
    notes-page()
    {
      show figure.where(kind:image):f=>if mode=="main" {record-art(f)} else {f}
      show figure.where(kind:table):f=>if mode=="main" {record-art(f)} else {table-with-notes(f)}
      show table:t=>if mode=="main" {record-table(t)} else {t}
      body-content()
      if has(s("figures")) {s("figures")}
      if has(s("tables")) {s("tables")}
    }
    refs-list()
    private("acknowledgements",[Acknowledgments])
    private("consortium-members",[Consortium members])
    statements()
    if mode=="main" {
      artwork(table)
      context if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) {heading[Figure legends]}
      artwork(image,content:false)
      field([Additional figure legends],s("figure-legends"))
    } else {field([Figure legends],s("figure-legends"))}
    appendix()
    if has-supp {
      if mode=="complete" {field([Supplementary material],s("supplementary"))}
      else {block(above:8pt)[Supplementary material is available in Export file: supplement.]}
    }
    if named and has(s("cover-letter")) and mode=="main" {block[The cover letter is available in Export file: cover-letter.]}
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k,default:none)
  let has(v) = v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"manuscript")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("manuscript","complete","title-page","cover")
  let authors=if named { meta.authors } else { () }
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:10pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt)
  let field(label,value,numbering:none,level:1)={
    if has(value) {
      heading(level:level,numbering:numbering,label)
      value
      parbreak()
    }
  }
  let pair(label,value)={
    if has(value) {
      [*#label:* #value]
      parbreak()
    }
  }
  let title()={
    if has(meta.title) { block(width:100%,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title)) }
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      if authors.len()>0 {
        authors.enumerate().map(((i,a))=>{
          let mark=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
          [#a.name#if has(degrees.at(i,default:"")) { [, #degrees.at(i)] }#if has(mark) { super(mark) }]
        }).join([, ])
        parbreak()
      }
      pair([Group authorship],meta.at("group_authorship",default:""))
      for (i,u) in orgs.enumerate() { [#super(numbering("a",i+1)) #u]; parbreak() }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair([Correspondence],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],meta.at("correspondence_address",default:""))
        pair([Telephone],meta.at("correspondence_phone",default:""))
      }
    }
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-conclusion")
  let abstract-block()={
    if abs-keys.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys,label) in ((("abstract-background","abstract-objective"),[Background]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions","abstract-conclusion"),[Conclusions])) {
        let values=keys.filter(k=>has(s(k))).map(s)
        if values.len()>0 { pair(label,values.join([ ])) }
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:7pt,entry-spacing:7pt) }
      else { s("bib_manual") }
    }
  }
  let appendix()={
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      let doc=s("appendix")
      let parts=doc.at("children",default:(doc,))
      let index=0
      if not parts.any(e=>e.func()==heading and e.depth==1) { heading[Appendix] }
      for e in parts {
        if e.func()==heading and e.depth==1 {
          index+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        } else {
          let arm=calc.max(index,1)
          set figure(numbering:n=>numbering("A.1",arm,n))
          set math.equation(numbering:n=>[(#numbering("A.1",arm,n))])
          e
        }
      }
    }
  }
  let supporting()={
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let body()={
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    if has(s("body")) { s("body"); parbreak() }
    for (label,k) in (([Results],"results"),([Discussion],"discussion"),([Limitations],"limitations"),([Conclusion],"conclusions")) {
      field(label,s(k))
    }
    if named {
      for (label,k) in (([Ethics approval],"ethics"),([Consent],"consent"),([Funding],"funding"),([Role of the funding source],"funding-role"),([Author contributions],"author-contributions"),([CRediT],"credit"),([Declaration of interest],"conflict-of-interest"),([Competing interests],"competing-interests"),([Data availability],"data-availability")) {
        field(label,s(k))
      }
    }
    field([Declaration of generative AI and AI-assisted technologies in the writing process],s("ai-disclosure"))
  }
  let separate-art(kind:none, legends-only:false) = {
    let capture(f)=context {
      let p=oni-parts(f)
      let n=f.counter.at(f.location()).first()
      let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
      pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<separate-artwork-item>])
    }
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<separate-artwork-note>])}
      show figure.where(kind:image):capture
      show figure.where(kind:table):capture
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<separate-artwork-item>])
      for key in ("introduction","methods","body","results","discussion","limitations","conclusions","tables","figures") {
        let value=s(key)
        if value not in (none,"",[],[ ],()) {value}
      }
    }
    context {
      let items=query(<separate-artwork-item>).map(m=>m.value).filter(v=>kind==none or v.kind==kind)
      for (index,item) in items.enumerate() {
        if index>0 and not legends-only {pagebreak(weak:true)}
        let caption=if item.n!=none and item.numbering!=none {
          block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])
        } else {item.title}
        if item.kind==table {
          if not legends-only {caption;item.body}
        } else {
          if not legends-only {align(center,item.body)}
          caption
        }
        if item.translated!=none {block(item.translated)}
        if item.note!=none {block(item.note)}
        item.footnotes
      }
    }
    if kind!=table and s("figure-legends") not in (none,"",[],[ ],()) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context {
    if mode not in ("artwork","figures-file","tables-file","legend-file","figures","tables") or not query(<separate-artwork-note>).any(m=>m.value==e.note.location()) {e}
  }
  if mode=="title-page" { title() }
  else if mode=="cover" { title(); field([Cover letter],s("cover-letter")) }
  else if mode=="highlights" { field([Highlights],s("highlights")) }
  else if mode=="artwork" {
    separate-art()
  }
  else if mode=="visual" {
    field([Visual abstract],s("graphical-abstract"))
    if has(s("graphical-abstract-text")) { s("graphical-abstract-text") }
  } else if mode=="supplement" { title(); supporting(); refs() }
  else {
    title()
    abstract-block()
    counter(heading).update(0)
    body()
    for k in ("figures","tables","figure-legends") { if has(s(k)) { s(k); parbreak() } }
    appendix()
    if named { field([Acknowledgments],s("acknowledgements")) }
    refs()
    if has(s("figures")) and not complete { block(above:7pt)[Submit original artwork as separate files. Select Export mode → Separate artwork to review the supplied files.] }
    if has(s("highlights")) {
      if complete { field([Highlights],s("highlights")) }
      else { block(above:7pt)[Submit the highlights in a separate file. Choose Export mode → Highlights.] }
    }
    if has(s("graphical-abstract")) or has(s("graphical-abstract-text")) {
      if complete { field([Visual abstract],s("graphical-abstract")); s("graphical-abstract-text") }
      else { block(above:7pt)[Submit the visual abstract separately. Choose Export mode → Visual abstract.] }
    }
    if ("supplementary","supplementary-references").any(k=>has(s(k))) {
      if complete { supporting() }
      else { block(above:7pt)[Submit supplementary material as an additional file. Choose Export mode → Supplementary material.] }
    }
    if named and has(s("cover-letter")) {
      if complete { field([Cover letter],s("cover-letter")) }
      else { block(above:7pt)[Choose Export mode → Cover letter for the separate submission letter.] }
    }
  }
}

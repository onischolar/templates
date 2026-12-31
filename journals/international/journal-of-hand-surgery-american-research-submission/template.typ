#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode=meta.at("document_mode", default:"manuscript")
  let main=mode=="manuscript"
  let named= not meta.is_blind and mode in ("complete","title-page","cover","manuscript","review")
  let authors=if named { meta.authors } else { () }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false, first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if main and meta.at("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt)
  let field(label,value,level:1) = {
    if has(value) {
      heading(level:level,numbering:none,label)
      value
      parbreak()
    }
  }
  let pair(label,value) = {
    if has(value) {
      [*#label:* #value]
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading[References]
      if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in) }
      else { s("bib_manual") }
    }
  }
  let study=meta.at("study_type",default:"clinical")
  let title-top() = {
    if has(meta.title) { block(width:100%,below:15.6pt,sticky:true,text(weight:"bold",meta.title)) }
  }
  let title-page() = {
    set par(first-line-indent:0pt)
    title-top()
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) { [, #degree] }#if units(a).len()>0 { super(units(a).map(u=>numbering("a",affiliations.position(v=>v==u)+1)).join(",")) }]
        parbreak()
        pair([Email],a.at("email",default:""))
      }
      for (i,u) in affiliations.enumerate() { [#super(numbering("a",i+1)) #u]; parbreak() }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair([Corresponding author],a.name)
        pair([Address],meta.at("correspondence_address",default:""))
        pair([Telephone],meta.at("correspondence_phone",default:""))
      }
      pair([Running head],meta.at("running_title",default:""))
      if meta.keywords_list.len()>0 { pair([Key words],meta.keywords_list.sorted(key:x=>lower(x)).join("; ")) }
      pair([Suggested reviewers],meta.at("suggested_reviewers",default:""))
      for (label,k) in (([Acknowledgements],"acknowledgements"),([Conflict of interest],"conflict-of-interest"),([Funding],"funding"),([Ethical approval],"ethics"),([Informed consent],"consent"),([Data availability],"data-availability"),([Author contributions],"author-contributions"),([CRediT],"credit")) {
        field(label,s(k))
      }
    }
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
  let abs-present=abs-keys.any(k=>has(s(k)))
  let abstract-block() = {
    set par(first-line-indent:0pt)
    if abs-present {
      heading[Abstract]
      if study=="review" { abs-keys.filter(k=>has(s(k))).map(s).join([ ]); parbreak() } else {
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys,label) in ((( "abstract-background","abstract-objective"),[Purpose]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions])) {
        let values=keys.filter(k=>has(s(k))).map(s)
        if values.len()>0 { pair(label,values.join([ ])) }
      }
      }
    }
    if study=="clinical" { pair([Type of Study],meta.at("study_design",default:"")) }
    if study=="clinical" { pair([Level of Evidence],meta.at("level_of_evidence",default:"")) }
    if study=="basic" { pair([Clinical Relevance],meta.at("clinical_relevance",default:"")) }
    if (study!="clinical" and has(meta.at("level_of_evidence",default:""))) or (study!="basic" and has(meta.at("clinical_relevance",default:""))) {
      if mode=="complete" {
        pair([Level of Evidence],meta.at("level_of_evidence",default:""))
        pair([Clinical Relevance],meta.at("clinical_relevance",default:""))
      } else { block(above:8pt)[This study type does not use the supplied evidence/relevance note. Choose Complete review copy to review it.] }
    }
  }
  let art-number(f)=f.counter.at(f.location()).first()
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none {return f}
    let n=art-number(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if main {
      if f.kind==table {block(above:6pt,below:6pt)[Insert #f.supplement #numbering(f.numbering,n) here. The table is set after the references.]}
      else {block(above:6pt,below:6pt)[#f.supplement #numbering(f.numbering,n) is included in Separate artwork. Its legend follows the references.]}
    }
  }
  let record-table(t)={
    pdf.artifact([
      #metadata(t)<submission-plain-table>
      #if main {block(above:6pt,below:6pt)[Unnumbered table is set after the references.]}
    ])
  }
  let deferred-art(kind)=context {
    for (index,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if kind==table and (mode!="artwork" or index>0) { pagebreak(weak:true) }
      let title=block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none { item.title }
      ])
      if kind==table { title; item.body } else { if mode=="artwork" {align(center,item.body)}; title }
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let print-body() = {
    show figure.where(kind:table): f=>if main {record-art(f)} else {f}
    show figure.where(kind:image): f=>if main {record-art(f)} else {f}
    show table:t=>if main {record-table(t)} else {t}
    field([Introduction],s("introduction"))
    field([Materials and Methods],s("methods"))
    let method-extra()={
      pair([Ethical approval],meta.at("anonymous_ethics",default:""))
      pair([Informed consent],meta.at("anonymous_consent",default:""))
    }
    let content=s("body")
    let is-method(el)=el.func()==heading and el.at("body",default:none) in ([Methods],[METHODS],[Materials and Methods],[Materials and methods])
    let items=if has(content) { content.at("children",default:(content,)) } else { () }
    let in-body=items.any(is-method)
    if has(s("methods")) { method-extra() }
    if has(content) {
      if in-body and not has(s("methods")) {
        let level=none
        let inserted=false
        for el in items {
          if level!=none and el.func()==heading and el.depth<=level and not inserted {
            method-extra()
            inserted=true
          }
          el
          if is-method(el) and level==none { level=el.depth }
        }
        if level!=none and not inserted { method-extra() }
      } else { content }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-extra() }
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Limitations],s("limitations"),level:2)
    if has(s("conclusions")) {
      let doc=s("body")
      let discussion-in-body=has(doc) and doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.body in ([Discussion],[DISCUSSION]))
      if not has(s("discussion")) and not discussion-in-body { heading[Discussion] }
      s("conclusions")
      parbreak()
    }
    field([AI disclosure],s("ai-disclosure"))
  }
  let supplements() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      let doc=s("appendix")
      if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) { heading[Appendix] }
      doc
    }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let has-supp=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  show footnote.entry: e=>context {
    if mode!="artwork" or not query(<artwork-suppressed-note>).any(m=>m.value==e.note.location()) {e}
  }
  let artwork() = {
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<artwork-suppressed-note>])}
      show figure.where(kind:table):record-art
      show figure.where(kind:image):record-art
      show table:record-table
      for k in ("introduction","methods","body","results","discussion","limitations","conclusions") {
        if has(s(k)) {s(k)}
      }
    }
    deferred-art(table)
    context for t in query(<submission-plain-table>) {pagebreak(weak:true);t.value}
    if has(s("tables")) {pagebreak(weak:true);s("tables");parbreak()}
    deferred-art(image)
    if has(s("figures")) {pagebreak(weak:true);s("figures");parbreak()}
    field([Figure legends],s("figure-legends"))
  }
  if mode=="title-page" { title-page() }
  else if mode=="cover" { title-page(); field([Cover letter],s("cover-letter")) }
  else if mode=="supplement" {
    heading[Supplementary material]
    supplements()
    refs()
  } else if mode=="artwork" { artwork() }
  else {
    if mode=="complete" or named {
      title-page()
      if abs-present or has(s("body")) { pagebreak(weak:true) }
    }
    if mode!="complete" or abs-present or has(s("body")) { title-top() }
    abstract-block()
    if abs-present and ("body","introduction","methods","results","discussion").any(k=>has(s(k))) { pagebreak(weak:true) }
    print-body()
    if main {
      {show figure.where(kind:image):record-art
        if has(s("figures")) {s("figures")}
      }
      if has(s("bibliography")) or has(s("bib_manual")) {pagebreak(weak:true)}
      refs()
      context if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) {pagebreak(weak:true);heading[Figure legends]}
      deferred-art(image)
      if has(s("figure-legends")) {s("figure-legends");parbreak()}
      deferred-art(table)
      context for item in query(<submission-plain-table>) {pagebreak(weak:true);item.value}
      if has(s("tables")) {pagebreak(weak:true);s("tables");parbreak()}
    } else {
      refs()
      if has(s("tables")) {pagebreak(weak:true);s("tables");parbreak()}
      if has(s("figures")) {pagebreak(weak:true);s("figures");parbreak()}
      field([Figure legends],s("figure-legends"))
    }
    if has(s("supplementary-legends")) {field([Supplementary Data],s("supplementary-legends"))}
    if named and has(s("cover-letter")) {block(above:8pt)[The cover letter is supplied separately.]}
    if has-supp {
      if mode=="complete" { heading[Supplementary material]; supplements() }
      else { block(above:8pt)[Submit supplementary material separately.] }
    }
  }
}

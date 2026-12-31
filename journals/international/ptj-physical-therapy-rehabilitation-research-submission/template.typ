#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode=meta.at("document_mode", default:"manuscript")
  let complete=mode=="complete"
  let main=mode=="manuscript"
  let named=not meta.is_blind
  let authors=if named { meta.authors } else { () }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false, first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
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
  let title-page() = {
    set par(first-line-indent:0pt)
    if has(meta.title) { block(width:100%,below:15.6pt,sticky:true,align(center,text(weight:"bold",meta.title))) }
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) { [, #degree] }]
        parbreak()
        for u in units(a) { u; parbreak() }
        if a.at("corresponding",default:false) {
          pair([Correspondence],a.at("email",default:""))
          pair([Address], meta.at("correspondence_address", default: ""))
        }
      }
      pair([X/Twitter], meta.at("social_handle", default: ""))
    }
    pair([Main text word count], meta.at("word_count", default: ""))
    pair([Reference count], meta.at("reference_count", default: ""))
    pair([Data elements], meta.at("figure_table_count", default: ""))
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions","abstract-importance","abstract-design","abstract-setting","abstract-participants","abstract-intervention","abstract-outcomes","abstract-relevance")
  let abs-present=abs-keys.any(k=>has(s(k))) or meta.keywords_list.len()>0 or has(meta.at("trial_registration",default:""))
  let beyond-abs=("body","introduction","methods","results","discussion","conclusions","bibliography","bib_manual","appendix","supplementary","supplementary-references","figures","tables","figure-legends","graphical-abstract","graphical-abstract-text").any(k=>has(s(k)))
  let abstract-block() = {
    set par(first-line-indent:0pt)
    if abs-keys.any(k=>has(s(k))) {
      heading[Abstract]
      if has(s("abstract")) { s("abstract");parbreak() }
      let groups=(("abstract-importance",[Importance]),("abstract-objective",[Objective]),("abstract-design",[Design]),("abstract-setting",[Setting]),("abstract-participants",[Participants]),("abstract-intervention",[Intervention(s) or Exposure(s)]),("abstract-outcomes",[Main Outcome(s) and Measure(s)]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]),("abstract-relevance",[Relevance]),)
      let used=groups.map(a=>a.first())
      for (k,l) in groups {
        let keys=if k=="abstract-objective" { ("abstract-background",k) } else if k=="abstract-conclusions" { ("abstract-conclusion",k) } else if k=="abstract-design" { ("abstract-methods",k) } else { (k,) }
        let pieces=keys.filter(k=>has(s(k))).map(s)
        if pieces.len()>0 { pair(l,pieces.join([ ])) }
      }
      for k in abs-keys.filter(k=>k not in used and k not in ("abstract","abstract-background","abstract-conclusion","abstract-methods")) {
        if has(s(k)) { s(k);parbreak() }
      }
    }
    pair([Trial registration], meta.at("trial_registration", default: ""))
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
  }
  let methods-extra() = {
    field([Ethical approval], s(if named{"ethics"}else{"anonymous-ethics"}), level:2)
    field([Informed consent], s(if named{"consent"}else{"anonymous-consent"}), level:2)
    field([Role of the Funding Source], s(if named{"funding-role"}else{"anonymous-funding-role"}), level:2)
    field([AI use in methods],s("ai-methods-disclosure"),level:2)
  }
  let print-body() = {
    field([Introduction], s("introduction"))
    field([Methods], s("methods"))
    let contents=s("body")
    let method-title=([Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Design and Methods],[Methodology])
    let is-method(h)=h.func()==heading and h.at("body",default:none) in method-title
    let items=if has(contents) { contents.at("children",default:(contents,)) } else { () }
    let body-method=has(contents) and items.any(is-method)
    if has(s("methods")) { methods-extra() }
    if has(contents) {
      if body-method and not has(s("methods")) {
        let level=none
        let inserted=false
        for el in items {
          if level!=none and el.func()==heading and el.depth<=level and not inserted {
            methods-extra()
            inserted=true
          }
          el
          if is-method(el) and level==none { level=el.depth }
        }
        if level!=none and not inserted { methods-extra() }
      } else { contents }
      parbreak()
    }
    if not has(s("methods")) and not body-method { methods-extra() }
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    field([Limitations], s("limitations"))
    field([Conclusion], s("conclusions"))
    field([Consent for publication], s("consent-publication"))
    field([Author Notes], s("author-notes"))
  }
  let supplements() = {
    if has(s("appendix")) { context {
      let previous=counter(heading).get()
      counter(heading).update(0)
      set heading(numbering: (..ns) => numbering("A.1", ..ns.pos()), supplement:[Appendix])
      let doc=s("appendix")
      if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) { heading[Appendix] }
      doc
      counter(heading).update(previous)
    } }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let has-supp=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  let artwork() = {
    for k in ("tables","figures","figure-legends") { if has(s(k)) { s(k);parbreak() } }
  }
  let artwork-proof() = {
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
        let p=oni-parts(f)
        let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note})
        pdf.artifact([#metadata(item)<artwork-proof>])
      }
      show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none))<artwork-proof>])
      pdf.artifact({
        print-body()
        s("tables")
        s("figures")
        
      })
    }
    show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) {e}
    context for (i,x) in query(<artwork-proof>).map(m=>m.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      let caption=if has(x.num) or has(x.title) {block(width:100%,sticky:x.kind==table,below:5pt)[#if has(x.supplement) {x.supplement;[ ]}#if has(x.num) {x.num;[. ]}#x.title]}
      if x.kind==table {caption;x.body}else{align(center,x.body);caption}
      if has(x.translated) {x.translated}
      if has(x.note) {x.note}
    }
    if has(s("figure-legends")) {parbreak();s("figure-legends")}
  }
  if mode=="title-page" { title-page() }
  else if mode=="cover" { title-page(); field([Cover letter], s("cover-letter")) }
  else if mode=="supplement" {
    heading[Supplementary material]
    supplements()
    refs()
  } else if mode=="artwork" { artwork-proof() }
  else if mode=="graphical" {
    field([Graphical abstract], s("graphical-abstract"))
    if has(s("graphical-abstract-text")) { s("graphical-abstract-text") }
  } else {
    title-page()
    abstract-block()
    print-body()
    if named {
      field([Preprint], s("preprint"))
      field([Previous presentations], s("previous-presentation"))
      field([Acknowledgments], s("acknowledgements"))
      field([Funding], s("funding"))
      field([Conflict of interest], s("conflict-of-interest"))
      field([Data availability], s("data-availability"))
      field([Author contributions], s("author-contributions"))
      field([CRediT], s("credit"))
    }
    field([Acknowledgments: AI disclosure],s("ai-disclosure"))
    refs()
    artwork()
    if has-supp {
      if complete { heading[Supplementary material]; supplements() }
      else { block(above:8pt)[Supplementary material is supplied separately.] }
    }
    if has(s("graphical-abstract")) or has(s("graphical-abstract-text")) {
      if complete { field([Graphical abstract], s("graphical-abstract")); s("graphical-abstract-text") }
      else { block(above:8pt)[Graphical abstract is supplied separately.] }
    }
    if named and has(s("cover-letter")) { if complete {pagebreak(weak:true);field([Cover letter],s("cover-letter"))}else{block(above:8pt)[The cover letter is supplied separately.]} }
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:10pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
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
    if has(meta.title) { block(width:100%,below:10pt,sticky:true,[#text(size:16pt,weight:"bold",meta.title)#if has(meta.at("abbreviations",default:"")) { footnote(meta.at("abbreviations",default:"")) }]) }
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      if authors.len()>0 {
        authors.enumerate().map(((i,a))=>{
          let mark=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
          [#a.name#if has(degrees.at(i,default:"")) { [, #degrees.at(i)] }#if has(mark) { super(mark) }#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
        }).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(numbering("a",i+1)) #u]; parbreak() }
      let chosen=authors.filter(a=>a.at("corresponding",default:false))
      let contacts=if chosen.len()>0{chosen}else{let candidates=authors.filter(a=>has(a.at("email",default:"")));candidates.slice(0,calc.min(1,candidates.len()))}
      for a in authors.filter(a=>a not in contacts){
        if has(a.at("email",default:"")){pair([Email],a.email)}
        if has(a.at("address",default:"")){pair([Postal address],a.address)}
      }
      for a in contacts {
        pair([Correspondence],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],if has(meta.at("correspondence_address",default:"")){meta.correspondence_address}else{a.at("address",default:"")})
        pair([Telephone],meta.at("correspondence_phone",default:""))
      }
    }
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-conclusion")
  let abstract-block()={
    if abs-keys.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if meta.at("article_type",default:"original")=="review" {
        abs-keys.filter(k=>has(s(k))).map(s).join([ ])
        parbreak()
      } else {
        if has(s("abstract")) { s("abstract"); parbreak() }
        for (keys,label) in ((("abstract-background","abstract-objective"),[Introduction]),(("abstract-methods",),[Materials and Methods]),(("abstract-results",),[Results]),(("abstract-conclusions","abstract-conclusion"),[Conclusion])) {
          let values=keys.filter(k=>has(s(k))).map(s)
          if values.len()>0 { pair(label,values.join([ ])) }
        }
      }
    }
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
    field([Introduction],s("introduction"),numbering:"1.1")
    field([Materials and Methods],s("methods"),numbering:"1.1")
    if has(s("body")) { s("body"); parbreak() }
    for (label,k) in (([Results],"results"),([Discussion],"discussion"),([Limitations],"limitations"),([Conclusion],"conclusions")) {
      field(label,s(k),numbering:"1.1")
    }
    if named {
      for (label,k) in (([Ethics approval],"ethics"),([Consent],"consent"),([Funding],"funding"),([Role of the funding source],"funding-role"),([Author contributions],"author-contributions"),([CRediT],"credit"),([Data availability],"data-availability"),([Acknowledgements],"acknowledgements")) {
        field(label,s(k))
      }
    }
    if named{
      heading(numbering:none)[Declaration of interest]
      if has(s("conflict-of-interest")){s("conflict-of-interest");parbreak()}
      if has(s("competing-interests")){s("competing-interests");parbreak()}
      if not has(s("conflict-of-interest")) and not has(s("competing-interests")) and meta.at("conflict_status",default:"unspecified")=="none"{[Declarations of interest: none];parbreak()}
    }
    field([Declaration of AI and AI-assisted technologies in the writing process],s("ai-disclosure"))
  }
  if mode=="title-page" { title() }
  else if mode=="cover" { title(); field([Cover letter],s("cover-letter")) }
  else if mode=="highlights" { field([Highlights],s("highlights")) }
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
    refs()
    if has(s("highlights")) {
      if complete { field([Highlights],s("highlights")) }
      else { block(above:7pt)[Highlights are supplied separately.] }
    }
    if has(s("graphical-abstract")) or has(s("graphical-abstract-text")) {
      if complete { field([Visual abstract],s("graphical-abstract")); s("graphical-abstract-text") }
      else { block(above:7pt)[Visual abstract is supplied separately.] }
    }
    if ("supplementary","supplementary-references").any(k=>has(s(k))) {
      if complete { supporting() }
      else { block(above:7pt)[Supplementary material is supplied separately.] }
    }
    if named and has(s("cover-letter")) {
      if complete { field([Cover letter],s("cover-letter")) }
      else { block(above:7pt)[The cover letter is supplied separately.] }
    }
  }
}

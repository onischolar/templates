#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","review-copy","manuscript","accepted","cover-letter","bio")
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:0.5in)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular",style:"normal")
  show heading.where(level:1):h=>block(width:100%,above:leading,below:leading,sticky:true,align(center,upper(h.body)))
  show heading.where(level:2):set align(center)
  show heading.where(level:2).or(heading.where(level:3)):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set align(left)
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading: set block(width:100%,above:leading,below:leading,sticky:true)
  show heading: set par(first-line-indent:0pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell: set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry: set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:leading,spacing:leading)
  set math.equation(numbering:"(1)")
  show raw.where(block:true): oni-raw-block
  let section(t,k) = {
    if has(s(k)) {
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title) = if has(t) {block(width:100%,above:0pt,below:leading,sticky:true,align(center,upper(t)))}
  let authors-block() = {
    set par(first-line-indent:0pt)
    for a in authors {
      let ids = aff(a)
      block(width:100%,sticky:true,[#a.name#if ids.len()>0 {[ — #ids.join("; ")]}])
      if a.at("corresponding",default:false) {block([Corresponding author])}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")) {
        if has(field) {block(field)}
      }
    }
  }
  let private(include-conflicts:true)={
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    if include-conflicts{section("Competing interests","conflicts")}
  }
  let refs()=if has(s("bib_manual")){
    block(width:100%,sticky:true,[This journal requires citations in notes rather than a separate bibliography. Manually entered references are retained below for editing before submission.])
    s("bib_manual")
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }
  let abstract()=if has(s("abstract")){
    section("Abstract","abstract")
    let kw=g("keywords")
    if has(kw){block([#strong[Keywords:] #kw])}
  }
  let counts()={
    for (label,k) in (("Text word count","word_count_text"),("Footnote word count","word_count_notes"),("Total word count","word_count_total")){
      if has(g(k)){block([#label: #g(k)])}
    }
  }
  if mode=="title"{
    front-title()
    if named{authors-block();private()}
  }
  else{
    front-title()
    if named and mode=="accepted" and authors.len()>0{
      let note={
        for a in authors{
          let ids=aff(a)
          if ids.len()>0{block([#a.name: #ids.join("; ")])}
        }
        if has(s("acknowledgements")){s("acknowledgements")}
      }
      block(width:100%,sticky:true,align(center,[#upper(authors.map(a=>a.name).join(", "))#if has(note){footnote(numbering:"*",note)}]))
      counter(footnote).update(0)
    }else if named{authors-block();section("Competing interests","conflicts");pagebreak(weak:true)}
    abstract()
    counts()
    s("body")
    appendix()
    section("Figures","figures")
    section("Tables","tables")
    if named and mode=="accepted"{section("Funding","funding");section("Competing interests","conflicts")}else if named{private(include-conflicts:false)}
    refs()
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let decl-empty(k)={
    if k=="ethics" {
      if meta.at("ethics_status",default:"unspecified")=="not-required"{[Ethical approval was not required for this study.]} else{[Not applicable]}
    }else if k in ("conflicts","conflict-of-interest","competing-interests"){
      if meta.at("conflict_status",default:"unspecified")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else if k=="funding"{
      if meta.at("funding_status",default:"unspecified")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else{[Not applicable]}
  }

  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover", "manuscript")
  let authors = if named { g("authors",d:()) } else { () }
  let title = g("title")
  let aff(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else {u.at("name",default:"")}).filter(has).dedup()
  let units = authors.map(aff).flatten().dedup()
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8.7pt,spacing:12pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading: set par(first-line-indent:0pt,leading:8.7pt,spacing:12pt)
  show heading: set block(width:100%,above:20pt,below:8.7pt,sticky:true)
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:8pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true): oni-raw-block
  let section(t,k) = {
    if has(s(k)) {
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title) = if has(t) {block(width:100%,above:0pt,below:8.7pt,sticky:true,align(left,strong(t)))}
  let authors-block() = {
    set par(first-line-indent:0pt)
    for a in authors {
      let ids = aff(a).map(u=>str(units.position(v=>v==u)+1))
      block(width:100%,sticky:true,[#a.name#if ids.len()>0 {super(ids.join(","))}])
      if a.at("corresponding",default:false) {block([Corresponding author])}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")) {
        if has(field) {block(field)}
      }
    }
    for (i,u) in units.enumerate() {block([#super(str(i+1)) #u])}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block(width:100%,above:8.7pt,[Keywords: #meta.keywords_list.join("; ")])}
  }
  let abstract-block() = {
    section("Abstract","abstract")
    keywords()
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Author contributions","author-contributions")
    section("Author note","author-note")
    {
      heading(numbering:none)[Statements and Declarations]
      let dec(t,k) = {
        let value=if has(s(k)){s(k)}else{decl-empty(k)}
        if value not in (none,[],[ ],""){heading(level:2,numbering:none,t);value;parbreak()}
      }
      dec("Ethical considerations","ethics")
      dec("Consent to participate","consent-participate")
      dec("Consent for publication","consent-publication")
      dec("Declaration of conflicting interest","conflicts")
      dec("Funding","funding")
      dec("Data availability","data-availability")
      if has(s("ai-declaration")){dec("AI use statement","ai-declaration")}
    }
  }
  let public() = {

  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else {s("bib_manual")}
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
  let note-counter=counter("humane-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    note-counter.step()
    context {
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<humane-note>#link(label("humane-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context {
    let entries=query(<humane-note>).map(v=>v.value)
    if entries.len()>0 or has(s("endnotes")){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("humane-"+str(e.n))#super(str(e.n)) #e.body])}
      if has(s("endnotes")){s("endnotes")}
    }
  }
  let notice(k,t) = if has(s(k)) {
    block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  }
  if mode=="title" {
    set par(spacing:8pt,leading:6pt)
    show heading: set block(above:12pt,below:6pt)
    front-title()
    if named {authors-block()}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    if named {private()}
  }
  else if mode=="cover" {front-title(t:[Cover letter]);front-title();if named {authors-block();s("cover-letter")}}
  else if mode=="supplement" {front-title(t:[Supplementary material]);front-title();s("supplement");notes()}

  else {
    front-title()
    if named {authors-block()}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    abstract-block()
    s("body")
    if named {private()}
    public()
    appendix()

    if mode=="review-copy" {
      section("Supplementary material","supplement")
      if named {section("Cover letter","cover-letter")}

    } else {
      notice("supplement",[Supplementary material is submitted separately. Select Supplementary material under Export file to export it.])
      notice("cover-letter",[The cover letter is a separate file. Select Cover letter under Export file to export it.])

    }
    notes()
    if has(s("bib_manual")) {heading(numbering:none)[Additional references];s("bib_manual")}
  }
}

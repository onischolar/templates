#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let named = not meta.is_blind and mode in ("manuscript","review-copy","cover")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:7.25pt,spacing:24.5pt,justify:true)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:7.25pt)
  show heading: set block(width:100%,above:17.25pt,below:17.25pt,sticky:true)
  show heading: set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context{
    if it.kind in (table,image){block(width:100%,sticky:it.position==top,align(center,[#strong[#it.supplement #it.counter.display(it.numbering)]. #it.body]))}else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none,stroke:(top:.5pt,bottom:.5pt,left:none,right:none))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:10pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry: _=>none
  show footnote:f=>[ (#f.body)]
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,text(size:14pt,weight:"bold",t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      strong(s("abstract"));parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)

    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      let print-orcid=true
      for a in authors {
        block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
        if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
        if has(a.at("note",default:"")){block(a.note)}
        if has(a.at("phone",default:"")){block([Telephone: #a.phone])}
        if has(a.at("fax",default:"")){block([Fax: #a.fax])}
        if print-orcid and has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("correspondence_fax")){block([Correspondence fax: #g("correspondence_fax")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Present address details","present-address")
  }
  let ai-statement()={
    let keys=if meta.is_blind{("ai-declaration-blind",)}else{("ai-declaration","ai-declaration-blind")}
    let declarations=keys.map(s).filter(x=>x not in (none,"",[],[ ]))
    if declarations.len()>0{
      heading(numbering:none)[AI use disclosure]
      declarations.first();parbreak()
    }
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:10pt,leading:7.25pt,entry-spacing:7.25pt,hanging-indent:.5in)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let paired(t,k,safe,fallback:none)={
    let value=if named and available(k){s(k)}else{s(safe)}
    if has(value) or has(fallback){heading(numbering:none,t);if has(value){value}else{fallback};parbreak()}
  }
  let declarations()={
    if named{section("Acknowledgements","acknowledgements");section("Author contributions","author-contributions");section("Author biography","author-biography")}
    paired("Funding","funding","funding-blind",fallback:if g("funding_status")=="none"{[No funding was received.]}else{[Funding statement not provided.]})
    let conflicts=if named{("conflicts","competing-interests").map(s).filter(has).dedup()}else{("conflicts-blind","competing-interests-blind").map(s).filter(has).dedup()}
    if conflicts.len()>0 or g("conflict_status")=="none"{heading(numbering:none)[Conflicts of interest];if conflicts.len()>0{conflicts.join(parbreak())}else{[No conflicts of interest declared.]}}
    paired("Ethics approval","ethics","ethics-blind",fallback:if g("ethics_status")=="not-required"{[Ethical approval was not required.]}else{none})
    paired("Informed consent","consent-participate","consent-blind")
    paired("Data availability","data-availability","data-availability-blind")
    if named{section("Consent for publication","consent-publication");section("Permissions","permissions")}
    ai-statement()
  }
  let appendix() = {
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }

  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement");s("supplementary")
    section("Supplementary file captions","supplementary-caption")
  }

  if mode=="cover"{first-title(t:[Cover letter]);first-title();if named{ident();s("cover-letter")}}
  else if mode=="supplement"{suppl();if available("supplement") or available("supplementary") or available("supplementary-caption"){refs()}}
  else{
    first-title();if named{ident()}
    abstract()
    s("introduction");s("body");s("tables");s("figures")
    section("Additional figure legends","figure-legends")
    section("Strengths and limitations","limitations");section("Abbreviations","abbreviations")
    declarations();refs();appendix()
    if mode=="review-copy"{
      if ("supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);suppl()}
      if named{section("Cover letter","cover-letter")}
    }else{
      if ("supplement","supplementary","supplementary-caption").any(available){block(width:100%,above:6pt,[Supplementary material is supplied separately.])}
      if named and available("cover-letter"){block(width:100%,above:6pt,[The cover letter is supplied separately.])}
    }
  }
}

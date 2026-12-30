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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context{
    if it.kind in (table,image){block(width:100%,sticky:it.position==top,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]. #it.body]))}else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none)
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry: _=>none
  show footnote:f=>[ (#f.body)]
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract()={
    let keys=(("Background","abstract-background"),("Objective","abstract-objective"),("Methods","abstract-methods"),("Results","abstract-results"),("Discussion","abstract-discussion"),("Conclusions","abstract-conclusions"))
    if available("abstract") or keys.any(x=>available(x.last())){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract");parbreak()}
      for (t,k) in keys{if available(k){block(width:100%,[#strong[#t:] #s(k)]);parbreak()}}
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
        if print-orcid and has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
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
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private()={
    if named{
      section("Acknowledgments","acknowledgements")
      section("Author contributions (CRediT)","author-contributions")
      section("Author biography","author-biography")
    }
    let conflicts=if named and available("conflicts"){s("conflicts")}else{s("conflicts-blind")}
    if has(conflicts){heading(numbering:none)[Conflicts of interest];conflicts;parbreak()}
    else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none)[Conflicts of interest];[The authors declare no conflicts of interest.]}
    let funding=if named and available("funding"){s("funding")}else{s("funding-blind")}
    if has(funding){heading(numbering:none)[Funding];funding;parbreak()}
    let data=if named and available("data-availability"){s("data-availability")}else{s("data-availability-blind")}
    if has(data){heading(numbering:none)[Data availability statement];data;parbreak()}
  }
  let method-statements()={
    let ethics=if named and available("ethics"){s("ethics")}else{s("ethics-blind")}
    let consent=if named and available("consent-participate"){s("consent-participate")}else{s("consent-blind")}
    block(width:100%,above:8pt,[*Ethical approval:* #if has(ethics){ethics}else if g("ethics_status")=="not-required"{[Ethical approval was not required.]}else{[Ethical approval statement not provided.]}])
    if has(consent){block(width:100%,above:8pt,[*Informed consent:* #consent])}
    if named{section("Consent for publication","consent-publication")}
  }
  let body-methods()={
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let target=parts.position(x=>x.func()==heading and lower(number-text(x.body)) in ("method","methods","materials and methods","methodology","materials & methods"))
    if target!=none{
      let depth=parts.at(target).depth
      let later=range(target+1,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).depth<=depth)
      let stop=if later==none{parts.len()}else{later}
      flow(parts.slice(0,stop).join());method-statements();flow(parts.slice(stop).join())
    }else{
      flow(body)
      if has(body) or available("ethics") or available("ethics-blind"){heading(numbering:none)[Ethical considerations];method-statements()}
    }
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

  let collect(content)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<medu-image>])
      block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} appears after the references.]))
    }
    content
  }
  let art()=context{
    for x in query(<medu-image>).map(m=>m.value){
      pagebreak(weak:true)
      figure(x.body,kind:image,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    section("Additional figure captions","figure-legends")
  }
  let content()={s("introduction");body-methods();s("figures");s("tables")}
  if mode=="cover"{first-title(t:[Cover letter]);first-title();if named{ident();s("cover-letter")}}
  else if mode=="supplement"{suppl();if available("supplement") or available("supplementary") or available("supplementary-caption"){refs()}}
  else{
    first-title();if named{ident()}
    abstract()
    collect(content())
    section("Strengths and limitations","limitations")
    section("Abbreviations","abbreviations")
    private();ai-statement();refs();art();appendix()
    if mode=="review-copy"{
      if available("supplement") or available("supplementary") or available("supplementary-caption"){pagebreak(weak:true);suppl()}
      if named{section("Cover letter","cover-letter")}
    }else{
      if ("supplement","supplementary","supplementary-caption").any(available){block(width:100%,above:6pt,[Supplementary material is supplied separately.])}
      if named and available("cover-letter"){block(width:100%,above:6pt,[The cover letter is supplied separately.])}
    }
  }
}

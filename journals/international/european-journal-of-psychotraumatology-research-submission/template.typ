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
  let article=g("article_type",d:"Research paper")
  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: if mode in ("title","review-copy","manuscript","cover"){authors.map(a => a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let review-leading=15.6pt
  let section-gap=calc.max(6pt,review-leading)
  set par(first-line-indent:(amount:.5in,all:true),leading:review-leading,spacing:review-leading,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:section-gap,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"italic",size:11pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:11pt)
  show heading.where(level:4):set text(weight:"regular",size:10pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none)
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true): oni-raw-block
  let first-title(t:title) = {
    if has(t) { block(width:100%,below:section-gap,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    let imrd=false
    let parts=(( "abstract-background",if imrd {[Introduction]}else{[Background]}),("abstract-objective",[Objective]),("abstract-methods",if imrd {[Methods]}else{[Method]}),("abstract-results",[Results]),("abstract-conclusions",if imrd {[Discussion]}else{[Conclusions]}))
    if available("abstract") or parts.any(x=>available(x.first())){
      heading(numbering:none)[Abstract]
      for (k,label) in parts{
        let raw=if k=="abstract-background"{(s("abstract"),if imrd{s("abstract-objective")}else{none}).filter(has).join([ ])}else{none}
        if (k!="abstract-objective" or not imrd) and (available(k) or has(raw)){block(width:100%)[*#label:* #if has(raw){raw;[ ]}#s(k)]}
      }
      section("Trial registration",if named{"trial-registration"}else{"trial-registration-blind"})
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join("; ")])}
    if available("abstract-es"){heading(numbering:none)[Resumen];s("abstract-es");parbreak()}
    if available("keywords-es"){block([*Palabras clave:* #s("keywords-es")])}
    section("Highlights","highlights")
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      let primary=authors.find(a=>a.at("corresponding",default:false))
      if primary==none{primary=authors.find(a=>has(a.at("email",default:"")))}
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false) or has(a.at("orcid",default:"")) or has(a.at("address",default:""))) {
        block([#a.name#if a==primary{[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:review-leading,entry-spacing:review-leading,hanging-indent:.5in)
      } else { s("bib_manual") }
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
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:section-gap,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }
  let ethical-statements()={
    if named{
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
    }else{
      section("Ethics approval","ethics-blind")
      section("Consent","consent-blind")
    }
  }
  let main-body()={
    let body=s("body")
    let pieces=if has(body) and body.has("children"){body.children}else if has(body){(body,)}else{()}
    let in-methods=false
    let did-methods=false
    for part in pieces{
      if part.func()==heading and part.depth==1{
        if in-methods{ethical-statements();did-methods=true}
        in-methods=part.body in ([Method],[Methods],[Materials and methods],[Materials and Methods])
      }
      part
    }
    if in-methods or not did-methods{ethical-statements()}
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    set figure(numbering:"S1")
    s("supplement")
    s("supplementary")
    section("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{first-title();block(article);if named{ident()}}
  else if mode=="supplement"{suppl();refs()}
  else{
    first-title()
    block(article)
    if named{ident()}
    abstract()
    main-body()
    if named{
      section("Data availability statement","data-availability")
      section("Acknowledgments","acknowledgements")
      if available("conflicts"){section("Disclosure statement","conflicts")}
      else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none)[Disclosure statement];[The authors report no competing interests.]}
      section("Funding","funding")
      section("Author contributions","author-contributions")
      section("Declaration of AI-assisted technology use","ai-declaration")
    }else{
      section("Data availability statement","data-availability-blind")
      section("Declaration of AI-assisted technology use","ai-declaration-blind")
    }
    s("tables")
    s("figures")
    section("Additional figure captions","figure-legends")
    refs()
    appendix()
    if mode=="review-copy"{
      if ("supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);suppl()}
    }else if ("supplement","supplementary","supplementary-caption").any(available){
      block([Supplementary material is supplied separately.])
    }
  }
}

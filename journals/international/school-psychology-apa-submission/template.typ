#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let pap=g("journal_profile",d:"school-psychology")=="psychoanalytic-psychology"
  let hop=g("journal_profile",d:"school-psychology")=="history-of-psychology"
  let named = not meta.is_blind and mode in ("title","review-copy","cover","biography","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",header:context {
    set text(size:12pt)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),if has(g("short_title")){upper(g("short_title"))}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:2):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:3):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:6):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>strong([#it.body. ])
  show heading.where(level:5): it=>strong(emph([#it.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  show figure.caption: it => context if it.kind in (table,image) {
    block(width:100%,sticky:true,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
      align(left,[#strong[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering)]}]#linebreak()#emph(it.body)])
    })
  } else {it}
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:top)
  show image.where(alt:none):set image(alt:if hop{"Description not supplied."}else{none})
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    if available("abstract") {
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        s("abstract")
      }
      parbreak()
    }
    if meta.keywords_list.len()>0 { block(width:100%, [#h(.5in)#emph[Keywords: #meta.keywords_list.join(", ")]]) }
    section("Impact and Implications Statement","impact-and-implications")
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:""),if pap{a.at("present_address",default:"")}else{""},if pap{a.at("note",default:"")}else{""}) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Prior dissemination","prior-dissemination")
  }
  let data-note=g("data_statement_on_author_note",d:false)
  let data-for-note()=if available("data-availability"){s("data-availability")}else{s("data-availability-blind")}
  let title-page() = {
    v(48pt)
    first-title()
    if authors.len()>0 {
      let idx(a)=affiliations(a).map(u=>str(all-aff.position(v=>v==u)+1)).join(",")
      let distinct=all-aff.len()>1
      align(center,authors.map(a=>[#a.name#if distinct and idx(a)!=""{super(idx(a))}]).join(", ",last:" and "))
      for (i,u) in all-aff.enumerate() {
        block(width:100%,align(center,[#if distinct{super(str(i+1))}#u]))
      }
    }
    if hop and mode=="title" and has(g("submission_date")){block(width:100%,align(center,g("submission_date")))}
    if available("author-note") or available("contact-details") or available("prior-dissemination") or (pap and authors.any(a=>("present_address","note").any(k=>has(a.at(k,default:""))))) or (data-note and has(data-for-note())) or authors.any(a=>("email","orcid","phone","address").any(k=>has(a.at(k,default:"")))) {
        v(24pt)
        heading(numbering:none)[Author Note]
        s("author-note")
        if available("prior-dissemination"){block([#strong[Prior dissemination:] #s("prior-dissemination")]);parbreak()}
        if data-note and has(data-for-note()){block([#strong[Data Availability Statement:] #data-for-note()]);parbreak()}
        s("contact-details")
        for a in authors {
          let fields=("orcid","address","email","phone").map(k=>a.at(k,default:"")).filter(has)
          if pap and has(a.at("present_address",default:"")){block([#a.name — Present address: #a.present_address])}
          if pap and has(a.at("note",default:"")){block([#a.name — #a.note])}
          if fields.len()>0 {
            block(width:100%,[#a.name: #fields.join("; ")])
          }
        }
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
  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    if not data-note or mode=="cover"{section("Data availability","data-availability")}
    if not (pap or hop) or mode in ("title","cover"){section("AI use statement","ai-declaration")}
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let appendix() = {
    let material=s("appendix")
    if has(material) {
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count) {
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          show heading.where(level:1): it=>block(width:100%,above:12pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix#if count>1{[ #letter]}]#linebreak()#if it.body!=[Appendix]{strong(it.body)}]))
          if cuts.len()==0 {heading(level:1,[Appendix])}
          flow(pieces.slice(start,end).join(),levels:(4,5))
        }
      }
    }
  }

  if mode=="title" {if named{title-page();private()}else{first-title()}}
  else if mode=="supplement" {suppl();appendix();if available("supplement") or available("appendix"){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);first-title();if named{ident();s("cover-letter");private();}}

  else {
    if named{title-page()}else if has(title){v(48pt);first-title()}
    if has(g("submission_date")){block(width:100%,align(center,g("submission_date")))}
    if available("abstract") or meta.keywords_list.len()>0 {pagebreak(weak:true);abstract()}
    if available("body") and (has(title) or available("abstract")) {pagebreak(weak:true)}
    let doc=s("body")
    let bits=if has(doc) and doc.has("children"){doc.children}else{(doc,)}
    let heading-first=bits.find(v=>v!=none and v.func()==heading)
    let intro=heading-first!=none and heading-first.body in ([Introduction],[INTRODUCTION])
    if not intro and available("body"){first-title()}
    {
      show heading.where(level:1): it=>if intro and it.body in ([Introduction],[INTRODUCTION]) {first-title()}else{it}
    let material=s("body")
    let bits=if has(material) and material.has("children"){material.children}else{(material,)}
    let pos=bits.position(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1 and (x.body in ([Method],[Methods],[METHOD],[METHODS]) or (pap and x.body in ([Materials and Methods],[Materials and methods],[Methodology],[MATERIALS AND METHODS],[METHODOLOGY]))))
    let ai-key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let statements()={
      if (pap or hop) and available(ai-key){block([#strong[AI use:] #s(ai-key)]);parbreak()}
      section("Ethics approval","ethics-blind")
      section("Informed consent","consent-blind")
      if not data-note or not named{section("Data availability","data-availability-blind")}
    }
    if pos!=none and (((pap or hop) and available(ai-key)) or available("ethics-blind") or available("consent-blind") or available("data-availability-blind")){
      let next=range(pos+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).depth==1)
      let at=if next==none{bits.len()}else{next}
      flow(bits.slice(0,at).join(),levels:(4,5))
      statements()
      flow(bits.slice(at).join(),levels:(4,5))
    }else{flow(material,levels:(4,5));statements()}
    }

    if named{private()}
    if not (pap or hop) and available("ai-declaration-blind") and not named{section("AI use statement","ai-declaration-blind")}
    refs()
    if available("tables"){pagebreak(weak:true);s("tables")}
    if available("figures"){pagebreak(weak:true);s("figures")}
    appendix()
    if mode=="review-copy" {section("Supplementary material","supplement")}

  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice(if hop{"Supplementary material is supplied separately."}else{"Supplementary material is not included in this main export. Select Supplementary material to view or export it."})}
  }
}

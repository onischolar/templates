#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let authors=if meta.is_blind{()}else{meta.authors}
  let describe-a(a)={
    strong(a.name)
    for field in (aff(a),a.at("address",default:""),a.at("email",default:"")){if has(field){linebreak();field}}
  }
  let section(c,k)={
    if available(k){heading(numbering:none,c);s(k);parbreak()}
  }
  let refs(lead:12pt,gap:12pt)={
    if available("bibliography") or available("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:gap)}else{s("bib_manual")}
    }
  }
  let first-title(..args)={
    let c=args.pos().first(default:meta.title)
    if has(c){block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong(c)))}
  }
  let flow(x,levels:())={
    if has(x){if levels.len()>0{oni-run-in-headings(x,levels:levels)}else{x}}
  }
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:6):set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block

  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>context{
    if it.kind in (table,image){
      block(width:100%,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
    }else{it}
  }

  let named-manuscript=true

  let selected-file=g("document_part",d:"manuscript")
  let mode=if selected-file=="masked" {"manuscript"} else {selected-file}
  let named=not meta.is_blind and (mode in ("title","review-copy","accepted","cover") or named-manuscript)
  set document(title:meta.title,author:if named{authors.map(a=>a.name)}else{()})
  set page(numbering:"1",header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),if has(g("short_title")){upper(g("short_title"))}else{[]},str(counter(page).get().first()))
  },footer:none)
  let ident()={
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors{
      describe-a(a)
      if a.at("corresponding",default:false){linebreak();[Corresponding author]}
      parbreak()
    }
    if g("short_title")!=""{[Short title: #g("short_title")];parbreak()}
    if g("word_count")!=""{[Word count: #g("word_count")];parbreak()}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let title-page()={
    v(48pt)
    first-title()
    if authors.len()>0{
      let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let all-units=authors.map(units).flatten().dedup()
      let distinct=all-units.len()>1
      let relevant(a)=units(a).map(u=>str(all-units.position(v=>v==u)+1)).join(",")
      align(center,authors.map(a=>[#a.name#if distinct and relevant(a)!=""{super(relevant(a))}]).join(", ",last:" and "))
      for (i,u) in all-units.enumerate(){block(width:100%,align(center,[#if distinct{super(str(i+1))}#u]))}
    }
    if available("author-note") or available("contact-details") or authors.any(a=>("email","phone","address","orcid").any(k=>has(a.at(k,default:"")))){
      v(24pt)
      heading(numbering:none)[Author Note]
      s("author-note")
      s("contact-details")
      for a in authors{
        let fields=("orcid","address","email","phone").map(k=>a.at(k,default:"")).filter(has)
        if fields.len()>0{block(width:100%,[#a.name: #fields.join("; ")])}
      }
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let private()={
    section("Identifying footnotes","identifying-footnotes")
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Competing interests","conflicts")
    section("Author contributions","author-contributions")
  }
  let public()={
    section("Ethics statement","ethics")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      {set par(first-line-indent:0pt);s("abstract")}
      parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,[#h(.5in)#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }

  let appendices()={
    let material=s("appendix")
    if has(material){
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        heading(numbering:none)[Appendix#if count>1{[ #letter]}]
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
        }
      }
    }
  }

  let suppl()={
    first-title([Supplementary material])
    if named {for a in authors{block(a.name)}}
    first-title()
    if available("supplement") {s("supplement");parbreak()}
    if available("appendix"){appendices()}
  }

  if mode=="title"{if named{title-page();private()}else{first-title()}}
  else if mode=="supplement"{suppl();if available("supplement") or available("appendix"){refs(lead:15.6pt,gap:15.6pt)}}
  else if mode=="cover"{first-title([Cover letter]);if named{ident();s("cover-letter")}}
  else {
    if named{title-page()}else{
      first-title()
      if has(g("word_count")){block([Word count: #g("word_count")])}
    }
    if not named and has(g("submission_date")){align(center,g("submission_date"))}
    if available("abstract") or available("public-significance"){pagebreak(weak:true)}
    abstract()
    section("Public Significance Statement","public-significance")
    section("General Scientific Summary","general-scientific-summary")
    if available("body") and available("abstract"){pagebreak(weak:true)}
    let material=s("body")
    let pieces=if has(material) and material.has("children"){material.children}else{(material,)}
    let intro=pieces.find(v=>v!=none and v.func()==heading)
    let begins-intro=intro!=none and intro.body in ([Introduction],[INTRODUCTION])
    if not begins-intro and available("body") and available("abstract"){first-title()}
    {
    show heading.where(level:1):it=>if begins-intro and it.body in ([Introduction],[INTRODUCTION]){first-title()}else{it}
    let find-end(names)={
      let at=pieces.position(x=>x!=none and x.func()==heading and x.body in names)
      if at==none{return pieces.len()}
      let depth=pieces.at(at).at("depth",default:1)
      let next=range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)<=depth)
      if next==none{pieces.len()}else{next}
    }
    let extra=((find-end(([Method],[Methods],[METHOD],[METHODS])),"Transparency and Openness","transparency-blind"),(find-end(([Discussion],[General Discussion],[DISCUSSION],[GENERAL DISCUSSION])),"Constraints on Generality","constraints-on-generality")).sorted(key:x=>x.at(0))
    let cursor=0
    for (at,label,key) in extra{
      if available(key){
        flow(pieces.slice(cursor,at).join(),levels:(4,5))
        heading(level:2,numbering:none,label)
        s(key)
        parbreak()
        cursor=at
      }
    }
    flow(pieces.slice(cursor).join(),levels:(4,5))
    }
    if named{public();private()}else{section("Ethics statement","ethics-blind");section("Data availability","data-availability-blind");section("AI use statement","ai-declaration-blind")}
    refs(lead:15.6pt,gap:15.6pt)
    if available("appendix"){appendices()}
    if mode=="review-copy"{section("Supplementary material","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
  }
  if meta.at("document_part",default:"manuscript")=="masked" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
  }
}

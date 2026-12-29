#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    let captions={p.words;p.captions}
    if p.above{captions;p.body}else{p.body;captions}
    if p.note!=none{block(above:6pt,align(left,p.note))}
    p.footnotes
  })
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: if mode in ("title","review-copy","biography","manuscript"){authors.map(a => a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:15.6pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",size:12pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:12pt)
  show heading.where(level:4):set text(weight:"regular",size:12pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:7.8pt),fill:none)
  show table.cell: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table: set text(size:12pt)
  show raw: set text(size:12pt)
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
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)

    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      let print-orcid=g("print_author_orcids",d:true)
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false) or (print-orcid and has(a.at("orcid",default:"")))) {
        block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
        if print-orcid and has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Present address details","present-address")
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let ai-statement()={
    let keys=if meta.is_blind{("ai-declaration-blind",)}else{("ai-declaration","ai-declaration-blind")}
    let declarations=keys.map(s).filter(x=>x not in (none,"",[],[ ]))
    if declarations.len()>0{
      heading(numbering:none)[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]
      declarations.first();parbreak()
    }
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private() = {
    section("CRediT authorship contribution statement","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    if available("conflicts"){section("Declaration of competing interests","conflicts")}else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none)[Declaration of competing interests];[The authors declare no competing interests.]}
    section("Funding","funding")
    section("Data availability","data-availability")
    
  }


  set heading(numbering:if g("section_numbers",d:false){"1.1"}else{none})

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

  let capture(body)={
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<artwork-export>])
      }
    }
    show table:t=>none
    show figure.where(kind:table):none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-source-note>])}
    pdf.artifact(body)
  }
  let artwork(legends:false)=context{
    for (i,x) in query(<artwork-export>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{align(center,x.body)}
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,sticky:true,[#x.supplement #x.n. #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let figures-only(body)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      block(width:100%,breakable:true,{
        if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
        else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
        text(style:"italic",[Figure supplied as a separate artwork file.])
      })
    }
    body
  }
  if mode=="title" {first-title(); if named {ident();private()}}
  else if mode in ("figures","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    if mode=="captions"{section("Additional figure captions","figure-legends")}
    capture({s("body");s("tables");s("figures");appendix()})
    artwork(legends:mode=="captions")
  }
  else if mode=="biography" {first-title(t:[Author biographies]);if named{s("biography")}}
  else if mode=="supplement" {suppl();if available("supplement") or available("supplementary") or available("appendix"){refs()}}
  else if mode=="highlights" {first-title(t:[Highlights]);first-title();s("highlights")}
  else if mode=="graphical-abstract"{set page(width:13cm,height:5cm,margin:0pt,numbering:none);show image:set image(width:100%,height:100%,fit:"contain");show figure:it=>it.body;s("graphical-abstract")}
  else if mode=="cover"{first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}
  else {
    if available("abbreviations"){first-title(t:[#title#footnote(s("abbreviations"))])}else{first-title()}
    if named{ident()}
    abstract()
    let manuscript()={
      let body=s("body")
      let nodes=if not has(body){()}else if body.has("children"){body.children}else{(body,)}
      let buckets=(("Introduction","introduction"),("Methods","methods"),("Results","results"),("Discussion","discussion"),("Conclusion","conclusion"))
      let merged=()
      let shown=()
      for n in nodes{
        merged.push(n)
        if n.func()==heading and n.depth==1{
          for (label,k) in buckets{
            if has(s(k)) and k not in shown and n.body.func()==text and lower(n.body.text)==lower(label){merged.push(parbreak());merged.push(s(k));merged.push(parbreak());shown.push(k)}
          }
        }
      }
      if "introduction" not in shown{section("Introduction","introduction")}
      flow(merged.join())
      for (label,k) in buckets.slice(1){if k not in shown{section(label,k)}}
      s("tables");s("figures");appendix()
    }
    if mode=="manuscript" and g("figures_placement",d:"embedded")=="separate"{figures-only(manuscript())}else{manuscript()}
    section("Additional figure captions","figure-legends")
    if not named or not available("data-availability"){section("Data availability","data-availability-blind")}
    if named{private()}
    ai-statement()
    if named{section("Acknowledgments","acknowledgements")}
    refs()
    if mode=="review-copy" {if available("supplement") or available("supplementary") or available("supplementary-caption"){pagebreak(weak:true);suppl()};if named{section("Author biographies","biography")};section("Highlights","highlights");section("Graphical abstract","graphical-abstract");if named{section("Cover letter","cover-letter")}}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:12pt,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    let lang=meta.at("lang",default:"en-US")
    let localized(en,zh,tw)=if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}
    if omitted-slot("supplement") or omitted-slot("supplementary") {omission-notice(localized("Supplementary material is submitted separately.","补充材料另行提交。","補充資料另行提交。"))}
    if omitted-slot("highlights") {omission-notice(localized("Highlights are submitted separately.","研究亮点另行提交。","研究亮點另行提交。"))}
    if omitted-slot("graphical-abstract"){omission-notice(localized("The graphical abstract is submitted separately.","图形摘要另行提交。","圖形摘要另行提交。"))}
    if named and omitted-slot("cover-letter"){omission-notice(localized("The cover letter is submitted separately.","投稿信另行提交。","投稿信另行提交。"))}
    if named and omitted-slot("biography"){omission-notice([Author biographies are supplied as a separate file.])}
    if omitted-slot("supplementary-caption"){omission-notice([Supplementary file captions are supplied with the separate supplement.])}
  }
}

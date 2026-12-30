#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let alt-required(values,title)={
    let cap=number-text(title)
    let missing(x)=x==none or x=="" or x==cap
    let a=values.filter(x=>not missing(x)).dedup()
    if a.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #a.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
  }

  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let revision=false
  let named = not meta.is_blind and mode in ("title","review-copy","cover","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:if mode=="title"{"us-letter"}else{"a4"},margin:if mode=="title"{1in}else{2cm},numbering:if mode=="title"{none}else{"1"},number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1.1")
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)

  let graphic-alt(c) = {
    if c==none {return ()}
    if c.func()==image {return (c.at("alt",default:none),)}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  show: oni-figures.with(layout:p=>{
    let alt-line()=if p.kind==image{alt-required(graphic-alt(p.body),p.title)}
    if p.above{p.captions;alt-line();v(4pt);p.body}else{p.body;v(4pt);p.captions;alt-line()}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,text(size:18pt,weight:"regular",t)) }
  }
  let paper-title()={first-title();if has(g("subtitle")){first-title(t:g("subtitle"))}}
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 {block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
    if has(g("jel_classification")){block([#strong[JEL classification:] #g("jel_classification")])}
    }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,[#a.name])
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    if has(g("correspondence_fax")){block([Correspondence fax: #g("correspondence_fax")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Present address details","present-address")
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
    section("Funding","funding")
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement");s("supplementary");s("supplementary-caption")
  }

  let endnote-counter = counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if mode in ("figures","tables","captions"){if not query(<ser-source-note>).any(m=>m.value==e.note.location()){e}}else if not revision and not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let note-flow(body)={
  show footnote: it => if revision {[(#it.body)]} else {context {
    endnote-counter.step()
    context {
      let i = endnote-counter.get().first()
      [#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }}
  body
  }
  let endnotes(include-manual:true) = context {
    let entries = query(<submission-endnote>).map(e => e.value)
    if entries.len()>0 or (include-manual and available("notes")) {
      if include-manual {pagebreak(weak:true)}
      heading(numbering:none)[Endnotes]
      set text(size:10pt)
      set par(leading:1.5pt,spacing:1.5pt)
      for e in entries {
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual and available("notes") {s("notes")}
    }
  }
  let appendix()=if available("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }

  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    show figure:f=>context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<ser-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,inset:(left:36pt),{[#f.supplement#if n!=none{[ #n]} is supplied separately.];if p!=none and p.title!=none{block([#f.supplement #n. #p.title])}else if f.caption!=none{f.caption};if f.kind==image{alt-required(graphic-alt(if p==none{f.body}else{p.body}),if p==none{if f.caption==none{[]}else{f.caption.body}}else{p.title})}})}else{f}
      }
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<ser-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,inset:(left:36pt),[Table supplied separately.])}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<ser-source-note>])}
        pdf.artifact(content)
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<ser-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table and x.n==none and x.caption==none{x.body}
        else{figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
      }else if kind==image and x.caption!=none{block(width:100%,below:15.6pt,[#strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{section("Additional figure captions","figure-legends")}
  }
  let main-content()={flow(s("introduction"));flow(s("body"),levels:(3,));s("figures");s("tables");appendix()}
  if mode=="title"{paper-title();if named{ident();private();section("Data availability","data-availability")}}
  else if mode=="cover"{first-title(t:[Cover letter]);paper-title();if named{ident();s("cover-letter")}}
  else if mode=="abstract"{paper-title();abstract()}
  else if mode=="response"{first-title(t:[Response to reviewers]);s("response-to-reviewers")}
  else if mode=="supplement"{suppl();if ("supplement","supplementary","supplementary-caption").any(available){refs()}}
  else if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    collect(main-content(),images:mode!="tables",tables:mode=="tables",source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="captions")
  }
  else{
    paper-title();if named{ident()}
    abstract()
    if revision{note-flow(collect(main-content(),tables:true,images:true,move:true))}else{note-flow(main-content())}
    if named and mode=="review-copy"{private();section("Data availability","data-availability")}else if named and ("acknowledgements","funding","data-availability").any(available){block(width:100%,[Author information is supplied separately on the title page.])}
    section("Data availability","data-availability-blind")
    section("AI use statement",if named and available("ai-declaration"){"ai-declaration"}else{"ai-declaration-blind"})
    refs()
    if revision{if available("notes"){heading(numbering:none)[Additional explanatory text];s("notes")}}else{endnotes()}
    if mode=="review-copy"{section("Supplementary material","supplement");section("Supplementary material","supplementary");section("Supplementary captions","supplementary-caption");if named{section("Cover letter","cover-letter")}}
    else{
      if ("supplement","supplementary","supplementary-caption").any(available){block(width:100%,above:6pt,[Supplementary material is supplied separately.])}
      if available("response-to-reviewers"){block(width:100%,above:6pt,[The response to reviewers is supplied separately.])}
      if named and available("cover-letter"){block(width:100%,above:6pt,[A separate cover letter accompanies the manuscript.])}
    }
  }
}

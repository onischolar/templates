#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults.with(quote-inset:(left:36pt,right:0pt))
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:4pt,spacing:4pt,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:4pt)
  show heading: set block(width:100%,above:16pt,below:16pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>block(width:100%,above:16pt,below:16pt,sticky:true,strong(upper(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):it=>{show figure.caption:c=>block(width:100%,inset:(left:36pt),c);it}
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)

  show: oni-figures
  let first-title(t:title) = {
    if has(t) { block(width:100%,below:16pt,sticky:true,text(size:14pt,weight:"bold",t)) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    if available("abstract"){block(width:100%,above:16pt,below:4pt,sticky:true,strong[Abstract]);s("abstract");parbreak()}
    if meta.keywords_list.len()>0 {block(width:100%,above:16pt,below:4pt,sticky:true,strong[Keywords]);block([#meta.keywords_list.join(", ")])}
    if has(g("word_count")){block(width:100%,above:16pt,below:4pt,sticky:true,strong[Word count]);block([#g("word_count")])}
    }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,[*#a.name*])
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Present address details","present-address")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      block(width:100%,above:16pt,below:16pt,sticky:true,strong[References])
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:4pt,hanging-indent:0pt)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private() = {
    if available("acknowledgements") or available("ai-declaration"){heading(numbering:none)[Acknowledgments];s("acknowledgements");s("ai-declaration");parbreak()}
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Figure credits","figure-credits")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement");s("supplementary");s("supplementary-caption")
  }

  let endnote-counter = counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if mode!="title" and not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let note-flow(body)={
  show footnote: it => context {
    endnote-counter.step()
    context {
      let i = endnote-counter.get().first()
      [#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }
  body
  }
  let endnotes(include-manual:true) = context {
    let entries = query(<submission-endnote>).map(e => e.value)
    if entries.len()>0 or (include-manual and available("notes")) {
      if include-manual {pagebreak(weak:true)}
      heading(numbering:none)[Endnotes]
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
        show heading.where(level:1):h=>block(width:100%,above:24pt,below:4pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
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
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<ae-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} #if tail and f.kind==table{[appears after the references.]}else{[supplied separately.]}]))}else{f}
      }
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<ae-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,if tail{[Table appears after the references.]}else{[Table supplied separately.]}))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<ae-source-note>])}
        pdf.artifact(content)
      }else{content}
    }else{content}
  }
  let title-legends()=context{
    let rows=query(<ae-art>).map(m=>m.value).filter(x=>x.kind==image and x.caption!=none)
    if rows.len()>0{heading(numbering:none)[Figure captions];for r in rows{block(width:100%,[Figure #r.n. #r.caption])}}
  }
  if mode=="title" {first-title();if named{ident();private();section("Data availability","data-availability");set footnote.entry(separator:none);show footnote.entry:none;collect({s("introduction");s("body");s("figures");s("tables")},source-only:true);title-legends()}}
  else if mode=="supplement" {suppl();if ("supplement","supplementary","supplementary-caption").any(available){refs()}}
  else if mode=="abstract" {first-title();abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}
  else {
    first-title()
    if named{ident()}
    abstract()
    if available("epigraph"){block(width:100%,above:16pt,below:4pt,emph(s("epigraph")))}
    if available("epigraph-attribution"){align(right,s("epigraph-attribution"))}
    note-flow({flow(s("introduction"));flow(s("body"));s("figures");s("tables");appendix()})
    if named{private();if available("data-availability"){section("Data availability","data-availability")}else{section("Data availability","data-availability-blind")}}else{section("Ethical considerations","ethics-blind");section("Consent statement","consent-blind");section("Data availability","data-availability-blind");section("AI use statement","ai-declaration-blind")}
    endnotes()
    refs()
    
    
    if mode=="review-copy"{section("Supplementary material","supplement");section("Supplementary material","supplementary");section("Supplementary captions","supplementary-caption");if named{section("Cover letter","cover-letter")}} else if mode == "manuscript" {
      if ("supplement","supplementary","supplementary-caption").any(available) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material is supplied separately.", "补充材料需另交。", "補充材料須另行提交。")))
    }
    if named and available("figure-credits"){block(width:100%,above:6pt,below:6pt,[Full image credits are included on the separate title page.])}
    if named and available("cover-letter"){block(width:100%,above:6pt,below:6pt,[The cover letter is supplied separately.])}
    }
  }
}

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
  let end-ack=true
  let article=g("article_type",d:"Research paper")
  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: if mode in ("title","review-copy","manuscript","cover"){authors.map(a => a.name)}else{()})
  set page(paper:"a4",margin:if g("page_margin",d:"inch")=="25mm"{25mm}else{1in},numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let review-leading=if g("review_line_spacing",d:"double")=="single"{1.8pt}else if g("review_line_spacing",d:"double")=="one-and-half"{8.7pt}else{15.6pt}
  let section-gap=calc.max(6pt,review-leading)
  set par(first-line-indent:(amount:.5in,all:true),leading:review-leading,spacing:review-leading,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:false) and mode in ("manuscript","review-copy")
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:section-gap,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",size:11pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:11pt)
  show heading.where(level:4):set text(weight:"regular",size:10pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:image): set figure(supplement:[Fig.]) if g("figure_label",d:"full")=="short"
  show figure.where(kind:table): set figure.caption(position:if g("table_caption_position",d:"top")=="bottom"{bottom}else{top})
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
    let parts=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if available("abstract") or available("abstract-objective") or parts.any(x=>available(x.first())){
      heading(numbering:none)[Abstract]
      if article in ("Research paper","Review","Research methods","Short report"){
        for (k,label) in parts{
          let raw=if k=="abstract-background"{(s("abstract"),s("abstract-objective")).filter(has).join([ ])}else{none}
          if available(k) or has(raw){
            block(width:100%)[*#label:* #if has(raw){raw;[ ]}#s(k)]
          }
        }
      }else{
        if available("abstract"){s("abstract");parbreak()}
        if available("abstract-objective"){s("abstract-objective");parbreak()}
        for (k,_) in parts{if available(k){s(k);parbreak()}}
      }
    }
    section("Trial registration",if named{"trial-registration"}else{"trial-registration-blind"})
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      let primary=authors.find(a=>a.at("corresponding",default:false))
      if primary==none{primary=authors.find(a=>has(a.at("email",default:"")))}
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false)) {
        block([#a.name#if a==primary{[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    if has(g("consortium_name")){block([Collaborative author group: #g("consortium_name")])}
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
        render-bib(s("bibliography"),size:12pt,leading:review-leading,entry-spacing:review-leading,hanging-indent:.5in)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let ack-nil=g("acknowledgements_status",d:"unspecified")=="nil" and not available("acknowledgements")
  let acknowledgements()=if available("acknowledgements"){section("Acknowledgments","acknowledgements")}else if ack-nil{heading(numbering:none)[Acknowledgments];[Nil];parbreak()}
  let private() = {
    if not end-ack{
      if mode in ("title","review-copy"){acknowledgements()}else if available("acknowledgements") or ack-nil{block(width:100%,[Acknowledgments belong on the separate title page.])}
    }
    section("CRediT authorship contribution statement","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    if mode in ("title","review-copy") or end-ack{
      if available("conflicts"){section("Declaration of competing interests","conflicts")}else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none)[Declaration of competing interests];[The authors declare no competing interests.]}
    }else if available("conflicts") or g("conflict_status",d:"unspecified")=="none"{block(width:100%,[The declaration of competing interests belongs on the separate title page.])}
    if available("funding"){section("Funding","funding")}else if g("funding_status")=="none"{heading(numbering:none)[Funding];[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
    section("Data availability","data-availability")
  }
  set heading(numbering:none)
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
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    if available("supplementary"){parbreak();s("supplementary")}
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
  let has-cover=available("cover-letter")
  if mode=="title" {first-title();block(article);if named {ident()}}
  else if mode in ("figures","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    if mode=="captions"{section("Additional figure captions","figure-legends")}
    capture({s("body");s("tables");s("figures");appendix()})
    artwork(legends:mode=="captions")
  }
  else if mode=="cover" {
    first-title(t:[Cover letter])
    first-title()
    if named{ident();s("cover-letter")}
  }
  else if mode=="supplement" {suppl();if available("supplement") or available("supplementary") or available("appendix"){refs()}}
  else if mode=="highlights" {first-title(t:[Highlights]);first-title();s("highlights")}
  else if mode=="graphical-abstract"{set page(width:13cm,height:5cm,margin:0pt,numbering:none);show image:set image(width:100%,height:100%,fit:"contain");show figure:it=>it.body;s("graphical-abstract")}
  else {
    first-title(t:if available("abbreviations"){[#title#footnote(s("abbreviations"))]}else{title})
    block(article)
    if named{ident()}
    abstract()
    let manuscript()={flow(s("body"));s("tables");s("figures");appendix()}
    if mode=="manuscript" and g("figure_placement",d:"separate")=="separate"{figures-only(manuscript())}else{manuscript()}
    if mode=="review-copy"{section("Additional figure captions","figure-legends")}else if available("figure-legends"){block([Additional figure captions are supplied in the separate captions file.])}
    if not named or not available("data-availability"){section("Data availability","data-availability-blind")}
    if named{private()}
    else{section("Ethics approval","ethics-blind");section("Consent","consent-blind")}
    ai-statement()
    if named{section("Collaborative author group members","consortium-members")}
    if named and end-ack{acknowledgements()}
    refs()
    if mode=="review-copy" {if available("supplement") or available("supplementary") or available("supplementary-caption"){pagebreak(weak:true);suppl()};section("Highlights","highlights");section("Graphical abstract","graphical-abstract");if named and has-cover{heading(numbering:none)[Cover letter];s("cover-letter")}}
  }
  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    let lang=meta.at("lang",default:"en-US")
    let localized(en,zh,tw)=if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}
    if omitted-slot("supplement") or omitted-slot("supplementary") {omission-notice(localized("Supplementary material is submitted separately.","补充材料另行提交。","補充資料另行提交。"))}
    if omitted-slot("highlights") {omission-notice(localized("Highlights are submitted separately.","研究亮点另行提交。","研究亮點另行提交。"))}
    if omitted-slot("graphical-abstract"){omission-notice(localized("The graphical abstract is submitted separately.","图形摘要另行提交。","圖形摘要另行提交。"))}
    if named and has-cover{omission-notice([The cover letter is submitted separately.])}
    if omitted-slot("supplementary-caption"){omission-notice([Supplementary file captions are supplied with the separate supplement.])}
  }
}

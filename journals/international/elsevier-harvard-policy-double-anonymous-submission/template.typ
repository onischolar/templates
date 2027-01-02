#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode=g("document_part",d:"manuscript")
  let target=g("target_journal",d:"generic")
  let jatm=target=="jatm"
  let end-ack=not jatm and (target in ("neurotox","za","zoology","ija") or g("acknowledgments_placement",d:"title-page")=="end-of-manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) or jatm {title} else {"Untitled manuscript"}, author: if mode in ("title","review-copy","biography","manuscript","cover"){authors.map(a => a.name)}else{()})
  set page(paper:"a4",margin:if g("page_margin",d:"inch")=="25mm"{25mm}else{1in},numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let review-leading=if g("review_line_spacing",d:"double")=="single"{1.8pt}else if g("review_line_spacing",d:"double")=="one-and-half"{8.7pt}else{15.6pt}
  let section-gap=calc.max(6pt,review-leading)
  set par(first-line-indent:(amount:.5in,all:true),leading:review-leading,spacing:review-leading,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if (g("line_numbers",d:false) or (target=="zoology" and g("zoology_line_numbers",d:true))) and mode in ("manuscript","review-copy")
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
  show figure.where(kind:image): set figure(supplement:[Fig.]) if g("figure_label",d:"full")=="short" or target in ("za","zoology","ija")
  show figure.where(kind:table): set figure.caption(position:if target!="ija" and g("table_caption_position",d:"top")=="bottom"{bottom}else{top})
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none)
  set table(stroke:(x:none,y:.5pt)) if target in ("za","zoology","jatm","ija")
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true): oni-raw-block
  let letter-notes=target in ("neurotox","za","zoology","ija") or g("table_note_style",d:"number")=="letter"
  let local-table-notes=letter-notes or jatm
  show footnote.entry:e=>context {if not local-table-notes or (not query(<harvard-table-note>).any(m=>m.value.loc==e.note.location()) and (not jatm or not query(<source-note>).any(m=>m.value==e.note.location()))){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("harvard-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        if target in ("za","zoology","ija"){counter(footnote).update(n=>n - 1)}
        context{
          let mark=numbering(if letter-notes{"a"}else{"1"},tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<harvard-table-note>#super(mark)]
        }
      }
      body
    }
    context {
      let notes=query(<harvard-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if jatm and notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show:if local-table-notes{oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(5pt,weak:true)}
    table-body(p.body)
    if not p.above{v(5pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    if not jatm{p.footnotes}
  }else{oni-figure-layout(p)})}else{body=>body}
  let first-title(t:title) = if has(t) { block(width:100%,below:section-gap,sticky:true,align(center,strong(t))) }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
    if has(g("jel_codes")){block([#emph[JEL classification:] #g("jel_codes")])}
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false)) {
        block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
      }
    }
    for (label,key) in (("Correspondence address","correspondence_address"),("Telephone","correspondence_phone"),("Fax","correspondence_fax"),("Word count","word_count"),("Short title","short_title")){
      if has(g(key)){block([#label: #g(key)])}
    }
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
  let refs() = if available("bibliography") or available("bib_manual") {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography") {
      render-bib(s("bibliography"),size:12pt,leading:review-leading,entry-spacing:review-leading)
    } else { s("bib_manual") }
  }
  let ack-nil=g("acknowledgements_status",d:"unspecified")=="nil" and not available("acknowledgements")
  let acknowledgements()=if available("acknowledgements"){section("Acknowledgments","acknowledgements")}else if ack-nil{heading(numbering:none)[Acknowledgments];[Nil];parbreak()}
  let private() = {
    if not end-ack and mode in ("title","review-copy"){acknowledgements()}
    else if not end-ack and (available("acknowledgements") or ack-nil){block(width:100%,[Acknowledgments belong on the separate title page.])}
    if not jatm or mode!="title"{
      section("CRediT authorship contribution statement","author-contributions")
      section("Ethical considerations","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
    }
    if mode in ("title","review-copy") or end-ack{
      if available("conflicts"){section("Declaration of competing interests","conflicts")}else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none)[Declaration of competing interests];[The authors declare no competing interests.]}
    }else if available("conflicts") or g("conflict_status",d:"unspecified")=="none"{block(width:100%,[The declaration of competing interests belongs on the separate title page.])}
    if not jatm or mode!="title"{
      section("Funding","funding")
      section("Data availability","data-availability")
    }
  }
  set heading(numbering:"1.1")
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
    show figure.where(kind:image):set figure(supplement:[Figure]) if target=="zoology"
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    section("Supplementary file captions","supplementary-caption")
  }
  let capture(body)={
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      if p!=none or target=="ija" {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<artwork-export>])
      }
    }
    show selector(table).or(figure.where(kind:table)).or(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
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
  let cover-fields() = {
    let pairs=(("Word count (excluding references)","cover_word_count"),("Number of figures","cover_figure_count"),("Number of tables","cover_table_count"),("Number of references","cover_reference_count"))
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for (name,key) in (if g("cover_count_style",d:"four")=="word-only"{pairs.slice(0,1)}else{pairs}) {if has(g(key)){block([#strong[#name:] #g(key)])}}
  }
  let has-cover=available("cover-letter") or ("cover_word_count","cover_figure_count","cover_table_count","cover_reference_count").any(k=>has(g(k)))
  if mode=="title" {first-title(); if named {ident();private()}}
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
    if named{ident();cover-fields();s("cover-letter")}
  }
  else if mode=="biography" {first-title(t:[Author biographies]);if named{s("biography")}}
  else if mode=="supplement" {suppl();if available("supplement") or available("appendix"){refs()}}
  else if mode=="highlights" {first-title(t:[Highlights]);first-title();s("highlights")}
  else if mode=="graphical-abstract"{set page(width:13cm,height:if target in ("zoology","ija"){auto}else{5cm},margin:0pt,numbering:none);show image:set image(width:100%,height:if target in ("zoology","ija"){auto}else{100%},fit:"contain");show figure:it=>it.body;s("graphical-abstract")}
  else {
    first-title(t:if available("abbreviations"){[#title#footnote(s("abbreviations"))]}else{title})
    if named{ident()}
    abstract()
    if available("nomenclature"){pagebreak(weak:true);section("Nomenclature","nomenclature");pagebreak(weak:true)}
    let manuscript()={
      if jatm or target=="ija"{counter(heading).update(0)}
      set heading(numbering:"1.1") if target=="ija"
      s("body")
      if available("policy-implications"){heading(numbering:"1.1")[Policy implications];s("policy-implications");parbreak()}
      s("tables");s("figures");appendix()
    }
    if mode=="manuscript" and (target in ("neurotox","za","zoology","jatm","ija") or g("figure_placement",d:"separate")=="separate"){figures-only(manuscript())}else{manuscript()}
    section("Additional figure captions","figure-legends")
    if not named or not available("data-availability"){section("Data availability","data-availability-blind")}
    if named{private()}
    ai-statement()
    if named and end-ack{acknowledgements()}
    refs()
    if mode=="review-copy" {if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);suppl()};if named{section("Author biographies","biography")};section("Highlights","highlights");section("Graphical abstract","graphical-abstract");if named and has-cover{heading(numbering:none)[Cover letter];cover-fields();s("cover-letter")}}
  }
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if mode=="manuscript" {
    let lang=meta.at("lang",default:"en-US")
    let localized(en,zh,tw)=if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}
    if available("supplement") {omission-notice(localized("Supplementary material is submitted separately.","补充材料另行提交。","補充資料另行提交。"))}
    if available("highlights") {omission-notice(localized("Highlights are submitted separately.","研究亮点另行提交。","研究亮點另行提交。"))}
    if available("graphical-abstract"){omission-notice(localized("The graphical abstract is submitted separately.","图形摘要另行提交。","圖形摘要另行提交。"))}
    if named and has-cover{omission-notice([The cover letter is submitted separately.])}
    if named and available("biography"){omission-notice([Author biographies are supplied as a separate file.])}
    if available("supplementary-caption"){omission-notice([Supplementary file captions are supplied with the separate supplement.])}
  }
}
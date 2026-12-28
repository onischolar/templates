#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en,zh,tw) = {
    let lang=meta.at("lang",default:"en-US")
    let code=meta.at("lang_code",default:"en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  let available(k) = has(s(k))
  let mode = g("document_part",d:"complete")
  let named = not g("is_blind",d:false) and mode in ("title","review-copy","cover", "complete", "manuscript")
  let authors = if named {g("authors",d:())} else {()}
  let title = g("title")
  let short-title = g("short_title")
  set document(title:title,author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(style:"italic",weight:"regular")
  show heading.where(level:5): set text(style:"italic",weight:"regular")
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let heading0(t) = heading(numbering:none,t)
  let section(t,k) = {
    if available(k) { heading0(t); s(k); parbreak() }
  }
  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let identity() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    if has(short-title) { block([Running title: #short-title]) }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
      if aff.len()>0 {block(aff.join("; "))} else if has(a.at("affiliation",default:"")) {block(a.affiliation)}
      for k in ("address","email","orcid") { if has(a.at(k,default:"")) {block(a.at(k))} }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
  }
  let private() = {
    section("Contact details","contact-details")
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Funding","funding")
    section("Conflict of interest","conflicts")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Data availability","data-availability")
    section("AI use declaration","ai-declaration")
  }
  let public-info() = {
    section("Ethics approval","ethics-blind")
    section("Data availability","data-availability-blind")
    section("Conflict of interest","conflicts-blind")
    section("AI use declaration","ai-declaration-blind")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading0("References")
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
      } else { s("bib_manual") }
    }
  }
  let keywords() = {
    if meta.keywords_list.len()>0 { block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")]) }
  }
  let abstract() = {
    if available("abstract") or available("abstract-background") or available("abstract-objectives") or available("abstract-methods") or available("abstract-results-conclusions") {
      heading0("Abstract")
      set par(first-line-indent:0pt)
      if available("abstract") {s("abstract");parbreak()}
      if available("abstract-background") {block(width:100%,[#strong[Background:] #s("abstract-background")])}
      if available("abstract-objectives") {block(width:100%,[#strong[Objectives:] #s("abstract-objectives")])}
      if available("abstract-methods") {block(width:100%,[#strong[Methods:] #s("abstract-methods")])}
      if available("abstract-results-conclusions") {block(width:100%,[#strong[Results and Conclusions:] #s("abstract-results-conclusions")])}
    }
    if available("practitioner-known") or available("practitioner-adds") or available("practitioner-implications") {
      heading0("Lay Summary")
      for (label,k) in (
        ("What is currently known about this topic?","practitioner-known"),
        ("What does this paper add?","practitioner-adds"),
        ("Implications for practice/or policy","practitioner-implications"),
      ) {
        if available(k) {
          block(width:100%,above:12pt,below:6pt,sticky:true,emph(label))
          s(k)
          parbreak()
        }
      }
    }
    keywords()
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
  let supplement() = {
    first-title(t:[Supplementary material])
    first-title()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement")
    appendix()
  }
  set footnote.entry(separator:none) if mode in ("figures","tables","figure-captions")
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(k,legends:false)={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==k{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((raw:false,body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:t=>if k==table{context{pdf.artifact([#metadata((raw:true,body:t))<export-art>])}}
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode=="title" {first-title();if named {identity();private()}}
  else if mode=="supplement" {supplement();if available("supplement") or available("appendix"){refs()}}
  else if mode=="figures" {first-title(t:[Figures]);artwork(image)}
  else if mode=="tables" {first-title(t:[Tables]);artwork(table)}
  else {
    first-title()
    if named {identity()}
    abstract()
    s("body")
    public-info()
    if named {private()}
    refs()
    if mode!="revision" {
      section("Additional figures","figures")
      section("Additional tables","tables")
    }
    if mode in ("complete","review-copy") {section("Supplementary material","supplement");appendix()}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))

  if meta.at("document_part",default:"complete")=="manuscript" {
    if omitted-slot("appendix") {omission-notice("Appendix material is not included in this main export. Select Separate supplements and appendices to view or export it.")}
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplements and appendices to view or export it.")}
  }
  if meta.at("document_part",default:"complete")=="revision" {
    if omitted-slot("appendix") {omission-notice("Appendix material is not included in this main export. Select Separate supplements and appendices to view or export it.")}
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplements and appendices to view or export it.")}
    if omitted-slot("figures") {omission-notice("The separate Figures section is not included in this main export. Select Separate figures to view or export them.")}
    if omitted-slot("tables") {omission-notice("The separate Tables section is not included in this main export. Select Separate tables to view or export them.")}
  }
  if mode in ("complete","manuscript","revision") and ("ethics","consent-participate","consent-publication","data-availability").any(k=>has(s(k))) {block(width:100%,oni-export-notice("Ethics, consent, data availability or permissions statements: Select “Named title page” to export these sections.","伦理、同意、数据可用性或授权声明：请选择“具名题名页”导出。","倫理、同意、資料可用性或授權聲明：請選擇「具名題名頁」匯出。"))}
}

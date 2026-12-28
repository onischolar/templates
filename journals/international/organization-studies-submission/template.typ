#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  let decl-empty(k)={
    if k=="ethics" {
      if meta.at("ethics_status",default:"unspecified")=="not-required"{[Ethical approval was not required for this study.]} else{[Not applicable]}
    }else if k in ("conflicts","conflict-of-interest","competing-interests"){
      if meta.at("conflict_status",default:"unspecified")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else if k=="funding"{
      if meta.at("funding_status",default:"unspecified")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else{[Not applicable]}
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let named = not meta.is_blind and mode in ("title","review-copy","cover","data-sheet","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:2): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:4): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:5): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:6): set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt,justify:false)
  show heading.where(level:1): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:4): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:5): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6): set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:3): it=>[#text(weight:"regular",style:"italic",[#it.body.])#h(.3em)]
  show heading.where(level:4): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:6): set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt,sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) {block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  }
  let section(t,k) = {
    if available(k) {heading(numbering:none,t);s(k);parbreak()}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block(strong[Keywords]);block(meta.keywords_list.join(", "))}
  }
  let abstract() = {section("Abstract","abstract");keywords()}
  let ident() = {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=authors.map(aff).flatten().dedup()
    if authors.len()>0 {
      block(width:100%,sticky:true,authors.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}]).join([, ]))
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
      let correspondents=authors.filter(a=>a.at("corresponding",default:false))
      let a=correspondents.first(default:authors.first())
      if has(a.at("address",default:"")) or has(a.at("email",default:"")){
        block([Corresponding author: #a.name#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[. Email: #a.email]}])
      }
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      let value=if available(k){s(k)}else{decl-empty(k)}
      if value not in (none,[],[ ],""){heading(level:2,numbering:none,label);value;parbreak()}
    }
    section("AI use statement","ai-declaration")
    section("Author biographies","biography")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else {s("bib_manual")}
    }
  }
  let flow(x) = {if has(x){oni-run-in-headings(x,levels:(3,))}}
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
          pieces.slice(start,end).join()
        }
      }
    }
  }
  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {first-title(t:[Supplementary material]);first-title();flow(s("supplement"));if available("supplement"){refs()}}
  else {
    first-title()
    if named{ident()}
    abstract()
    flow(s("body"))
    if named{private()}
    refs()
    appendices()
    if mode=="review-copy"{section("Supplementary material","supplement")} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
    }
    }
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let keyword-values=(meta.keywords_list+meta.keywords_en_list).dedup()
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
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
    if available("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:gap)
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
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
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

  let named-manuscript=false

  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and (mode in ("title","review-copy","accepted", "manuscript") or named-manuscript)
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  set page(numbering:"1",number-align:top+right)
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
  let private()={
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
    if available("abstract"){section("Abstract","abstract")}
    if keyword-values.len()>0{block([Keywords: #keyword-values.join("; ")])}
  }
  let suppl()={
    first-title([Supplementary material])
    if named {for a in authors{block(a.name)}}
    first-title()
    if available("supplement") {s("supplement");parbreak()}
    if available("appendix"){section("Appendix","appendix")}
  }

  if mode=="title"{first-title();if named{ident();private()}}
  else if mode=="abstract"{first-title();abstract();if g("word_count")!=""{[Word count: #g("word_count")]}}
  else if mode=="supplement"{suppl();if available("supplement") or available("appendix"){refs(lead:15.6pt,gap:15.6pt)}}
  else {
    first-title()
    if named{ident()}
    if mode=="review-copy"{abstract()}
    else if mode == "manuscript" and (available("abstract") or keyword-values.len()>0) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Abstract and keywords: Select “Separate abstract and word count” under Export file to export them.", "摘要和关键词需另交。请在“导出文件”中选择“摘要文件”生成文件。", "摘要與關鍵詞須另行提交。請在「匯出檔案」中選擇「摘要檔案」產生檔案。")))
    }
    flow(s("body"))
    public()
    if named{private()}
    refs(lead:15.6pt,gap:15.6pt)
    if available("appendix"){pagebreak(weak:true);section("Appendix","appendix")}
    if mode=="review-copy"{section("Supplementary material","supplement")} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。")))
    }
    }
  }
}

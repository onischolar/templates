#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = { let x=meta.at(k,default:d); if x in (none,"") {d} else {x} }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  set document(title:m("title",d:"AMED-CREST / PRIME Research Proposal Narrative"))
  set page(paper:"a4",margin:(x:15mm,top:12.5mm,bottom:10mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-sans,size:10.5pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:5pt,spacing:5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:10.5pt)
  set figure(gap:8pt)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  let heading-line(title,lv)={
    block(above:if lv==1{10pt}else{6pt},below:6pt,sticky:true,
      text(font:if lv==1{zh-sans}else{zh-sans},weight:"bold",size:if lv==1{12pt}else{10.5pt},title))
  }
  let print-bib(title:"参考文献")={
    if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
      heading-line(title,2)
      render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:5pt)
    }
  }
  let section(title,key,lv) = {
    heading-line(title,lv)
    if key=="bibliography" {print-bib(title:title)}
    else if key!="blank" and has(key){s(key)}
  }

  let scheme=m("scheme",d:"crest")
  let sections=    if scheme=="crest" { (
      ("要約（和文）","abstract",1),
      ("２．実施体制図","organization",1),
      ("３．研究開発の主なスケジュール","schedule",1),
      ("4．研究の背景・目的","blank",1),
      ("① 研究開発の背景","background",2),
      ("② 研究開発の目的","objectives",2),
      ("③ 研究実施の基盤及び準備状況","foundation",2),
      ("④ 国内外の類似研究との比較、及び研究開発の独創性・新規性・革新性","innovation",2),
      ("5．研究計画・方法","body",1),
      ("6．研究の将来展望","outlook",1),
    ) }
    else if scheme=="prime" { (
      ("要約（和文）","abstract",1),
      ("２．研究開発の主なスケジュール","schedule",1),
      ("3．研究の背景・目的","blank",1),
      ("① 研究開発の背景","background",2),
      ("② 研究開発の目的","objectives",2),
      ("③ 研究実施の基盤及び準備状況","foundation",2),
      ("④ 国内外の類似研究との比較、及び研究開発の独創性・新規性・革新性","innovation",2),
      ("4．研究計画・方法","body",1),
      ("5．研究の将来展望","outlook",1),
    ) }
    else { (
      ("要約（和文）","abstract",1),
      ("２．実施体制図","organization",1),
      ("３．研究開発の主なスケジュール","schedule",1),
      ("4．研究の背景・目的","blank",1),
      ("① 研究開発の背景","background",2),
      ("② 研究開発の目的","objectives",2),
      ("③ 研究実施の基盤及び準備状況","foundation",2),
      ("④ 国内外の類似研究との比較、及び研究開発の独創性・新規性・革新性","innovation",2),
      ("5．研究計画・方法","body",1),
      ("6．研究の将来展望","outlook",1),
    ) }
  let mode=m("document_part",d:"narrative")
  if mode=="support" {
    if has("appendix") {heading(level:1,numbering:none,[Supporting draft]);s("appendix")}
    print-bib()
  } else {

    for (i,(lab,key,lv)) in sections.enumerate(){
      if lv==1 and i>0 {pagebreak(weak:true)}
      if key=="bibliography" {print-bib(title:lab)} else {section(lab,key,lv)}
    }
    if not sections.any(x=>x.at(1)=="bibliography") {print-bib()}

  }
  if mode in ("narrative",) and slots.at("appendix", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "ja-JP")
    let code = meta.at("lang_code", default: "ja")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含附錄，提交前請切換至「附錄備稿」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含附录，提交前请切换至“附录备稿”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には付録が含まれていません。提出前に「Supporting draft」へ切り替えて確認してください。" }
      else if code == "fr" { "Annexe ne figure pas dans cet export — choisissez Supporting draft pour le vérifier avant soumission." }
      else { "Appendix not included in this export — choose Supporting draft to review it before submission." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,breakable:true,text(weight:"bold",notice))
  }
}

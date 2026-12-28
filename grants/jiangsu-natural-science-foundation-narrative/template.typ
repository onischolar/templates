#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = { let x=meta.at(k,default:d); if x in (none,"") {d} else {x} }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  set document(title:m("title",d:"江苏省基础研究计划自然科学基金申报书正文（2026）"))
  set page(paper:"a4",margin:(x:89.8pt,y:72pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:9pt,below:6pt,sticky:true)
  set figure(gap:8pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  let heading-line(title,lv)={
    block(above:if lv==1{10pt}else{6pt},below:6pt,sticky:true,
      text(font:if lv==1{zh-sans}else{zh-serif},weight:"bold",size:if lv==1{16pt}else{14pt},title))
  }
  let print-bib(title:"参考文献")={
    if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{
      heading-line(title,2)
      render-bib(slots.bibliography,size:11pt,leading:4pt,entry-spacing:5pt)
    }
  }
  let section(title,key,lv) = {
    heading-line(title,lv)
    if key=="bibliography" {print-bib(title:title)}
    else if key!="blank" and has(key){block(width:100%,stroke:0.5pt,inset:5pt,breakable:true,s(key))}
  }

  let scheme=m("scheme",d:"general")
  let sections=    if scheme=="general" { (
      ("一、立项依据和研究内容（4000–8000字）","blank",1),
      ("1、项目的立项依据","rationale",2),
      ("参考文献","bibliography",2),
      ("2、项目的研究内容、研究目标和拟解决的关键科学问题","body",2),
      ("3、拟采取的研究方案及可行性分析","methods",2),
      ("4、本项目的特色与原创之处","innovation",2),
      ("5、年度研究计划及预期研究成果","schedule",2),
      ("二、研究基础和工作条件","blank",1),
      ("1、研究基础","foundation",2),
      ("2、工作条件","conditions",2),
      ("3、个人简介","applicant",2),
      ("4、课题组其他主要成员简介","team",2),
      ("三、经费申请使用说明","budget",1),
    ) }
    else if scheme=="nonconsensus" { (
      ("一、立项依据和研究内容（4000–8000字）","blank",1),
      ("1、项目的立项依据","rationale",2),
      ("参考文献","bibliography",2),
      ("2、项目的研究内容、研究目标和拟解决的关键科学问题","body",2),
      ("3、拟采取的研究方案及可行性分析","methods",2),
      ("4、本项目的特色与原创之处","innovation",2),
      ("5、年度研究计划及预期研究成果","schedule",2),
      ("二、研究基础和工作条件","blank",1),
      ("1、研究基础","foundation",2),
      ("2、工作条件","conditions",2),
      ("3、个人简介","applicant",2),
      ("4、课题组其他主要成员简介","team",2),
      ("三、经费申请使用说明","budget",1),
    ) }
    else if scheme=="young" { (
      ("一、个人基本科研情况","blank",1),
      ("1、个人简介","applicant",2),
      ("2、大学开始受教育经历","education",2),
      ("3、研究工作经历","experience",2),
      ("二、近期主要研究工作情况","achievements",1),
      ("三、拟开展的研究工作","body",1),
      ("四、年度研究计划及目标","schedule",1),
      ("五、预期研究成效","outcomes",1),
      ("六、经费申请使用说明","budget",1),
      ("七、近期取得的成果","blank",1),
      ("1、论著目录","publications",2),
      ("2、论文收录与被引用情况统计","metrics",2),
      ("3、论著之外的代表性研究成果","other-outputs",2),
    ) }
    else if scheme=="excellent" { (
      ("一、个人基本科研情况","blank",1),
      ("1、个人简介","applicant",2),
      ("2、大学开始受教育经历","education",2),
      ("3、研究工作经历","experience",2),
      ("二、主要学术成绩","achievements",1),
      ("三、拟开展的研究工作","body",1),
      ("四、年度研究计划及目标","schedule",1),
      ("五、预期研究成效","outcomes",1),
      ("六、经费申请使用说明","budget",1),
      ("七、近期取得的成果","blank",1),
      ("1、论著目录","publications",2),
      ("2、论文收录与被引用情况统计","metrics",2),
      ("3、论著之外的代表性研究成果","other-outputs",2),
    ) }
    else if scheme=="distinguished" { (
      ("一、个人基本科研情况","blank",1),
      ("1、个人简介","applicant",2),
      ("2、大学开始受教育经历","education",2),
      ("3、研究工作经历","experience",2),
      ("二、主要学术成就","achievements",1),
      ("三、拟开展的研究工作","body",1),
      ("四、年度研究计划及目标","schedule",1),
      ("五、预期研究成效","outcomes",1),
      ("六、经费申请使用说明","budget",1),
      ("七、近期取得的成果","blank",1),
      ("1、论著目录","publications",2),
      ("2、论文收录与被引用情况统计","metrics",2),
      ("3、论著之外的代表性研究成果","other-outputs",2),
    ) }
    else if scheme=="climbing" { (
      ("一、个人基本科研情况","blank",1),
      ("1、个人简介","applicant",2),
      ("2、大学开始受教育经历","education",2),
      ("3、研究工作经历","experience",2),
      ("二、主要学术成就","achievements",1),
      ("三、拟开展研究工作简介（7000字左右）","body",1),
      ("四、年度研究计划及目标","schedule",1),
      ("五、预期研究成效","outcomes",1),
      ("六、经费申请使用说明","budget",1),
      ("七、近期取得的成果","blank",1),
      ("1、论著目录","publications",2),
      ("2、论文收录与被引用情况统计","metrics",2),
      ("3、论著之外的代表性研究成果","other-outputs",2),
    ) }
    else if scheme=="key" { (
      ("一、个人基本科研情况","blank",1),
      ("1、个人简介","applicant",2),
      ("2、大学开始受教育经历","education",2),
      ("3、研究工作经历","experience",2),
      ("二、主要学术成就","achievements",1),
      ("三、拟开展研究工作简介（8000字左右）","body",1),
      ("四、年度研究计划及目标","schedule",1),
      ("五、预期研究成效","outcomes",1),
      ("六、申报人近期取得的成果","blank",1),
      ("1、论著目录","publications",2),
      ("2、论文收录与被引用情况统计","metrics",2),
      ("3、论著之外的代表性研究成果","other-outputs",2),
    ) }
    else { (
      ("一、立项依据和研究内容（4000–8000字）","blank",1),
      ("1、项目的立项依据","rationale",2),
      ("参考文献","bibliography",2),
      ("2、项目的研究内容、研究目标和拟解决的关键科学问题","body",2),
      ("3、拟采取的研究方案及可行性分析","methods",2),
      ("4、本项目的特色与原创之处","innovation",2),
      ("5、年度研究计划及预期研究成果","schedule",2),
      ("二、研究基础和工作条件","blank",1),
      ("1、研究基础","foundation",2),
      ("2、工作条件","conditions",2),
      ("3、个人简介","applicant",2),
      ("4、课题组其他主要成员简介","team",2),
      ("三、经费申请使用说明","budget",1),
    ) }
  let mode=m("document_part",d:"narrative")
  if mode=="support" {
    if has("appendix") {heading(level:1,numbering:none,[Supporting draft]);s("appendix")}
    print-bib()
  } else {

    for (i,(lab,key,lv)) in sections.enumerate(){
      if key=="bibliography" {print-bib(title:lab)} else {section(lab,key,lv)}
    }
    if not sections.any(x=>x.at(1)=="bibliography") {print-bib()}

  }
  if mode in ("narrative",) and slots.at("appendix", default: none) not in (none, "", [], [ ], ()) {
    let lang = meta.at("lang", default: "zh-CN")
    let code = meta.at("lang_code", default: "zh")
    let notice = if lang in ("zh-TW", "zh-HK", "zh-Hant") { "此匯出件不包含附錄，提交前請切換至「附錄備稿」查看並依申請規定處理。" }
      else if code == "zh" { "此导出件不包含附录，提交前请切换至“附录备稿”查看并按申请规定处理。" }
      else if code == "ja" { "この出力には付録が含まれていません。提出前に「Supporting draft」へ切り替えて確認してください。" }
      else if code == "fr" { "Annexe ne figure pas dans cet export — choisissez Supporting draft pour le vérifier avant soumission." }
      else { "Appendix not included in this export — choose Supporting draft to review it before submission." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,breakable:true,text(weight:"bold",notice))
  }
}

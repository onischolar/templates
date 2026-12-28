#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research plan"})
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:right+bottom)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show table.cell:set text(size:11pt)
  let answer-content(k)={
    show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
    s(k)
  }
  let sec(k,label,level:2)={
    heading(level:level,label)
    if has(s(k)){answer-content(k);parbreak()}
  }
  let refs(label:[References])={
    if has(s("bibliography")){
      heading(level:1,label)
      render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:3pt,hanging-indent:6mm)
    }
  }
  show heading.where(level:1):set text(size:14pt)
  show figure.caption:set text(size:9pt)
  if has(m("title")){text(size:14pt,weight:"bold",m("title"));parbreak()}
  if has(s("abstract")){answer-content("abstract")}
  heading(level:1,"1. Excellence")
  sec("state-of-art","1.1 State of the art, knowledge needs and project objectives")
  sec("methodology","1.2 Research questions and hypotheses, theoretical approach and methodology")
  sec("ethics","1.3 Ethical issues")
  sec("novelty","1.4 Novelty and ambition")
  if has(s("body")){answer-content("body")}
  heading(level:1,"2. Impact")
  if m("scheme",d:"researcher")=="mobility" {
    sec("career-prospects","2.1 Potential for enhancement of the career prospects of the researcher")
    sec("academic-impact","2.2 Potential for academic impact of the research project")
    sec("societal-impact","2.3 Potential for societal impact of the research project (optional)")
    sec("communication","2.4 Measures for communication and exploitation")
  } else {
    sec("academic-impact","2.1 Potential for academic impact of the research project")
    sec("societal-impact","2.2 Potential for societal impact of the research project (optional)")
    sec("communication","2.3 Measures for communication and exploitation")
  }
  heading(level:1,"3. Implementation")
  sec("team","3.1 Project manager and project group")
  sec("management","3.2 Project organisation and management")
  refs()
  if has(s("appendix")){answer-content("appendix")}

  // Filled fields belonging to another official form or attachment remain in the manuscript.
  let omitted-field-notice(keys, en, zh, tw, ko, ar, private:false) = {
    if (not private or not meta.is_blind) and keys.any(k => slots.at(k,default:none) not in (none,"",[],[ ],())) {
      let lang = meta.at("lang", default:"en")
      let code = meta.at("lang_code", default:"en")
      let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { "目前匯出稿未包含已填寫的其他欄目。" + tw }
      else if code == "zh" { "当前导出件不包含已填写的其他栏目。" + zh }
      else if code == "ko" and ko != en { "현재 내보내기에 다른 양식의 입력 내용이 포함되어 있지 않습니다. " + ko }
      else if code == "ar" and ar != en { "هذا التصدير لا يتضمن محتوى النموذج الآخر. " + ar }
      else { "Content entered for another form is not included in this export. " + en }
      block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,breakable:true,text(notice))
    }
  }
  if m("scheme",d:"researcher") != "mobility" {
    omitted-field-notice(
      (
      "career-prospects",
    ),
      "Choose International mobility under Project type to review career prospects.",
      "请切换“国际流动研究者”查看职业前景。",
      "請切換“國際流動研究者”查看職業前景。",
      "Choose International mobility under Project type to review career prospects.",
      "Choose International mobility under Project type to review career prospects.",
    )
  }
}

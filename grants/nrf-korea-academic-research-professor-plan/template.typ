#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    p.words
    if p.above{block(sticky:true,above:6pt,below:8pt,p.captions);p.body}
    else{p.body;block(above:6pt,below:6pt,p.captions)}
    if p.note!=none{block(above:3pt,align(left,p.note))}
    p.footnotes
  })
  let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let sec(label,c,lvl:1)={
    heading(level:lvl,label)
    if has(c){
      show heading:set text(size:13pt,weight:"bold")
      c
    }
  }
  set heading(numbering:none)
  show heading:set block(sticky:true,above:10pt,below:6pt)
  show figure.caption:set par(leading:5pt,spacing:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:5pt)
  set document(title:m("title",d:"연구활동계획서"),author:())
  set page(paper:"a4",margin:(x:20mm,y:25mm),numbering:none)
  set text(font:zh-serif,size:13pt,lang:"ko",top-edge:13pt,bottom-edge:0pt)
  set par(leading:7.8pt,spacing:7.8pt,first-line-indent:0pt,justify:false)
  show heading:set text(size:13pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:13pt,weight:"bold")
  show heading.where(level:3):set text(size:13pt,weight:"bold")
  set outline(indent:6mm)
  show outline.entry:set text(size:13pt,weight:"bold")
  show outline.entry:it=>block(above:6pt,below:6pt,link(it.element.location(),it.indented(it.prefix(),[#it.body() #h(2pt)#box(width:1fr,repeat([.],gap:.12em)) #it.page()])))
  let track=m("track",d:"A-1")
  let a2=track=="A-2"
  align(center,text(font:zh-sans,size:22pt,weight:"bold",underline([연구활동계획서 (#track)])))
  v(7mm)
  let cover-label(c,h)=table.cell(inset:0pt,block(height:h,align(center+horizon,c)))
  table(columns:(25mm,23mm,1fr),stroke:.7pt,inset:6pt,align:center+horizon,
    fill:(x,y)=>if x < 2 and (y!=0 or x==0){rgb("#cbd9e8")}else{white},
    table.cell(colspan:2,inset:0pt,block(height:13mm,align(center+horizon,[사 업 명]))), [인문사회 학술연구교수 (#track 트랙)],
    table.cell(rowspan:2)[연구 과제명], cover-label([국 문],20mm),m("title"),
    cover-label([영 문],20mm),m("title_en"),
    table.cell(colspan:2,inset:0pt,block(height:13mm,align(center+horizon,[연구기간]))),m("research_period",d:"2026.6.1. ~ 2031.5.31. (5년)"))
  v(9mm)
  block(width:100%,stroke:.6pt,inset:7mm,{
    align(center,text(weight:"bold",[\<목차\>]))
    outline(title:none,depth:2)
  })
  pagebreak()
  set page(numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  heading(level:1,[Ⅰ. 연구 요약])
  table(columns:(37mm,1fr),stroke:.7pt,align:(center+horizon,left+top),inset:6pt,
    [연구목표
(한글 2000자 이내)],if has(s("objectives")){s("objectives")}else{[]},
    [기대효과
(한글 2000자 이내)],if has(s("expected-results")){s("expected-results")}else{[]},
    [연구요약
(한글 2000자 이내)],if has(s("abstract")){s("abstract")}else{[]},
    [키워드(Keyword)
(한글)],meta.at("keywords_list",default:()).join(", "),
    [키워드(Keyword)
(영어)],m("keywords_en"))
  pagebreak()
  heading(level:1,if a2{[Ⅱ. 연구 지원의 필요성 및 연구 역량]}else{[Ⅱ. 연구 역량]})
  if a2{sec([1. 연구 지원의 필요성],s("support-need"),lvl:2)}
  sec(if a2{[2. 최근 5년간 연구 업적]}else{[1. 최근 5년간 연구업적]},s("achievements"),lvl:2)
  heading(level:2,if a2{[3. 대표 연구업적]}else{[2. 대표 연구업적]})
  sec([가. 대표 연구업적 개요],none,lvl:3)
  table(columns:(45mm,1fr),stroke:.6pt,align:(center+horizon,left+top),
    [업적구분],m("achievement_type"),[발행년도],m("achievement_year"),[학술지명 (출판사명)],m("achievement_venue"))
  sec([나. 대표 연구업적의 내용 및 우수성],s("representative"),lvl:3)
  heading(level:1,[Ⅲ. 연구활동 내용])
  sec([1. 연구의 필요성과 목적],s("necessity"),lvl:2)
  heading(level:2,[2. 연구 내용 및 방법])
  heading(level:3,[가. 개요])
  {
    set heading(offset:2,outlined:false)
    if has(s("body")){s("body")}
  }
  sec([나. 1년차 연구 내용, 방법 및 연구성과 확산 활동 계획],s("year-one"),lvl:3)
  sec([다. 2년차 연구 내용, 방법 및 연구성과 확산 활동 계획],s("year-two"),lvl:3)
  sec([라. 3년~5년차 연구 내용, 방법 및 연구성과 확산 활동 계획],s("year-three-five"),lvl:3)
  sec([3. 연구 결과의 기대효과 및 활용방안],s("impact"),lvl:2)
  sec([4. 연구활동 추진일정],s("timetable"),lvl:2)
  heading(level:2,[5. 참고문헌])
  if has(s("bibliography")){render-bib(s("bibliography"),size:13pt,leading:7.8pt,entry-spacing:7.8pt)}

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
  if not a2 {
    omitted-field-notice(
      (
      "support-need",
    ),
      "Choose Track A-2 to review the research support needs section.",
      "请切换“申请类别 A-2”查看研究支持需求。",
      "請切換“申請類別 A-2”查看研究支持需求。",
      "신청 유형을 A-2로 변경하여 연구 지원의 필요성을 확인하세요.",
      "Choose Track A-2 to review the research support needs section.",
    )
  }
}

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
  set heading(numbering:none)
  show heading:set block(sticky:true,above:10pt,below:6pt)
  show figure.caption:set par(leading:5pt,spacing:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:5pt)
  let mode=m("document_part",d:"plan")
  let track=m("track",d:"domestic")
  let ko=meta.lang_code=="ko" and track=="domestic"
  let bi(k,e)=if ko{k}else{e}
  let domestic=track=="domestic"
  let title-k=if ko{m("title")}else{m("title_ko")}
  let title-e=if ko{m("title_en")}else{m("title")}
  set document(title:m("title",d:"Sejong Science Fellowship Research Proposal"),author:())
  set page(paper:"a4",margin:(x:15mm,top:if ko{25mm}else{16mm},bottom:if ko{25mm}else{18.49mm}),numbering:none)
  let body-size=if ko{11pt}else{10pt}
  let sec(label,c,lvl:1)={
    heading(level:lvl,label)
    if has(c){
      show heading:set text(size:if lvl==1{body-size}else{10pt},weight:"bold")
      c
    }
  }
  set text(font:if ko{zh-sans}else{latin-sans},size:body-size,lang:if ko{"ko"}else{"en"},top-edge:body-size,bottom-edge:0pt)
  set par(leading:4.5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:10pt,weight:"bold")
  let grant-title=if domestic{bi([2027년도 세종과학펠로우십(국내트랙) 신규과제],[2027 Sejong Science Fellowship (Domestic Track)])}else{[2027 Sejong Science Fellowship (Return and Recruitment Track)]}
  let title-table()={
    table(columns:(32mm,22mm,1fr),stroke:.6pt,inset:6pt,align:center+horizon,
      ..if domestic{()}else{(table.cell(colspan:2)[Grant type],if track=="return"{[Return]}else{[Recruitment]})},
      table.cell(rowspan:2,bi([과제명],[Project Title])),bi([국문],[Korean]),title-k,
      bi([영문],[English]),title-e)
  }
  let banner(c)=block(width:100%,inset:12pt,stroke:(top:2pt + rgb("#234a76"),bottom:2pt + rgb("#234a76")),align(center,text(size:20pt,top-edge:20pt,bottom-edge:0pt,weight:"bold",c)))
  if mode in ("plan","achievement-cover"){
    if mode=="plan"{text(size:12pt,weight:"bold",bi([\[별첨1. 연구계획서(연구내용) 및 대표적 연구실적 파일 업로드 서식\]],[\[Attachment 1. File Upload Template for the Research Proposal (Research Content) and Major Research Achievements\]]))}
    v(23mm)
    banner(if mode=="plan"{[#grant-title #linebreak() #bi([연구계획서(연구내용)],[Research Proposal (Research Contents)])]}else{bi([대표적 연구실적 요약문 및 증빙자료],[Major Research Achievements])})
    v(12mm)
    title-table()
    if mode=="plan"{
      v(18mm)
      block(width:100%,stroke:.6pt,inset:8pt,{
        text(weight:"bold",bi([◎ 작성 시 유의사항],[◎ Note]))
        bi([작성분량은 1번~7번 항목에 대해 10페이지 이내이며, 표지, 참고문헌, 대표적 연구실적 요약문 및 증빙자료는 제외합니다. 작성요령은 삭제하고, 가독성을 고려하여 폰트 및 크기를 자유롭게 설정하며, 총 연구기간에 대한 연구계획서를 작성합니다.],[Sections 1–7 must not exceed 10 pages; the cover, references, achievement summaries and evidence are excluded. Delete instructions marked for removal. Select a legible font and font size and address the entire research period.])
      })
      pagebreak()
      set page(numbering:"1",number-align:center+bottom)
      counter(page).update(1)
      sec(bi([1. 연구과제의 필요성],[1. Necessity of Research]),s("necessity"))
      heading(level:1,bi([2. 연구과제의 목표 및 내용],[2. Research Objectives and Contents]))
      sec(bi([1) 연구과제의 최종 목표],[1) The Final Objective of the Research]),s("objectives"),lvl:2)
      heading(level:2,bi([2) 연구과제의 내용],[2) Research Contents]))
      {
        set heading(offset:1,outlined:false)
        if has(s("body")){s("body")}
      }
      heading(level:1,bi([3. 연구과제의 추진전략･방법 및 추진체계],[3. Research Strategy, Methods, and Implementation Framework]))
      sec(bi([1) 연구과제의 추진전략･방법],[1) Research Strategy and Methods]),s("strategy"),lvl:2)
      sec(bi([2) 연구과제의 추진체계],[2) Project Implementation Framework]),s("framework"),lvl:2)
      if domestic{
        sec(bi([4. 사업 목적 및 연구수행기관의 적합성],[4. Suitability for the Program Purpose and of the Host Research Institute]),s("suitability"))
        sec(bi([5. 연구자의 연구 수행역량],[5. Research Capabilities of the Principal Investigator]),s("capability"))
      }else{
        sec([4. Research Capabilities of the Principal Investigator],s("capability"))
        heading(level:1,[5. Intention to Settle in Korea Long-Term])
        sec([1) Long-Term Domestic Research Plan],s("settlement-plan"),lvl:2)
        sec([2) Intention to Settle in Korea],s("settlement-intention"),lvl:2)
      }
      heading(level:1,bi([6. 연구과제의 활용방안 및 기대효과],[6. Utilization of Research Project and Expected Effects]))
      sec(bi([1) 연구과제의 활용방안],[1) Utilization of Research Outcomes]),s("utilization"),lvl:2)
      sec(bi([2) 연구과제의 기대효과],[2) Expected Effects of Research Outcomes]),s("impact"),lvl:2)
      sec(bi([7. 기타],[7. Additional Remarks]),s("remarks"))
      heading(level:1,bi([- 참고문헌(Reference)],[- References]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:body-size,leading:4.5pt,entry-spacing:5pt)}
    }
  }else{
    let paper=m("achievement_type",d:"paper")=="paper"
    let patent=m("achievement_type",d:"paper")=="patent"
    let other=not paper and not patent
    align(center,text(size:16pt,weight:"bold",bi([\< 대표적 연구실적 요약문 \>],[\< Summary of Major research achievement \>])))
    table(columns:(32mm,34mm,1fr,32mm,1fr),stroke:.6pt,inset:4pt,align:left+top,
      table.cell(colspan:2,bi([연구실적 제목],[Title of Achievement])),table.cell(colspan:3,m("achievement_title")),
      table.cell(colspan:5,bi([연구실적 유형 (택 1)],[Type of research achievement (Select 1)])),
      table.cell(rowspan:3,if paper{bi([논문실적정보 ☑],[Papers ☑])}else{bi([논문실적정보 □],[Papers □])}),
      bi([게재지(저널명)],[Journal]),table.cell(colspan:3,m("journal")),
      [ISSN],m("issn"),bi([게재년월],[Publication Date]),m("publication_date"),
      bi([역할],[Role]),m("author_role"),bi([참여자수],[Number of Authors]),m("author_count"),
      table.cell(rowspan:3,if patent{bi([특허실적정보 ☑],[Patents ☑])}else{bi([특허실적정보 □],[Patents □])}),
      bi([구분],[Type]),m("patent_type"),bi([등록(출원) 국가],[Country]),m("patent_country"),
      bi([등록(출원) 번호],[Registration No.]),m("patent_no"),bi([등록(출원)일],[Date]),m("patent_date"),
      bi([등록(출원)자 성명],[Applicant]),m("patent_applicant"),bi([발명자 성명],[Inventor]),m("inventor"),
      if other{bi([기타실적정보 ☑],[Other Achievements ☑])}else{bi([기타실적정보 □],[Other Achievements □])},
      bi([연구실적 유형],[Achievement Type]),table.cell(colspan:3,m("other_type")))
    if has(s("achievement-summary")){s("achievement-summary")}else if has(s("body")){s("body")}
    if has(s("evidence")){
      pagebreak()
      align(center,text(size:16pt,weight:"bold",bi([\< 대표적 연구실적 사본 \>],[\< Evidence of Major Research Achievements \>])))
      s("evidence")
    }
    if has(s("parental-leave")){
      pagebreak()
      align(center,text(size:16pt,weight:"bold",bi([\< 출산휴가 및 육아휴직 증빙 \>],[\< Proof of Maternity Leave and Parental Leave \>])))
      s("parental-leave")
    }
  }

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
  if mode != "plan" or track == "domestic" {
    omitted-field-notice(
      (
      "settlement-plan",
      "settlement-intention",
    ),
      "Choose Research plan with Return or Recruitment to review the settlement sections.",
      "请切换“研究计划＋回流或引进”查看定居计划。",
      "請切換“研究計劃＋回流或引進”查看定居計劃。",
      "연구계획 및 복귀 또는 유치 유형을 선택하여 국내 정착 계획을 확인하세요.",
      "Choose Research plan with Return or Recruitment to review the settlement sections.",
    )
  }
  if mode != "achievement" {
    omitted-field-notice(
      (
      "achievement-summary",
      "evidence",
      "parental-leave",
    ),
      "Choose One achievement to review the achievement details and supporting evidence.",
      "请切换“单项成果”查看成果详情及证明。",
      "請切換“單項成果”查看成果詳情及證明。",
      "단일 연구실적을 선택하여 실적 내용 및 증빙을 확인하세요.",
      "Choose One achievement to review the achievement details and supporting evidence.",
      private:true,
    )
  }
}

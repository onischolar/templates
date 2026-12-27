#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let get(k,d:"")=meta.at(k,default:d)
  let filled(x)=x not in (none,"",[],[ ])
  let ko=str(get("lang",d:"ko-KR")).starts-with("ko")
  let tr(k,e)=if ko{k}else{e}
  let cat=get("scheme",d:"C")
  let lim=if cat=="A"{5}else{10}
  let title-ko=if ko{meta.title}else{get("title_ko")}
  let title-en=if ko{get("title_en")}else{meta.title}
  let primary=if ko{zh-serif}else{latin-serif}
  let head=if ko{zh-sans}else{latin-serif}
  let body-size=11pt
  let body-gap=5.5pt
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(end,tr([계속],[Continued]));v(4pt)})},repeat-caption:true)
  set document(title:if filled(meta.title){meta.title}else{tr([연구계획서],[Research Proposal])},author:())
  set page(paper:"a4",margin:(left:15mm,right:15mm,top:24mm,bottom:24mm),numbering:none)
  set text(font:primary,lang:if ko{"ko"}else{"en"},size:body-size,top-edge:body-size,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:body-gap,spacing:body-gap,justify:false)
  set heading(numbering:none)
  show heading:set block(above:body-gap,below:body-gap,sticky:true)
  show heading:set text(font:head,size:12pt,weight:"bold",top-edge:12pt)
  show heading.where(level:2):set text(size:11pt,top-edge:11pt)
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt,justify:false)
  set figure(gap:7pt)
  set table(align:left+top,inset:(x:4pt,top:4pt,bottom:7pt))
  let official-title-table()={
    set table(stroke:.5pt)
    set text(size:11pt)
    table(
      columns:(62pt,50pt,1fr),
      align:(center+horizon,center+horizon,left+top),
      inset:8pt,
      table.cell(rowspan:2,fill:luma(231),align:center+horizon,text(weight:"bold",tr([과제명],[Title of Proposed Project]))),
      table.cell(fill:luma(231),text(weight:"bold",tr([국문],[Korean]))),
      text(lang:"ko",font:zh-serif,title-ko),
      table.cell(fill:luma(231),text(weight:"bold",tr([영문],[English]))),
      text(lang:"en",font:latin-serif,title-en),
    )
  }
  text(font:head,weight:"bold",fill:rgb("#0000ff"),size:12pt,tr([\[별첨1. 연구계획서(연구내용) 및 대표적 연구실적 파일 업로드 서식\]],[\[Attachment 1. File Upload Template for the Research Proposal (Research Content) and Major Research Achievements\]]))
  v(if ko{103pt}else{69pt})
  block(width:100%,fill:if ko{gradient.linear(rgb("#f8fcff"),rgb("#cceef8"),angle:90deg)}else{none},stroke:if ko{(top:5pt+rgb("#00bfee"),bottom:5pt+rgb("#00bfee"))}else{none},inset:if ko{12pt}else{6pt},{
    set text(font:head,size:if ko{17pt}else{16pt},weight:"bold",fill:rgb("#003a66"))
    set par(leading:7pt,spacing:7pt)
    align(center,tr([2027년도 핵심연구(유형#cat) 신규과제],[2027 Core Research Grants(Type #cat)]))
    align(center,tr([연구계획서(연구내용)],[Research Proposal (Research Contents)]))
  })
  v(25pt)
  official-title-table()
  v(if ko{176pt}else{55pt})
  block(width:100%,fill:if ko{luma(242)}else{white},stroke:.6pt,inset:8pt,{
    set text(size:10.5pt)
    set par(leading:4pt,spacing:4pt)
    strong(tr([◎ 작성 시 유의사항],[◎ Note]));parbreak()
    text(fill:red,weight:"bold",tr([‣ 작성분량은 #lim P 이내로 작성하여야 하며, 위반할 경우 초과분량에 대한 평가 미실시 등 불이익을 받을 수 있음.],[• The proposal must not exceed #lim pages. Exceeding the limit may result in penalties, such as pages beyond the limit not being reviewed.]));parbreak()
    text(fill:blue,weight:"bold",tr([※ 작성분량은 1번부터 6번까지 항목에 대한 분량이며, 표지, 참고문헌, 대표적 연구실적 요약문 및 증빙자료는 작성분량에서 제외],[※ The page limit applies to Sections 1–6. The cover page, references, summaries of major research achievements and supporting evidence do not count toward the limit.]));parbreak()
    tr([‣ 내용 작성 관련 설명 부분인 “작성요령(제출 시 삭제)”은 삭제하고 내용 기술],[• Delete the instructions marked for removal before submission and enter your own content.]);parbreak()
    tr([‣ 폰트 및 글자 크기에 대한 제한은 없으며, 가독성 등을 고려하여 연구책임자가 자유롭게 설정],[• There are no restrictions on font or font size. The principal investigator may choose both with readability in mind.]);parbreak()
    text(fill:red,weight:"bold",tr([‣ 총 연구기간에 대한 연구계획서 작성 필요],[• The proposal must cover the entire research period.]))
  })
  if not ko and cat=="A"{place(bottom+center,dy:24pt,text(size:10pt,[1]))}
  counter(page).update(if not ko and cat=="A"{1}else{0})
  pagebreak()
  set page(numbering:"1",number-align:center+bottom,footer-descent:20pt,footer:context align(center,text(size:10pt,if ko{[#"– " #counter(page).display("1") #" –"]}else{counter(page).display("1")})))
  let main-title(t)=heading(level:1,numbering:none,outlined:false,t)
  let sub-title(t)=heading(level:2,numbering:none,outlined:false,t)
  let narrative(b)={
    set par(first-line-indent:if ko{body-size}else{18pt})
    show heading:set par(first-line-indent:0pt)
    show heading:set text(size:body-size,top-edge:body-size,weight:"bold")
    show table.cell:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    b
  }
  let put(k)=if filled(s(k)){narrative(s(k))}
  main-title(tr([1. 연구과제의 필요성],[1. Necessity of Research]))
  put("abstract")
  put("body")
  main-title(tr([2. 연구과제의 목표 및 내용],[2. Research Objectives and Contents]))
  sub-title(tr([1) 연구과제의 최종 목표],[1) The Final Objective of the Research]))
  put("objective")
  sub-title(tr([2) 연구과제의 내용],if cat=="A"{[2) Research Contents]}else{[2) The Contents of the Research]}))
  put("research-contents")
  main-title(tr(if cat=="A"{[3. 연구과제의 추진전략․방법 및 추진체계]}else{[3. 연구과제의 추진전략･방법 및 추진체계]},if cat=="A"{[3. Research Strategy, Methods, and Implementation Framework]}else{[3. Research Strategy and Methods, and Implementation System]}))
  sub-title(tr(if cat=="A"{[1) 연구과제의 추진전략․방법]}else{[1) 연구과제의 추진전략･방법]},[1) Research Strategy and Methods]))
  put("methods")
  sub-title(tr([2) 연구과제의 추진체계],if cat=="A"{[2) Project Implementation Framework]}else{[2) Implementation System for the Research Project]}))
  put("implementation")
  sub-title(tr([3) 연구기간 및 연구비 적정성],if cat=="A"{[3) Appropriateness of the Research Period and Budget]}else{[3) Research Duration and Budget Justification]}))
  put("duration-budget")
  main-title(tr([4. 연구자의 연구 수행역량],if cat=="A"{[4. Research Capabilities of the Principal Investigator]}else{[4. Researcher’s Competence]}))
  put("research-capability")
  main-title(tr([5. 연구과제의 활용방안 및 기대효과],if cat=="A"{[5. Applications and Expected Broader Impacts of Research Outcomes]}else{[5. Utilization of Research Project and Expected Effects]}))
  sub-title(tr([1) 연구과제의 활용방안],if cat=="A"{[1) Applications of Research Outcomes]}else{[1) Utilization of Research Outcomes]}))
  put("utilization")
  sub-title(tr([2) 연구과제의 기대효과],if cat=="A"{[2) Expected Broader Impacts]}else{[2) Expected Effects of Research Outcomes]}))
  put("expected-effects")
  main-title(tr([6. 기타],[6. Additional Remarks]))
  put("remarks")
  put("acknowledgements")
  put("appendix")
  if filled(s("bibliography")) or filled(s("bib_manual")){
    pagebreak(weak:true)
    main-title(tr([\- 참고문헌(Reference)],if cat=="A"{[References]}else{[\- References]}))
    render-bib(s("bibliography"))
  }
  if range(1,6).any(i=>filled(s("achievement-"+str(i))) or filled(s("evidence-"+str(i)))){
    pagebreak(weak:true)
    text(fill:blue,weight:"bold",tr([※ 대표적 연구실적 요약문 및 증빙자료는 연구계획서 작성분량에서 제외],[※ Summary and evidence of major research achievements are excluded from the page limit.]))
    v(60pt)
    align(center,text(font:head,size:16pt,weight:"bold",fill:rgb("#003a66"),tr([대표적 연구실적 요약문 및 증빙자료],[Major Research Achievements])))
    v(45pt)
    official-title-table()
    v(40pt)
    block(width:100%,stroke:.5pt,inset:8pt,{
      strong(tr([◎ 작성 시 유의사항],[◎ Note]));parbreak()
      tr([연구책임자의 대표적 연구실적은 총 5건 이내이며, 실적별 요약문은 1쪽 이내로 작성하고 증빙자료를 첨부.],[Provide up to five achievements of the principal investigator. Each summary must fit on one page and be followed by supporting evidence.])
    })
    for i in range(1,6){
      let a=s("achievement-"+str(i))
      let e=s("evidence-"+str(i))
      if filled(a){
        pagebreak(weak:true)
        align(center,main-title(tr([< 대표적 연구실적 요약문 >],[< Summary of Major research achievement >])))
        narrative(a)
      }
      if filled(e){
        pagebreak(weak:true)
        align(center,main-title(tr([< 대표적 연구실적 증빙자료 >],[< Evidence of Major Research Achievements >])))
        e
      }
    }
  }
}

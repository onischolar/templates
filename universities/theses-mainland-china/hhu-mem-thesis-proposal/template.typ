#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let serif = latin-serif + zh-serif
  let black = latin-serif.slice(0, 2) + zh-sans
  let blind = meta.is_blind
  let g(k) = {let v=meta.at(k,default:""); if v==none {""} else {v}}
  let priv(k) = if blind {""} else {g(k)}
  let n = if blind {()} else {meta.authors.map(a=>a.name)}
  let names = n.join("、")
  let s(k) = slots.at(k,default:[])
  set document(title:meta.title,author:n)
  set text(font:serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:9.9pt,spacing:9.9pt)
  let tx(c,k:12pt,b:false,f:serif) = text(c,size:k,font:f,weight:if b {"bold"}else{"regular"},top-edge:k,bottom-edge:0pt)
  let cover-title(c) = align(center,text(c,font:zh-fangsong,size:24pt,weight:"regular",stroke:.30pt,top-edge:24pt,bottom-edge:0pt))
  let title(c,k:16pt) = align(center,tx(c,k:k,b:true))
  let joins(k1,k2) = if priv(k2)=="" {priv(k1)}else if priv(k1)=="" {priv(k2)}else{[#priv(k1)、#priv(k2)]}
  let inadv=joins("advisor","advisor_title")
  let outadv=joins("external_advisor","external_advisor_title")
  let date(k, fallback) = if g(k)=="" {fallback}else{g(k)}
  let label(x) = tx(x,k:15pt)
  page(paper:"a4",margin:0pt,header:none,footer:none,{
    place(top+left,dx:72pt,dy:84pt,tx([请用蓝黑或碳素墨水书写],k:12pt,f:black))
    place(top+left,dx:207pt,dy:150pt,block(width:162pt,height:39pt,stroke:(top:0.5pt,left:0.5pt)))
    place(top+left,dx:207.05pt,dy:150pt,image("wordmark.png",width:161.9pt,height:38.9pt,fit:"stretch", alt: "河海大学校名"))
    place(top+center,dy:221pt,cover-title([工程管理硕士（MEM）研究生]))
    place(top+center,dy:333pt,cover-title([学位论文计划及开题报告书]))
    let rule(x)=block(width:171pt,height:33pt,inset:(bottom:2pt),stroke:(bottom:.55pt),align(bottom+center,label(x)))
    place(top+left,dx:137pt,dy:415pt,grid(columns:(115pt,171pt),rows:(42pt,42pt,42pt,59pt,59pt,42pt,42pt),align:(right+bottom,left+bottom),column-gutter:0pt,
      label([学　　号　]),rule(priv("student_id")),label([姓　　名　]),rule(names),
      label([类别（领域）　]),rule(g("field")),
      label([校内导师　#linebreak()姓名、职称　]),rule(inadv),
      label([校外导师　#linebreak()姓名、职称　]),rule(outadv),
      label([培养学院　]),rule(g("school")),label([基地单位　]),rule(g("placement")),
    ))
    place(top+center,dy:760pt,label([开题报告时间　#date("proposal_date",[　年　月　日])]))
    place(top+center,dy:807pt,tx([河海大学研究生院制表],k:14pt))
  })
  let sheet=(paper:"a4",margin:(left:59.2pt,right:55.8pt,top:72pt,bottom:72pt),header:none,footer:none)
  set page(..sheet)
  let next()=pagebreak(weak:true)
  let rules=(
    [学位论文计划应在导师的指导下按照培养方案要求制定。],
    [学位论文选题应来源于基地依托单位的工程实际或具有明确的工程技术背景，可以是新技术、新工艺、新设备、新材料、新产品的研制与开发。论文选题应体现一定的理论基础，具有先进性和实用性。],
    [硕士开题报告在3000字以上，表格高度可根据内容自行调整。开题报告的文献阅读量不少于20篇。],
    [开题报告一般在第二学期6月底之前完成。开题报告根据论文选题情况在基地培养单位公开举行。开题报告的评议小组由3～5名以上熟悉本领域的具有副高级以上专业技术职务的专家组成，其中一名专家或研究生导师任评议组组长。],
    [开题报告的时间、地点须提前三天公布，欢迎基地单位人员或校内师生参加旁听。],
    [论文计划书及开题报告书完成后交学院汇总后存档，以备研究生院审查。],
    [本材料系永久性档案，请用蓝黑、碳素墨水或墨汁等耐久材料书写。],
    [本表可以下载打印，打印时请使用A4纸正反打印，不得改变表格内容及格式。签名部分必须由签名者亲笔签署。],
    [有关详细规定请查阅学校相关管理规定。],
  )
  v(17pt)
  title([说　明],k:18pt)
  v(42pt)
  pad(x:18pt,{
    set text(size:14pt)
    set par(first-line-indent:(amount:.5em,all:true),leading:11pt,spacing:11pt,justify:true)
    for (i,t) in rules.enumerate(){ block(above:0pt,below:11pt,[#(i+1)、#t]) }
  })
  next()
  let stroke=.58pt
  let frame(c)=block(width:100%,stroke:stroke,inset:6pt,above:0pt,below:0pt,breakable:true,c)
  let cols=(103pt,130pt,64pt,102pt,1fr)
  let choice(k,v,t)=[#t（#if g(k)==v {[√]}else{[　]}）]
  let cell=table.cell
  v(100pt)
  title([学 位 论 文 计 划])
  v(7pt)
  table(columns:cols,rows:(34.5pt,44.6pt,44.6pt,44.6pt),stroke:stroke,inset:5pt,align:center+horizon,
    [计划论文题目],cell(colspan:4,meta.title),
    [论文选题来源],cell(colspan:2,align:left+horizon,[#choice("source","unit",[单位项目])、#choice("source","supervisor",[导师指定])、#choice("source","self",[自选课题])、#choice("source","other",[其 他])]),
    [预 计 经 费],g("budget"),
    [论文形式],cell(colspan:4,align:left+horizon,[#choice("form","design",[工程管理项目设计]) #choice("form","study",[专题研究]) #choice("form","case",[案例研究报告]) #choice("form","applied",[应用研究]) #choice("form","other",[其他])]),
    [预计论文完成日期],date("end_date",[　年　月]),cell(colspan:2,[预计论文中期报告时间]),date("mid_date",[　年　月]),
  )
  next()
  set heading(numbering:"1.1")
  show heading: set text(font:black,size:12pt,weight:"bold")
  show figure.where(kind:image): set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  let write(c) = {
    set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
    c
  }
  frame({
    [主要内容（参考以下方面）];parbreak()
    [1、选题目的与依据，本课题在国内外的研究动态；];parbreak()
    [2、课题在实际应用或理论方面的意义、价值以及可能达到的水平；];parbreak()
    [3、本人对此课题开展研究的设想、研究的创新之处、拟解决哪些重点问题；];parbreak()
    [4、工作计划、技术路线、实验方案、预期结果；];parbreak()
    [5、预计工作量及进度安排。];parbreak()
    v(9pt)
    [计划及报告具体内容：];parbreak()
    if s("body")==[] {v(425pt)}else{write(s("body"))}
    if s("bibliography") not in (none, [], [ ]) {
      v(12pt); tx([参考文献],b:true);parbreak();render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt)
    }
  })
  if not blind {
    next()
    let sign(t)=block(width:100%,breakable:false,above:7pt,align(left,[#t　　年　　月　　日]))
    let notes(k, label, sig, height:72pt) = {
      label;parbreak(); if s(k)==[] {v(height)} else {write(s(k))}; sign(sig)
    }
    frame({
      tx([导师意见],b:true);parbreak()
      notes("adviser-comments",[校内导师：],[导师签名：],height:112pt)
      v(24pt)
      notes("external-adviser-comments",[校外导师：],[导师签名：],height:112pt)
    })
    next()
    set page(paper:"a4",margin:(left:49pt,right:64.5pt,top:72pt,bottom:72pt),header:none,footer:none)
    title([专业学位研究生学位论文开题报告会会议记录],k:14pt)
    v(7pt)
    let rowmin(h,c)=block(height:h - 10pt,align(center+horizon,c))
    table(columns:(99pt,126pt,90pt,1fr),stroke:stroke,inset:5pt,align:center+horizon,
      rowmin(28.8pt,[研究生姓名]),names,[入学时间],g("enrollment"),
      rowmin(44.6pt,[学位类别及领域]),g("field"),[联合培养#linebreak()基地单位],g("placement"),
      rowmin(28.8pt,[计划论文题目]),cell(colspan:3,meta.title),
      rowmin(44.6pt,[校内导师#linebreak()姓名、职称]),inadv,[校外导师#linebreak()姓名、职称],outadv,
      rowmin(28.8pt,[开题报告时间]),cell(colspan:3,date("proposal_date",[　年　月　日　时—　时])),
      rowmin(28.8pt,[开题报告地点]),g("venue"),[旁听人数],if g("audience")=="" {[约　　　　人]}else{[约 #g("audience") 人]},
      rowmin(31.7pt,[秘书姓名：]),g("secretary"),[职　称],g("secretary_title"),
    )
    frame({
      [论文开题报告会会议内容（参考下列几方面，由秘书负责记录）];parbreak()
      [1、选题的意义和实用价值；];parbreak()
      [2、方案的科学性、可行性、先进性及创新性的评价；];parbreak()
      [3、拟采用的工作计划、技术路线及计划进度等是否切实可行；];parbreak()
      [4、具体建议和意见以及结论（通过或不通过）。];parbreak()
      if s("meeting")!=[] {write(s("meeting"))}else{v(182pt)}
    })
    next()
    table(columns:(30pt,1fr),stroke:stroke,inset:5pt,align:(center+horizon,left+top),
      [开#linebreak()题#linebreak()报#linebreak()告#linebreak()评#linebreak()议#linebreak()小#linebreak()组#linebreak()意#linebreak()见],
      {
        [专家对论文开题报告的主要意见：];parbreak()
        if s("panel-comments")==[] {v(104pt)}else{write(s("panel-comments"))}
        block(inset:(y:7pt),[评议结论：（开题报告是否通过）])
        sign([评议小组组长签名：])
      },
    )
    table(columns:(30pt,69pt,120pt,87pt,100pt,1fr),rows:(32pt,31pt,31pt,31pt,31pt,31pt),stroke:stroke,inset:4pt,align:center+horizon,
      cell(rowspan:6,[评#linebreak()议#linebreak()小#linebreak()组#linebreak()成#linebreak()员]),
      [姓名],[专业技术职称],[学科方向],[工作单位],[签 名],
      ..range(25).map(_=>[]),
    )
    frame(notes("placement-comments",[培养基地单位审核意见：],[单位负责人签字：],height:74pt))
    frame(notes("school-comments",[学院院长审核意见：],[学院院长签名：],height:55pt))
  }
}

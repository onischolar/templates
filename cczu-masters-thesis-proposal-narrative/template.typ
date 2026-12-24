#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(top:65.2pt,bottom:46pt,left:63.8pt,right:56.58pt))
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(leading:7.5pt,spacing:7.5pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }

  let blind=meta.at("is_blind",default:false)
  let priv(k)=if blind {""} else {meta.at(k,default:"")}
  let name-list=if blind {()} else {meta.at("authors",default:()).map(a=>a.at("name",default:"")).filter(v=>v!="")}
  let names=name-list.join("、")
  let put(x,y,v,sz:10.5pt,face:zh-serif)={
    place(top+left,dx:x - 63.8pt,dy:y - 65.2pt - sz,text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,v))
  }
  let rule(x,y,xx,yy)=place(top+left,dx:x - 63.8pt,dy:y - 65.2pt,line(end:(xx - x,yy - y),stroke:.5pt))
  put(261.6pt,147pt,"常州大学",sz:18pt,face:zh-fangsong)
  put(204.3pt,200.9pt,"硕 士 学 位 论 文",sz:24pt)
  put(241.3pt,257pt,"开题报告",sz:24pt)
  let written(value)=block(width:198pt,text(size:15pt,top-edge:15pt,bottom-edge:0pt,value))
  let coverrow(x,y,w,label,value,height,face:zh-serif)={
    put(x,y,label,sz:15pt,face:face)
    rule(w,y + 2pt + height,w + 198pt,y + 2pt + height)
    if value!="" {
      place(top+left,dx:w - 63.8pt,dy:y - 65.2pt - 15pt,written(value))
    }
  }
  let title0=meta.title
  let date0=if priv("proposal_date")=="" {"年    月    日"} else {priv("proposal_date")}
  let rows=(
    (134pt,500.7pt,181.2pt,"学    号",priv("student_number"),zh-sans),
    (100pt,542pt,147.6pt,"姓    名",names,zh-serif),
    (100pt,583.3pt,147.6pt,"导    师",priv("advisor"),zh-serif),
    (113.9pt,624.6pt,180.6pt,"研究方向",priv("research_direction"),zh-serif),
    (97pt,665.9pt,220.8pt,"二级学科（领域）",priv("subject_secondary"),zh-serif),
    (97pt,707.2pt,280.9pt,"一级学科（专业学位类别）",priv("subject_primary"),zh-serif),
    (113.9pt,748.5pt,164.1pt,"学    院",priv("college"),zh-serif),
  )
  context {
    let extent(v)=calc.max(0pt,measure(written(v)).height - 15pt)
    let title-extra=extent(title0)
    let heights=rows.map(r=>extent(r.at(4)))
    let extra=heights.sum()
    let reclaim=calc.min(calc.max(0pt,92pt - title-extra),extra)
    let date-y=793.7pt + extra - reclaim
    let date-fits=measure(text(size:18pt,date0)).width <= 220pt
    if title-extra <= 116pt and date-y <= 818pt and date-fits {
      coverrow(162.9pt,355.9pt,229.6pt,"论文题目",title0,title-extra,face:zh-sans)
      let dy=-reclaim
      for (r,h0) in rows.zip(heights) {
        let (x,y,w,label,value,face)=r
        coverrow(x,y + dy,w,label,value,h0,face:face)
        dy+=h0
      }
      put(258.2pt,date-y,date0,sz:18pt)
      box(height:1pt)
      pagebreak()
    } else {
      put(162.9pt,355.9pt,"论文题目及基本信息见续页。",sz:15pt,face:zh-sans)
      box(height:1pt)
      pagebreak()
      align(center,text(size:18pt,weight:"bold")[开题报告封面（续）])
      block(breakable:true,above:15pt,[#strong[论文题目]　#title0])
      for (_,_,_,label,value,face) in rows {
        block(breakable:true,above:7pt,text(font:face,[#strong(label)　#value]))
      }
      block(breakable:true,above:15pt,align(center,text(size:18pt,date0)))
      pagebreak(weak:true)
    }
  }
  v(105pt)
  align(center,text(size:22pt,weight:"bold")[填　表　说　明])
  v(19pt)
  {
    set text(font:zh-fangsong,size:14pt,top-edge:14pt)
    set par(leading:15pt,spacing:11pt,first-line-indent:2em)
    for ins in ("1．只有学籍状态为注册或悬置的研究生才允许开题。但学籍状态为悬置的研究生只有在完成注册手续之后，开题报告及其评审结果才能被认可。",
    "2．硕士学位论文开题报告必须用计算机输入、打印。",
    "3．开题报告为A4大小，于左侧装订成册。硕士研究生应逐项认真填写，各栏空格不够时请自行加页。",
    "4．开题报告经指导教师审阅通过后，由硕士研究生在学科组或更大范围内宣读，并接受专家组质疑、评议。专家组由三名以上高级职称专家组成。开题报告应由硕士生导师为主体组成的评审小组评审。评审合格后，装订，归档，学院留存。",
    "5．硕士研究生应在选题前阅读相关领域的中外文资料，并写出不少于4000字的文献综述报告，引用参考文献的篇数不得低于本学科专业培养方案的规定。文献综述报告应反映国际和国内本领域的研究历史、现状和发展趋势。文献综述报告是开题报告的必要附件，开题报告通过后，由学院留存。",
    "6．“参考文献”著录按照GB7714-2015文参考文献著录规则执行。书写顺序为：[序号]·作者·论文名或著作名·杂志或会议名·卷号、期号或会议地点·出版社·页号·年。",) {par(ins)}
  }
  pagebreak()
  put(92.2pt,77.3pt,"一 简表",sz:14pt)
  for (x,y,xx,yy) in ((63.55pt,108.45pt,538.95pt,108.45pt),
    (84.35pt,132.25pt,538.45pt,132.25pt), (84.35pt,153.55pt,538.45pt,153.55pt), (84.35pt,174.35pt,538.45pt,174.35pt), (64.05pt,195.55pt,538.45pt,195.55pt),
    (64.05pt,217.05pt,538.45pt,217.05pt), (64.05pt,238.55pt,538.45pt,238.55pt), (134.45pt,260.05pt,538.45pt,260.05pt), (134.45pt,281.55pt,538.45pt,281.55pt),
    (64.05pt,303.05pt,538.45pt,303.05pt), (120.25pt,323.65pt,538.45pt,323.65pt), (84.85pt,344.55pt,538.45pt,344.55pt), (84.85pt,383.15pt,538.45pt,383.15pt),
    (84.85pt,403.85pt,538.45pt,403.85pt), (84.85pt,442.55pt,538.45pt,442.55pt), (84.85pt,465.25pt,538.45pt,465.25pt), (64.05pt,696.35pt,538.45pt,696.35pt),
    (84.85pt,724.85pt,538.45pt,724.85pt), (84.85pt,753.35pt,538.45pt,753.35pt), (64.05pt,781.85pt,538.95pt,781.85pt), (63.80pt,108.20pt,63.80pt,782.10pt),
    (84.60pt,108.70pt,84.60pt,195.80pt), (85.10pt,302.80pt,85.10pt,781.60pt), (120.00pt,108.70pt,120.00pt,153.80pt), (120.50pt,302.80pt,120.50pt,404.10pt),
    (134.70pt,195.30pt,134.70pt,303.30pt), (162.40pt,153.30pt,162.40pt,195.80pt), (163.10pt,403.60pt,163.10pt,442.80pt), (163.10pt,724.60pt,163.10pt,781.60pt),
    (170.20pt,302.80pt,170.20pt,344.80pt), (204.90pt,108.70pt,204.90pt,153.80pt), (212.70pt,195.30pt,212.70pt,303.30pt), (269.40pt,108.70pt,269.40pt,153.80pt),
    (269.40pt,174.10pt,269.40pt,303.30pt), (353.70pt,108.70pt,353.70pt,153.80pt), (354.40pt,174.10pt,354.40pt,195.80pt), (408.70pt,108.70pt,408.70pt,153.80pt),
    (474.90pt,195.30pt,474.90pt,303.30pt),
    (538.70pt,108.20pt,538.70pt,782.10pt),) {rule(x,y,xx,yy)}
  for (x,y,v) in ((69.30pt,124.15pt,"研"),
    (69.30pt,148.25pt,"究"),
    (69.30pt,172.35pt,"生"),
    (69.30pt,196.45pt,"简"),
    (91.90pt,124.65pt,"姓名"),
    (226.70pt,124.65pt,"性别"),
    (360.30pt,124.65pt,"出生年月"),
    (91.90pt,147.95pt,"学号"),
    (216.20pt,147.95pt,"入学时间"),
    (360.30pt,147.95pt,"身份证号"),
    (97.35pt,169.20pt,"学科、专业"),
    (92.10pt,190.05pt,"本科毕业时间"),
    (280.50pt,190.05pt,"本科毕业学校"),
    (78.35pt,211.25pt,"指导小组"),
    (163.30pt,211.25pt,"姓名"),
    (230.60pt,211.25pt,"职称"),
    (351.25pt,211.25pt,"工作单位"),
    (496.40pt,211.25pt,"签字"),
    (88.85pt,232.75pt,"导师"),
    (78.35pt,275.10pt,"小组成员"),
    (69.30pt,467.80pt,"研"),
    (69.30pt,491.90pt,"究"),
    (69.30pt,516.00pt,"课"),
    (69.30pt,540.10pt,"题"),
    (92.40pt,328.05pt,"名称"),
    (134.95pt,318.75pt,"中文"),
    (134.95pt,339.30pt,"英文"),
    (92.40pt,368.10pt,"类别"),
    (126.00pt,360.20pt,"国家项目（     ）： 部（省）项目（     ）；   企业项目（     ）；"),
    (126.00pt,384.30pt,"自拟项目（"),
    (190.26pt,384.30pt,"）；是否涉密（是/否，密级："),
    (344.76pt,384.30pt,"）"),
    (92.40pt,398.85pt,"性质"),
    (126.00pt,398.85pt,"基础研究（     ）；   应用基础研究（     ）；   应用技术研究（     ）"),
    (92.70pt,419.50pt,"与导师研究课"),
    (103.20pt,443.60pt,"题的关系"),
    (168.55pt,419.50pt,"是导师研究课题的一部分（     ）"),
    (168.55pt,443.60pt,"与导师研究课题无关（"),
    (285.31pt,443.60pt,"）"),
    (292.10pt,458.20pt,"摘        要"),
    (69.30pt,719.25pt,"关"),
    (69.30pt,743.35pt,"键"),
    (69.30pt,767.45pt,"词"),
    (90.60pt,714.90pt,"1.关键词限3~5 个；2.关键词之间用“；”分隔。"),
    (113.70pt,743.35pt,"中文"),
    (113.70pt,771.85pt,"英文"),) {put(x,y,v)}
  for (x,y,k) in ((122pt,124.7pt,"_name"),(247pt,124.7pt,"gender"),(413pt,124.7pt,"birth"),(122pt,148pt,"student_number"),(272pt,148pt,"matriculation"),(413pt,148pt,"identity_number"),(166pt,169.2pt,"subject_secondary"),(168pt,190.1pt,"undergrad_date"),(361pt,190.1pt,"undergrad_school"),(138pt,232.8pt,"advisor")) {
    put(x,y,if k=="_name" {name-list.at(0,default:"")} else if k in ("title_english","keywords_cn","keywords_en") {meta.at(k,default:"")} else {priv(k)})
  }
  let summary-row(x,y,v)=place(top+left,dx:x - 63.8pt,dy:y - 65.2pt - 10pt,{
    set par(leading:0pt,spacing:0pt)
    block(width:538.2pt - x,text(size:10pt,top-edge:10pt,bottom-edge:0pt,v))
  })
  summary-row(175pt,318.8pt,meta.title)
  summary-row(175pt,339.3pt,meta.at("title_english",default:""))
  summary-row(167pt,743.4pt,meta.at("keywords_cn",default:""))
  summary-row(167pt,771.9pt,meta.at("keywords_en",default:""))
  let abstract=slots.at("abstract",default:[])
  context {
    let long-abstract=measure(block(width:440pt,abstract)).height > 220pt
    place(top+left,dx:26.5pt,dy:404pt,block(width:440pt,if long-abstract {[摘要见续页。]} else {abstract}))
    box(height:1pt)
    pagebreak()
    if long-abstract {
      block(sticky:true,text(size:14pt,weight:"bold")[摘要（续页）])
      block(abstract)
      pagebreak(weak:true)
    }
  }

  let s(k)=slots.at(k,default:[])
  let n(k)=s(k)!=[] and s(k)!=none and s(k)!=""
  let refs=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let intro={
    s("body")
    if refs {render-bib(s("bibliography"))}
  }
  let item(title,data,height,gap,pad0:11.8pt,hsize:14pt,prompt:[],nested:[],fill-nested:false,nested-inset:5pt) = {
    block(above:0pt,below:0pt,sticky:true,{
      if hsize==18pt {
        text(size:18pt,weight:"bold",top-edge:18pt)[二 选题依据（研究意义，国内外研究现状及分析，附主要参]
        v(15.8pt)
        text(size:18pt,weight:"bold",top-edge:18pt)[考文献）]
      } else {text(size:14pt,top-edge:14pt,title)}
      v(pad0)
    })
    let filled=fill-nested
    block(width:100%,height:if filled {auto} else {height},breakable:filled,
      stroke:.5pt,above:0pt,below:0pt,inset:(left:5.5pt,right:5.5pt,top:if prompt==[] {nested-inset} else {29.2pt},bottom:5pt),{
        if prompt!=[] {prompt; if filled {v(5.1pt)}}
        if data!=[] {data}
        if nested!=[] {nested}
    })
    if gap>0pt {v(gap,weak:true)}
  }
  context {
    let filled=refs or measure(block(width:463.9pt,intro)).height>0.1pt
    item([],if filled {intro} else {[]},47.7pt,30.8pt,hsize:18pt,pad0:15.05pt,fill-nested:filled)
  }
  item([三 研究内容，研究目标，拟解决的关键问题以及方法],s("objectives"),39.2pt,30.8pt,fill-nested:n("objectives"))
  item([四 研究方案（拟采取的研究方案、技术路线及可行性分析）],s("plan"),47.7pt,30.8pt,fill-nested:n("plan"))
  item([五 课题的创新以及特点],s("innovation"),97.5pt,30.8pt,prompt:[说明研究内容、拟采用的研究方法、技术路线或预期成果中有哪些创新之处。],fill-nested:n("innovation"))
  item([六计划的研究进度和预期成果（论文、专利等）],s("schedule"),53.6pt,30.8pt,fill-nested:n("schedule"))
  let foundation=[
    1. 与本课题有关的研究工作积累和已取得的研究工作成绩（特别是前期探索实验结果）
    #if n("foundation") {s("foundation")}
    #if not n("foundation") {v(29.95pt)}
    2. 研究经费预算计划和落实情况。
    #if n("resources") {s("resources")}
  ]
  item([七课题已有研究工作基础],[],87pt,0pt,pad0:11.85pt,nested:foundation,fill-nested:n("foundation") or n("resources"),nested-inset:11.25pt)
}

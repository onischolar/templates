#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let g(k)=meta.at(k,default:"")
  let personal(k)=if named{g(k)}else{""}
  let part(k)=slots.at(k,default:[])
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let base=(paper:"a4",margin:(left:89.7pt,right:85pt,top:72pt,bottom:72pt),numbering:none,footer:none)
  let serif=zh-serif+latin-serif
  set document(title:meta.title,author:names)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,justify:true,first-line-indent:(amount:24pt,all:true))
  show heading:set text(font:zh-sans+latin-sans,size:12pt,weight:"bold")
  show heading:set block(above:8pt,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  let field(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.65pt),above:0pt,below:0pt,x)
  page(..base,header:none,context {
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    let cover-body(reduction:0pt)={
    align(center,image("school-name.png",alt:"上海交通大学校名",width:420pt))
    v(1pt)
    align(center,text(font:latin-serif,size:19pt)[SHANGHAI JIAO TONG UNIVERSITY])
    v(calc.max(10pt,47pt - reduction*.36))
    align(center,text(size:22pt)[本科生毕业设计（论文）中期检查报告])
    v(calc.max(10pt,39pt - reduction*.30))
    align(center,image("school-seal.png",alt:"上海交通大学校徽",width:164pt))
    v(calc.max(10pt,44pt - reduction*.34))
    grid(columns:(85pt,1fr),align:left+horizon,text(size:16pt)[论文题目：],field(text(size:16pt,meta.title)))
    v(8pt)
    pad(left:47pt,right:32pt,{
      set text(size:16pt)
      grid(columns:(80pt,1fr),row-gutter:3.8pt,align:bottom+left,
        [学生姓名：],field(names.join("、")),[学生学号：],field(personal("student_id")),
        [专　　业：],field(g("major")),[指导教师：],field(personal("advisor")),[学院（系）：],field(g("department")))
    })
    v(5pt)
    align(center,text(size:14pt)[教务处制表])
    }
    let overflow=calc.max(0pt,measure(block(width:420.58pt,above:0pt,below:0pt,cover-body())).height - 694pt)
    cover-body(reduction:overflow)
  })
  page(..base,header:none,{
    set text(size:14pt)
    set par(first-line-indent:0pt,leading:11pt,spacing:11pt)
    v(55pt)
    align(center,text(size:18pt)[填表说明])
    v(26pt)
    enum(
      [请每位学生根据学校及院（系）检查的要求认真进行自查，及时发现课题研究过程中存在的问题，分析原因，并提出解决思路和措施，明确下一阶段任务。],
      [每位学生应根据项目实施情况认真、实事求是填写。填写字体请用宋体小四号，并用 A4 纸打印，于左侧装订成册。],
      [毕业设计（论文）中期检查报告总字数应满足本院（系）要求。],
      [该表填写完毕后，须请指导教师审核，并签署意见。],
      [《上海交通大学本科生毕业设计（论文）中期检查报告》将作为答辩资格审查的主要材料之一。],
      [本表格不够可自行扩页。])
  })
  let badge=image("running-wordmark.png",alt:"上海交通大学校徽及中英文校名",width:126pt)
  let header=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),
    grid(columns:(126pt,1fr),align:bottom,
      badge,align(center,text(size:9pt)[毕业设计（论文）中期检查报告])))
  set page(..base,header:header,header-ascent:9%,margin:(left:88pt,right:82.3pt,top:96pt,bottom:72pt),
    background:place(top+left,dx:88pt,dy:96pt,rect(width:425pt,height:673pt,stroke:.5pt)))
  show footnote.entry: it=>block(inset:(bottom:10pt),it)
  let block-body(label,c)=pad(left:5pt,right:5pt,block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    v(7pt)
    block(sticky:true,above:0pt,below:7pt,label)
    c
  }))
  block-body([课题进展情况：],slots.body)
  for (k,l) in (("results",[课题研究已取得的阶段性成果：]),("problems",[存在的问题及解决思路：]),("plan",[下一阶段的工作计划和研究内容：])) {
    pagebreak(weak:true)
    block-body(l,part(k))
  }
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true)
    block-body([参考文献：],render-bib(slots.bibliography))
  }
  if named {
    pagebreak(weak:true)
    block-body([指导教师意见：],{
      if part("advisor-opinion")==[] {v(135pt)}else{part("advisor-opinion")}
      align(center,[指导教师签名：　　　])
      align(center,[年　月　日])
      v(40pt)
      [学院（系）意见：]
      part("department-opinion")
    })
    pagebreak(weak:true)
    v(15pt)
    align(center,[审查结果： □ 同 意　 □ 不 同 意])
    v(113pt)
    align(center,[学院（系）负责人签名：　　　])
    v(25pt)
    align(center,[年　月　日])
  }
}

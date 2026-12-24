#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let g(k)=meta.at(k,default:"")
  let private(k)=if named{g(k)}else{""}
  let part(k)=slots.at(k,default:[])
  let serif=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  let rule=.5pt
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(left:54pt,right:52.3pt,top:45.8pt,bottom:53pt),header:none,footer:none,numbering:none)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set block(above:8pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let row(c,inset:5pt)=block(width:100%,above:0pt,below:0pt,breakable:true,stroke:(left:rule,right:rule,bottom:rule),inset:inset,c)
  let panel(name,hint,detail,content,blank)={
    block(sticky:true,above:0pt,below:0pt,row({
      block(sticky:true,above:0pt,below:0pt,strong(name))
      if hint!=[] {v(11pt);pad(left:18pt,text(size:11pt,hint))}
    },inset:(x:5pt,y:10pt)))
    row({
      if content==[] {v(blank)}else{content}
      detail
    },inset:(x:5pt,y:9pt))
  }
  v(23pt)
  align(center,text(font:sans,weight:"bold",size:16pt)[毕业论文（设计）中期检查表一（师生用）])
  v(31pt)
  table(columns:(82pt,161.5pt,70.1pt,1fr),rows:(30.3pt,30.3pt,30.3pt,62.2pt),stroke:rule,inset:7pt,align:center+horizon,
    [学号],private("student_id"),[姓名],authors.join("、"),[学院],g("college"),[专业],g("major"),
    [指导教师],private("advisor"),[职称],private("rank"),
    [毕业论文#linebreak()（设计）题目],table.cell(colspan:3,align:left+horizon)[#meta.title])
  panel([1. 工作进度及执行情况（不少于 200 字）],[（是否按开题报告计划开展工作，与指导教师的见面、交流指导、考勤记录等情况）],[],part("progress"),164pt)
  panel([2. 工作小结（不少于 300 字）],[（简要小结已完成的内容、结论、成果，已撰写的文本章节等情况）],[],{
    slots.body
    if slots.bibliography not in (none,[]) {heading([参考文献],numbering:none);render-bib(slots.bibliography)}
  },0pt)
  pagebreak(weak:true)
  line(length:100%,stroke:rule)
  row(v(35pt),inset:5pt)
  panel([3. 存在问题及解决方案（描述具体问题及解决方案）],[],[],part("difficulties"),168pt)
  if named {
    table(columns:(97pt,1fr),rows:(37pt,),stroke:rule,inset:7pt,align:center+horizon,[学生签名],[　　　　　　　　　年　月　日])
    row([4. 指导教师填写栏目（在正确项后方框内划√）],inset:(x:5pt,y:16pt))
    row([1. 毕业论文（设计）进展情况：#linebreak() 提前完成 □；　正常进行 □；　延期滞后 □])
    row([2. 开题报告（含文献综述）、外文翻译、文本撰写质量及规范性#linebreak() 好 □；　一般 □；　差 □])
    row([3. 已完成的毕业论文（设计）中期质量评价：#linebreak() 好 □；　一般 □；　差 □])
    row([4. 截至目前对学生的指导次数：#g("meeting_count")　　次])
    row([5. 能否按期完成毕业论文（设计）：　能 □　　否 □])
    row({
      [6. 问题与建议以及下阶段指导重点：]
      if part("advisor-comment")==[] {v(58pt)}else{part("advisor-comment")}
      align(right,[指导教师签名：　　　年　月　日])
    })
  }
  v(7pt)
  [注：此表需双面打印]
}

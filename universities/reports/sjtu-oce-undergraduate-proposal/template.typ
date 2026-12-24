#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let br()=pagebreak(weak:true)
  let cn=(..latin-serif,..zh-serif)
  let base=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:29.99mm))
  let safe(k)=if blind{""}else{g(k)}
  let line(c,n:14pt,w:"bold")=align(center,text(c,font:cn,size:n,weight:w))
  let large(c)=block(width:100%,above:12pt,below:10pt,sticky:true,text(c,weight:"bold"))
  let cell(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);c})
  let frame(t,c)=block(width:100%,inset:5pt,stroke:.65pt,{
    if t!=[]{large(t)}
    c
  })
  let leaf(c)=page(..base,header:none,footer:none,numbering:none,c)
  let value(v,w)=block(width:w,stroke:(bottom:.45pt),text(v,size:12pt))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  if not blind{
    leaf({
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      v(8mm);align(center,image("wordmark.png",width:145mm));v(5mm)
      line([SHANGHAI JIAO TONG UNIVERSITY],n:12pt,w:"regular");v(15mm)
      line([本科生毕业设计（论文）开题报告],n:16pt,w:"regular");v(13mm)
      align(center,image("seal.png",width:53mm));v(1fr)
      grid(columns:(auto,1fr),column-gutter:5pt,[论文题目：],value(meta.title,100%));v(8pt)
      align(center,block(width:115mm,grid(columns:(28mm,1fr),row-gutter:5pt,align:left+top,
        [学生姓名：],value(names.join("、"),100%),[学生学号：],value(g("student_id"),100%),
        [专　　业：],value(g("major"),100%),[指导教师：],value(g("advisor"),100%),
        [学院（系）：],value(g("department"),100%))))
      v(8mm);line([教务处制表],n:12pt,w:"regular");v(6mm)
    })
    leaf({
      line([填表说明],n:16pt);v(13pt)
      enum(
        [根据《上海交通大学关于本科生毕业设计（论文）工作的若干规定》，每位学生应认真撰写开题报告。],
        [在指导教师指导下如实填写；外来语同时写原文和中文，缩写词首次出现时注明全称。],
        [查阅与论文相关的主要参考文献不少于十篇，其中应有一定比例的外文资料；参考文献按本校本科毕业设计（论文）撰写规范著录。],
        [开题报告字数按所在院系要求执行。],
        [以小四号宋体填写，A4打印并左侧装订。],
        [填写后请交指导教师审核并签署意见。],
        [开题报告是毕业答辩资格审查的材料之一。],
        [本表可以按需加页。],
      )
    })
  }
  let header=cell(grid(columns:(45mm,1fr),align:left+horizon,
    if blind{[]}else{image("running.png",width:43.5mm)},
    align(center,text([毕业设计（论文）开题报告],size:10.5pt))))
  set page(..base,header:block(width:100%,inset:(bottom:3pt),stroke:(bottom:.6pt),header),
    header-ascent:10mm,footer:none,numbering:none)
  line([毕业设计（论文）开题报告]);v(5mm)
  table(columns:(22mm,1fr,22mm,1fr,22mm,1fr),stroke:.65pt,inset:4pt,
    cell([论文题目]),table.cell(colspan:5,cell(meta.title)),
    cell([课题来源]),cell(g("source")),cell([课题性质]),cell(g("nature")),cell([项目编号]),cell(g("project_code")))
  frame([课题研究目的和意义（含国内外研究现状综述）：],{
    if "abstract" in slots{slots.abstract}
    if "abstract-en" in slots{slots.at("abstract-en")}
    slots.body
  })
  let part(k,t)=if k in slots{br();frame(t,slots.at(k))}else if not blind{br();frame(t,v(18mm))}
  part("research-content",[课题研究内容：])
  part("research-method",[研究方法和研究思路（技术路线）：])
  if "expected-results" in slots{part("expected-results",[预期研究结果：])}
  if g("progress")!="" or not blind{
    br();frame([计划进度安排：],{
      let rows=g("progress").split("\n").filter(v=>v!="")
      table(columns:(14mm,1fr,40mm,27mm),inset:5pt,stroke:.65pt,
        table.header([序号],[课题各阶段内容],[时间安排],[备注]),
        ..if rows.len()==0{([1],[],[],[],[2],[],[],[])}
        else{rows.enumerate().map(((i,x))=>{
          let fields=x.replace("；",";").split(";")
          (str(i+1),fields.first(),fields.at(1,default:""),fields.at(2,default:""))
        }).flatten()})
    })
  }
  if slots.bibliography not in (none,[]){br();frame([参考文献：],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt))}
  if "appendix" in slots{br();frame([附录],slots.appendix)}
  if not blind and "acknowledgements" in slots{br();frame([致谢],slots.acknowledgements)}
  if not blind{
    br();frame([指导教师意见（课题难度是否适中、工作量是否饱满、进度安排是否合理、工作条件是否具备、是否同意开题等）：],{
      if "advisor-opinion" in slots{slots.at("advisor-opinion")}else{v(21mm)}
      align(right,cell([指导教师签名：#safe("advisor_name")]))
      v(4pt);align(right,cell(if safe("advisor_date")==""{[年　月　日]}else{safe("advisor_date")}))
    })
    v(5mm);frame([学院（系）意见：],{
      if "school-opinion" in slots{slots.at("school-opinion")}else{v(16mm)}
      align(center,cell([审查结果： #if safe("school_result")=="同意"{[☑]}else{[□]} 同意　#if safe("school_result")=="不同意"{[☑]}else{[□]} 不同意]))
      v(8pt);align(right,cell([学院（系）负责人签名：#safe("school_sign")]))
      v(4pt);align(right,cell(if safe("school_date")==""{[年　月　日]}else{safe("school_date")}))
    })
  }
}

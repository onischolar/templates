#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let take(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let pg=(paper:"a4",margin:(x:65.4pt,top:72.2pt,bottom:79pt),header:none,footer:none,numbering:none)
  set document(title:meta.title,author:names)
  set page(..pg)
  set text(font:(..zh-serif,..latin-serif),size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:3.6pt,justify:false)
  set heading(numbering:(..n)=>{
    let v=n.pos(); let a=v.last()
    if v.len()==1 {numbering("一、",a)}
    else if v.len()==2 {numbering("（一）",a)}
    else if v.len()==3 {numbering("1.",a)}else{numbering("（1）",a)}
  })
  show heading: it=>block(above:6pt,below:4pt,sticky:true,it)
  let page-title(x)=align(center,text(x,font:zh-sans,size:16pt,weight:"bold"))
  let marked=(selected,x)=>[#{if selected==x{"☑"}else{"□"}}#x]
  let rows=(raw)=>raw.split("\n").filter(x=>x!="").map(x=>x.replace("；",";").split(";"))
  let boxbody(c,reserve)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:(right:.5pt,left:.5pt,bottom:.5pt),inset:(x:5.4pt,y:4pt),{
    c
    if c==[]{v(reserve)}
  })
  let cell-title(c)=block(width:100%,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.4pt,y:4pt),c)
  let refblock()={
    if slots.bibliography not in (none,[]) {block(above:8pt,below:4pt,sticky:true,text([参考文献],weight:"bold"));render-bib(slots.bibliography)}
  }
  let ymd(k)=if g(k)==""{[　　年　　月　　日]}else{g(k)}
  if not blind {
    page(..pg,{
      align(center,image("wordmark.png",width:190.56pt));v(6pt)
      align(center,text([本科毕业论文（设计）开题报告],size:26pt,font:zh-sans,weight:"bold"))
      v(20pt);align(center,image("crest.png",width:106.56pt));v(94pt)
      let labels=("姓　　名:","学　　号:","学　　院:","专　　业:","班　　级","指导教师:")
      let values=(names.join("、"),g("student_id"),g("college"),g("major"),g("student_class"),g("advisor"))
      set text(font:zh-sans,size:16pt)
      let labelrows=labels.zip(values).map(((label,value))=>(label,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),value))).flatten()
      let wide=values.any(v=>v!=none and str(v).len()>16)
      align(center,grid(columns:(92pt,if wide{220pt}else{126pt}),align:(right+horizon,left+horizon),inset:(top:6.5pt,bottom:6.5pt),..labelrows))
      v(if wide{40pt}else{86pt});align(center,[#ymd("date") 填])
    })
  }
  page-title([开题报告]);v(8pt)
  table(columns:(84.8pt,1fr),stroke:.5pt,inset:(x:5.4pt,y:3pt),align:(center+horizon,left+horizon),
    [毕业论文（设#linebreak()计）题目],meta.title)
  boxbody({
    text([选题背景及意义、国内外研究现状、研究方法和思路等，不少于2000字，并列出参考文献。])
    v(7pt);slots.body;refblock()
  },0pt)
  let objectives=[毕业论文（设计）的主要内容（列出具体任务）、预期目标及拟解决的关键问题]
  cell-title(objectives)
  boxbody(take("objectives"),157pt)
  pagebreak(weak:true)
  cell-title([毕业论文（设计）提纲])
  boxbody(take("outline"),303pt)
  let plan=rows(g("schedule"))
  cell-title([毕业论文（设计）工作计划])
  table(columns:(56.5pt,117pt,1fr),stroke:.5pt,rows:(21.6pt,),inset:(x:5.4pt,y:3pt),align:(center+horizon,left+horizon,left+horizon),
    table.header([序号],[起止时间],[各阶段工作内容]),
    ..range(calc.max(14,plan.len())).map(i=>{
      let r=plan.at(i,default:())
      (if r.len()>0{str(i+1)}else{[]},r.at(0,default:[]),r.at(1,default:[]))
    }).flatten())
  if "appendix" in slots{pagebreak(weak:true);slots.appendix}
  if not blind{
    pagebreak(weak:true)
    let ty=("理论研究","应用研究","技术开发","工程设计")
    let src=("国家重点研发计划项目","国家社科规划、基金项目","国家自然科学基金项目","中央、国家各部门项目","教育部人文、社会科学研究项目","省（自治区、直辖市）项目","国际合作研究项目","与港、澳、台合作研究项目","企、事业单位委托项目","外资项目","国防项目","学校自选项目","非立项","其他")
    let adviser=[指导教师意见包括课题难度是否适中、工作量是否饱满、进度安排是否合理、工作条件是否具备、是否同意开题等。]
    table(columns:(19.4pt,37pt,1fr),stroke:.5pt,rows:(32pt,109pt,490pt),inset:(x:5.4pt,y:4pt),
      align:(center+horizon,center+horizon,left+top),
      table.cell(rowspan:3,inset:1pt)[指#linebreak()导#linebreak()教#linebreak()师#linebreak()填#linebreak()写],
      [论文#linebreak()类型],ty.map(x=>marked(g("research_type"),x)).join(h(6pt)),
      [选题#linebreak()来源],grid(columns:(1fr,1fr),row-gutter:2pt,..src.map(x=>marked(g("project_source"),x))),
      [指导#linebreak()教师#linebreak()意见],{
        adviser;v(6pt);take("advisor-opinion");v(1fr)
        [导师（签字）:　　　　　　　　　年　　月　　日]
      })
    pagebreak(weak:true)
    page-title([开题报告评审纪要]);v(19pt)
    let people=rows(g("reviewers"))
    let count=calc.max(3,calc.ceil(people.len()/2))
    table(columns:(40.9pt,106.3pt,92.1pt,101.4pt,1fr),stroke:.5pt,rows:(31.5pt,..range(count).map(_=>22.8pt),468pt,62pt),inset:(x:5pt,y:4pt),align:center+horizon,
      table.cell(rowspan:count+1)[评审#linebreak()专家#linebreak()信息],
      [姓名],[职称],[姓名],[职称],
      ..range(count).map(i=>{
        let a=people.at(2*i,default:());let b=people.at(2*i+1,default:())
        (a.at(0,default:[]),a.at(1,default:[]),b.at(0,default:[]),b.at(1,default:[]))
      }).flatten(),
      [问#linebreak()题#linebreak()及#linebreak()建#linebreak()议],
      table.cell(colspan:4,align:left+top,take("review-comments")),
      table.cell(colspan:5,align:left+top,{
        [是否通过： #marked(g("decision"),"是")　#marked(g("decision"),"否")]
        v(10pt);align(right,[评审组长（签字）：　　　　　#linebreak()年　　月　　日　　])
      }))
  }
}

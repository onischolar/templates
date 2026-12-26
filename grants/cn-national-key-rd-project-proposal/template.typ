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
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:m("title",d:"国家重点研发计划项目申报书"),author:())
  set page(paper:"a4",margin:(x:25mm,top:25mm,bottom:30mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",region:"CN",top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:2em,justify:true)
  set heading(numbering:none)
  show heading:set text(font:zh-sans,size:14pt,weight:"bold",top-edge:14pt,bottom-edge:0pt)
  show heading:set par(leading:7pt,spacing:0pt,first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:9pt,below:7pt)
  show heading.where(level:1):set align(center)
  show figure.caption:set par(leading:6pt,spacing:4pt,first-line-indent:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:5pt)
  show table.cell:set par(leading:6pt,spacing:3pt,first-line-indent:0pt)
  let part=m("document_part",d:"all")
  let all=part=="all"
  let sec(h,k,lvl:2)={heading(level:lvl,h);if has(s(k)){s(k)}else{[无]}}
  if all or part=="summary"{
    heading(level:1,[申报项目简介])
    if has(s("abstract")){s("abstract")}else{[无]}
  }
  if all or part=="one"{
    if all{pagebreak()}
    heading(level:1,[第一部分　国内外现状及趋势分析])
    if has(s("background")){s("background")}else{[无]}
    if has(s("representative-results")){s("representative-results")}
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)}
  }
  if all or part=="two"{
    if all{pagebreak()}
    heading(level:1,[第二部分　研究目标及内容])
    heading(level:2,[一、项目目标及考核指标])
    sec([（一）申报项目与所属指南方向的关联关系],"alignment",lvl:3)
    sec([（二）项目目标及考核指标、考核方式/方法],"objectives",lvl:3)
    if has(s("indicators")){s("indicators")}
    sec([（三）项目预期成果的呈现形式及描述],"deliverables",lvl:3)
    heading(level:2,[二、项目研究内容、研究方法及技术路线])
    heading(level:3,[（一）项目的主要研究内容])
    if has(s("body")){
      set heading(offset:2,outlined:false)
      s("body")
    }else{[无]}
    heading(level:3,[（二）项目拟采取的研究方法])
    sec([1. 针对项目研究拟解决的问题，拟采用的方法、原理、机理、算法、模型等],"methods",lvl:4)
    sec([2. 项目研究方法（技术路线）的可行性、先进性分析],"feasibility",lvl:4)
    heading(level:2,[三、课题分解方案])
    sec([（一）课题分解情况],"task-breakdown",lvl:3)
    sec([（二）各课题内容],"task-details",lvl:3)
    sec([四、主要创新点],"innovation")
    sec([五、预期经济社会效益],"impact")
  }
  if all or part=="three"{
    if all{pagebreak()}
    heading(level:1,[第三部分　申报单位及参与单位研究基础])
    heading(level:2,[一、申报单位的已有工作基础、研究成果、研究队伍等])
    sec([（一）项目、课题牵头单位在该研究方向的前期任务承担及综合绩效评价（验收）情况、相关研究成果],"prior-work",lvl:3)
    sec([（二）项目及课题负责人的科研水平及主要成果],"capability",lvl:3)
    sec([（三）项目、课题牵头单位相关科研条件支撑状况],"facilities",lvl:3)
    if has(s("enterprise")){
      sec([（四）项目牵头企业运行状况],"enterprise",lvl:3)
    }
    sec([二、参与单位、团队的选择原因及其优势],"partners")
    sec([三、相关的国际合作与交流],"international-cooperation")
  }
  if all or part=="four"{
    if all{pagebreak()}
    sec([第四部分　进度安排],"timetable",lvl:1)
  }
  if all or part=="five"{
    if all{pagebreak()}
    heading(level:1,[第五部分　项目组织实施、保障措施及风险分析])
    sec([一、项目组织实施机制],"management")
    sec([二、保障措施],"safeguards")
    sec([三、知识产权对策、成果管理及合作权益分配],"intellectual-property")
    sec([四、风险分析及对策],"risk")
  }
}

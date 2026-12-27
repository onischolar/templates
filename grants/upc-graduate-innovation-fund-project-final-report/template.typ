#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let b=meta.is_blind
  let a=if b {()} else {meta.authors}
  let lead=a.at(0,default:(:))
  let who(x)=x.at("name",default:"")
  let aff(x)=x.at("affiliation_list",default:()).map(y=>y.name).join("；")
  let g(k)={let v=meta.at(k,default:"");if v==none {""}else{v}}
  let p(k)=if b {""}else{g(k)}
  let part(s)=s.replace("｜","|").split("|")
  let rows(s)=s.split("\n").filter(x=>x!="").map(part)
  let at(s,i)=s.at(i,default:"")
  let breakline(s,w)=context {
    for m in (if s==none {""}else{str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let x=m.text
      if x.match(regex("^[!-~]+$"))==none or measure(text(x)).width<=w {text(x)}
      else {let l="";for c in x.clusters(){if l!="" and measure(text(l+c)).width>w {text(l);linebreak();l=c}else{l+=c}};text(l)}
    }
  }
  let s(k)=slots.at(k,default:[])
  let h(x)=block(sticky:true,above:0pt,below:8pt,text(font:zh-sans,size:14pt,weight:"bold",x))
  let td(n,x)=table.cell(colspan:n,x)
  let hc(v,x)=grid(columns:(0pt,1fr),align:horizon,box(height:v),x)
  let br()=pagebreak(weak:true)
  let folio=context {align(center,text(font:latin-serif,size:10.5pt,str(counter(page).get().first())))}
  let fonds=[“中国石油大学（华东）研究生创新基金项目”（Innovation fund project for graduate student of China University of Petroleum (East China)）和“中央高校基本科研业务费专项资金资助”（the Fundamental Research Funds for the Central Universities）]
  let uname=if p("unit")!="" {p("unit")}else{aff(lead)}
  set document(title:meta.title,author:a.map(who))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:10pt,spacing:10pt)
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:74pt,bottom:66pt))
  let cover(f)={
    v(15pt*f);pad(left:-5pt,text(size:14pt)[项目批准号：#breakline(p("project_no"),200pt)])
    v(65pt*f)
    align(center,text(font:zh-sans,size:24pt,weight:"bold")[中国石油大学（华东）])
    v(39pt*f)
    align(center,text(font:zh-sans,size:39pt,weight:"bold")[研究生创新基金项目])
    v(57pt*f)
    align(center,text(font:zh-sans,size:39pt,weight:"bold")[结题报告])
    v(91pt*f)
    pad(left:12pt,right:3pt,{
      set text(size:15pt)
      for (k,x) in (([项目名称：],meta.title),([项目类型：],g("project_type")),([研究期限：],if g("period")=="" {"　 年　月——　 年　月"}else{g("period")}),([负 责 人：],who(lead)),([承担单位：],uname),([联系电话：],p("phone")),([电子邮件：],p("email"))){
        grid(columns:(83pt,1fr),align:left+bottom,k,block(width:100%,above:0pt,below:0pt,inset:(bottom:2pt),stroke:(bottom:.5pt),breakline(x,315pt)))
        v(11pt*f)
      }
    })
    v(18pt*f);align(center,text(size:14pt,if p("cover_date")=="" {[年　 月　 日填]}else{p("cover_date")}))
  }
  context {
    let fit(l:0.0,r:1.0,n:10)={let q=(l+r)/2;if n==0 {l}else if measure(block(width:415pt,cover(q))).height < 695pt {fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
    cover(fit())
  }
  br()
  v(36pt);align(center,text(font:zh-sans,size:22pt,weight:"bold")[结题报告填写说明]);v(34pt)
  {
    set text(size:15pt)
    set par(leading:24pt,spacing:24pt,first-line-indent:1.4em)
    [1．各项内容要认真填写，文字表达明确、严谨、扼要。文字叙述部分用宋体小4号字。];parbreak()
    [2．项目所取得的成果需标注#fonds。];parbreak()
    [3．结题报告需附项目主要成果证明材料，论文只附首页和标注资助页，升级项目附项目批复文件。];parbreak()
    [4．书面材料均用A4纸打印，于左侧胶订。电子版需与纸质材料内容一致。]
  }
  br()
  set page(footer:folio)
  counter(page).update(1)
  h([一、预期成果与考核指标完成情况（与任务书对比填写）]);s("targets")
  br();h([二、研究内容执行情况（任务书主要研究内容完成情况，详细填写）]);s("body")
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {render-bib(slots.bibliography)}
  br()
  let list(cs,head,data,n,rowh)={
    set text(size:10.5pt)
    table(columns:cs,stroke:.6pt,align:center+horizon,inset:4pt,table.header(repeat:true,..head),
      ..range(if data.len()==0 {n}else{data.len()}).map(i=>{
        let rr=data.at(i,default:())
        (hc(rowh,if rr.len()==0 {[]}else{str(i+1)}),..range(cs.len()-1).map(j=>breakline(at(rr,j),cs.at(j+1)-9pt)))
      }).flatten())
  }
  set page(flipped:true,margin:(left:66pt,right:76pt,top:92pt,bottom:58pt),footer:folio)
  h([三、主要成果目录和数据统计表]);text(size:10.5pt)[1.论文成果]
  list((33pt,224pt,60pt,61pt,70pt,71pt,58pt,123pt),([序号],[论文名称],[第一作者],[论文状态],[发表期次或录用日期],[收录情况],[标注情况],[期刊名称]),if b {()}else{rows(p("papers"))},5,18pt)
  v(10pt);text(size:10.5pt)[注：“论文状态”是指“已发表”或“已录用”，“已发表”论文放在前面，“已录用”论文排在后面；#linebreak()
  　　“收录情况”是指被四大检索系统收录情况；#linebreak()
  　　“标注情况”是指是否标有#fonds。]
  br();v(49pt);text(size:10.5pt)[2.其他成果]
  list((42pt,243pt,89pt,77pt,79pt,81pt,85pt),([序号],[成果名称],[成果类型],[成果等级],[项目负责人排名],[成果编号],[获得成果日期]),if b {()}else{rows(p("other_results"))},5,21pt)
  br()
  set page(flipped:false,margin:(left:90pt,right:90pt,top:74pt,bottom:66pt),footer:folio)
  text(size:10.5pt)[3.项目成果数据统计表]
  let stat=rows(p("statistics"))
  let sv(i,j)=breakline(at(stat.at(i,default:()),j),78pt)
  let labelled(x,i,j)=[#x#if at(stat.at(i,default:()),j)!=""{linebreak();sv(i,j)}]
  pad(left:-30pt,right:-30pt,{
    set text(size:10.5pt)
    table(columns:(63pt,103pt,103pt,103pt,103pt),stroke:.6pt,align:center+horizon,inset:4pt,
      table.cell(rowspan:4,[学术交流]),hc(29pt,[大会特邀报告#linebreak()（篇）]),[分组报告#linebreak()（篇）],[邀请讲学#linebreak()（次）],[被邀讲学#linebreak()（次）],
      ..range(4).map(j=>hc(20pt,labelled([国际],0,j))),..range(4).map(j=>hc(20pt,labelled([国内],1,j))),
      td(4,align(left,hc(20pt,[举办国际、国内学术会议次数及参加人数：#breakline(at(stat.at(2,default:()),0),223pt)]))),
      table.cell(rowspan:4,[发表论著]),hc(29pt,[期刊发表#linebreak()（篇）]),[论文集#linebreak()（篇）],[专著出版#linebreak()（本）],[编写教材#linebreak()（本）],
      ..([国际],[国际],[主编],[主编]).enumerate().map(((j,z))=>hc(20pt,labelled(z,3,j))),
      ..([国内],[国内],[参编],[参编]).enumerate().map(((j,z))=>hc(20pt,labelled(z,4,j))),
      td(4,align(left,hc(18pt,[收录情况 SCI: #sv(5,0) 篇；EI: #sv(5,1) 篇；ISTP: #sv(5,2) 篇；ISR: #sv(5,3) 篇；其它收录：#sv(5,4)]))),
      table.cell(rowspan:2,[发明专利]),hc(21pt,[申请（项）]),[已授权（项）],grid(columns:(1fr,1fr),[国际（项）],[国内（项）]),[经济效益（万元）],
      hc(20pt,sv(6,0)),sv(6,1),grid(columns:(1fr,1fr),sv(6,2),sv(6,3)),sv(6,4),
      table.cell(rowspan:2,[学术奖励（获奖类别、等级、项数）]),td(2,hc(48pt,labelled([国家级],7,0))),td(2,labelled([省部级],7,1)),
      td(2,hc(48pt,labelled([国际学术奖],7,2))),td(2,labelled([其它],7,3)),
      table.cell(rowspan:3,[人才培养(人)]),hc(20pt,[博士后]),[博士（已获学位）],[硕士（已获学位）],[学士（已获学位）],
      ..range(4).map(j=>hc(20pt,sv(8,j))),td(4,align(left,hc(18pt,[入选科技人才计划类别、次数：#breakline(at(stat.at(9,default:()),0),220pt)]))),
      [项目升级情况],td(4,align(left,hc(87pt,[本项目的延续研究获得上级部门资助情况（项目类型、编号、名称、资助金额、研究期限等）：#linebreak()#if not b {s("upgrade")}]))),
    )
  })
  br();h([四、主要研究人员名单])
  let ap=rows(p("profiles"))
  pad(left:-4pt,right:-4pt,{
    table(columns:(56pt,72pt,87pt,77pt,131pt),stroke:.6pt,inset:4pt,align:center+horizon,table.header(repeat:true,hc(20pt,[序号]),[姓名],[出生年月],[职务/职称],[工作单位]),
      ..range(if a.len()==0 {8}else{a.len()}).map(i=>{let x=a.at(i,default:(:));let y=ap.at(i,default:());(hc(20pt,[#(i+1).]),breakline(who(x),62pt),breakline(at(y,0),77pt),breakline(at(y,1),67pt),breakline(aff(x),122pt))}).flatten())
  })
  br();h([五、项目经费决算表　　　　　　 #text(size:10.5pt)[（金额单位：万元）]])
  let budget=rows(p("budget"))
  pad(left:-19pt,right:-20pt,{
    set text(size:10.5pt)
    table(columns:(118pt,57pt,57pt,58pt,164pt),stroke:.6pt,align:center+horizon,inset:4pt,
      hc(26pt,[项目名称]),td(4,breakline(meta.title,326pt)),hc(26pt,[项目负责人]),td(2,breakline(who(lead),105pt)),[项目批准号],breakline(p("project_no"),153pt),
      hc(34pt,[科　目]),[批准预算],[调整后预算],[累计支出],[说　明],
      ..([1、仪器设备费],[（1）购置],[（2）试制],[（3）维修、租赁],[2、实验材料费],[3、测试化验加工费],[4、差旅费/会议费/国际合作与交流费],[5、出版物/文献/信息传播费/知识产权事物费],[6、劳务费],[7、专家咨询费],[8、其它],[合　计]).enumerate().map(((i,k))=>{
        let z=budget.at(i,default:());(hc(29pt,k),..range(3).map(j=>breakline(at(z,j),47pt)),if i==11 {[----]}else{breakline(at(z,3),149pt)})
      }).flatten())
  })
  if not b {
    v(12pt);text(size:10.5pt)[注：1. 经费决算表须通过“e站通”进行在线审批（操作流程参见：#link("http://kjc.upc.edu.cn/2019/0404/c5135a202098/page.htm")）。#linebreak()
          2.#strong[“e站通”审批后形成《中国石油大学（华东）科研项目经费决算审签表》]，#text(fill:rgb("#ee0000"),weight:"bold")[审签表需置于此页之后，与结题报告一并装订]。]
    br()
    pad(left:-26pt,right:-26pt,{
      let review(t,z,sign)=block(width:100%,stroke:.6pt,inset:5pt,above:0pt,below:0pt,breakable:false,{
        h(t);z;align(right,pad(right:84pt,sign))
      })
      review([六、项目负责人责任承诺：],{v(40pt);text(size:16pt,weight:"bold")[本结题报告所填内容全部属实。];v(42pt)},[负责人（签字）：　　　　　 年　月　日])
      review([七、答辩小组意见],v(142pt),[成员（签字）：　　　　　 年　月　日])
      review([八、学院审查意见],v(105pt),[负责人（签字）：　　　　 公章　　 年　月　日])
      review([八、研究生院审批意见],v(125pt),[负责人（签章）：　　　　 年　月　日])
    })
  }
}

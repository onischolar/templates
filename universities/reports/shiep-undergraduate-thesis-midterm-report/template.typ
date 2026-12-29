#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let named=not meta.is_blind
  let author=if named{meta.authors.map(a=>a.name)}else{()}
  let get(k)=meta.at(k,default:"")
  let priv(k)=if named{get(k)}else{""}
  let take(k)=slots.at(k,default:[])
  let ser=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  let stroke=.5pt
  let props=(paper:"a4",header:none,numbering:none,footer-descent:0%,footer:context align(center,
    text(font:ser,size:10.5pt)[#counter(page).display("1") / #counter(page).final().first()]))
  set document(title:meta.title,author:author)
  set text(font:ser,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,justify:true)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set block(above:8pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let cap(l,x)=grid(columns:(91pt,1fr),align:left+horizon,l,block(width:100%,above:0pt,below:0pt,inset:(bottom:2pt),
    stroke:(bottom:.56pt),if x==""{[#h(1em)]}else{x}))
  page(..props,margin:(left:72pt,right:72pt,top:72pt,bottom:65pt),{
    let wide=(meta.title,get("college"),get("major"),author.join("、"),priv("student_id"),priv("student_class"),priv("phone"),priv("email"),priv("site"),priv("organization"),priv("advisor"),priv("external_advisor")).any(x=>x!=none and str(x).len()>18)
    place(top+left,image("midterm-emblem.png",alt:"上海电力大学校徽",width:85.35pt))
    v(if wide{30pt}else{41pt})
    align(center,pad(right:33pt,text(font:sans,size:42pt,weight:"bold")[上海电力大学]))
    v(if wide{38pt}else{49pt})
    align(center,text(font:sans,size:36pt,weight:"bold")[本科毕业设计（论文）])
    v(if wide{30pt}else{42pt})
    align(center,text(font:sans,size:36pt,weight:"bold")[中期检查表])
    v(if wide{35pt}else{65pt})
    pad(left:if wide{8pt}else{42pt},right:if wide{8pt}else{35pt},block(width:100%,{
      set text(size:14pt)
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      let d(l1,v1,l2,v2)=grid(columns:(1fr,1fr),column-gutter:15pt,cap(l1,v1),cap(l2,v2))
      for row in (
        cap([课题名称：],meta.title),cap([学院（部）：],get("college")),
        ..if str(priv("student_id")).len()>14 {(cap([学生姓名：],author.join("、")),cap([学号：],priv("student_id")))}else{(grid(columns:(1.55fr,1fr),align:left+horizon,column-gutter:12pt,cap([学生姓名：],author.join("、")),cap([学号：],priv("student_id"))),)},
        d([专　　业：],get("major"),[班级：],priv("student_class")),
        ..if str(priv("email")).len()>24 {(cap([联系电话：],priv("phone")),cap([Email：],priv("email")))}else{(d([联系电话：],priv("phone"),[Email：],priv("email")),)},
        cap([毕业设计地点：],priv("site")),cap([毕业设计单位：],priv("organization")),
        cap([校内指导教师：],priv("advisor")),cap([校外指导教师：],priv("external_advisor")),
      ) {block(above:0pt,below:0pt,row);v(if wide{7pt}else{10pt})}
      v(4pt)
      align(center,if priv("date")=="" {[20　年　月　日]}else{priv("date")})
    }))
  })
  set page(..props,margin:(left:66.5pt,right:100.5pt,top:103.2pt,bottom:85pt),footer-descent:20%)
  let blockrow(l,c,h)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:(left:stroke,right:stroke,bottom:stroke),inset:(x:6pt,y:9pt),{
    block(sticky:true,above:0pt,below:8pt,l)
    if c==[] and h>0pt{v(h)}else{c}
  })
  let title(t)={
    line(length:100%,stroke:stroke)
    blockrow(strong(t),[],0pt)
  }
  title([1. 前期总结（本页由学生总结填写，请指导教师批阅）])
  for (tag,label,h) in (
    ("assignment-status",[1.1 毕业设计（论文）任务书（是否已领到完整的纸质任务书，并通读明晓所有任务、时间、节点）],46pt),
    ("proposal-status",[1.2 毕业设计（论文）开题报告（是否已完成并提交包括文献综述、外文资料翻译等在内的完整的开题报告）],46pt),
    ("meeting-record",[1.3 毕业设计（论文）执行记录（开始毕业设计（论文）工作以来，与指导教师的约定见面、交流指导、考勤记录状况）],46pt),
    ("progress",[1.4 毕业设计（论文）工作进度（毕业设计工作是否按任务书、开题报告等如期执行，不少于 200 字）],127pt),
    ("credit-status",[1.5 课程学分状况（截止第八学期第 8 周，详细总结学分、补救措施、课程平均绩点及外语考试情况）],50pt),
  ) {blockrow(label,take(tag),h)}
  pagebreak(weak:true)
  title([2. 中期总结（本页由学生总结填写，请指导教师批阅）])
  blockrow([2.1 已完成的毕业设计（论文）内容、阶段性结果等进行总结（已完成的主体内容、结论、成果、成文章节等，不少于 500 字）],slots.body,89pt)
  blockrow([2.2 目前面临的主要问题及进一步解决问题的工作方案（写清具体问题和方案）],take("problems"),94pt)
  blockrow([2.3 后期毕业设计（论文）工作安排及成品按时完成的可能性（提出明确可行的时间表）],take("next-work"),94pt)
  blockrow([2.4 其他情况说明及学生签字],{
    take("other")
    if named {v(38pt);align(right,[学生签字：　　　　 日期　　年　月　日])}
  },0pt)
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true)
    title([参考文献])
    blockrow([],render-bib(slots.bibliography),0pt)
  }
  if named {
    pagebreak(weak:true)
    title([3. 中期检查评语和结论（本页由指导教师、学院（部）总结填写）])
    blockrow([3.1 指导教师（对学生态度、作风、进度、成果等进行总结评分及评判）],{
      table(columns:(31pt,1fr,40pt,42pt,62pt),stroke:stroke,align:center+horizon,inset:5pt,
        table.header([序号],[学生评价指标],[指标分值],[评判得分],[备注]),
        [1],[思想态度],[10],[],[],
        [2],[考勤状况],[10],[],[],
        [3],[主动寻求交流指导],[10],[],[],
        [4],[前期工作],[20],[],[],
        [5],[中期工作],[30],[],[],
        [6],[中期检查面临问题及解决方案],[10],[],[],
        [7],[后期解决问题的可行性安排],[10],[],[],
        [8],[（总评得分）],[（100）],[],[])
      v(12pt)
      [指导教师评语（总结已取得成绩和出现问题，指出处理意见，不少于 50 字）]
      if take("advisor-comment")==[] {v(57pt)}else{take("advisor-comment")}
      align(right,[指导教师签字：　　　　日期　　年　月　日])
    },0pt)
    blockrow([3.2 检查组评价意见],{
      table(columns:(36pt,52pt,1fr,57pt),stroke:stroke,align:center+horizon,inset:5pt,
        table.header([总评指标],[总评结果（打钩√）],[客观情况及建议可行措施],[采取措施（打钩√备注）]),
        [优],[],[推荐参加优秀毕业设计（论文）评选],[],
        [良],[],[按既有进度如期完成毕业设计（论文）工作],[],
        [中],[],[存在局部问题，按解决方案抓紧完成],[],
        [及格],[],[较严重，按低级别预警推进，师生每周会面并参加预答辩],[],
        [不及格],[],[按高级别预警督促，师生每周会面，到指定场所开展、考勤并参加预答辩],[],
        [],[],[终止毕业设计（论文）资格],[],[],[],[其他建议：],[])
      take("group-opinion")
      v(7pt);align(right,[检查组组长签字：　　　　日期　　年　月　日])
    },0pt)
    blockrow([3.3 学院（部）汇总],[
      （1）按规定的流程、时间，组织完成毕业设计（论文）中期检查工作；#linebreak()
      （2）按专业编排，将检查组人员组成、检查结果汇总，并向本科生院备案；#linebreak()
      （3）总评为及格、不及格的学生，通知学生、指导教师和学生家长，采取预警措施并督促完成工作。
    ],0pt)
  }
}

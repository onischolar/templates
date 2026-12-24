#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(it=>it.name)}
  let kind=g("degree_kind",d:"学术学位硕士")
  let doctor=kind=="博士"
  let professional=kind=="专业学位硕士"
  let middle=g("report_stage",d:"开题")=="中期"
  let phase=if middle{"中期"}else{"开题"}
  let degree=if doctor{"博士生"}else{kind}
  let doc-title=degree+"学位论文"+phase+"报告"
  let idx=if doctor{1}else if professional{3}else{2}
  let serif=(..zh-serif,..latin-serif)
  let pg=(paper:"a4",margin:(x:89.9pt,y:72pt),numbering:none,header:none,footer:none)
  set document(title:meta.title,author:authors)
  set page(..pg)
  set text(font:serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:2em,leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:zh-sans,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show heading: it=>block(sticky:true,above:9pt,below:8pt,it)
  let checkbox(chosen,t)=[#{if t==chosen{"☑"}else{"□"}}#t]
  let paired-label(label,value)=(label,block(above:0pt,below:0pt,width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),value))
  let major-title=if professional{[专业/领域：]}else if doctor and not middle{[学科领域：]}else{[学科专业：]}
  if not blind{
    page(..pg,header:if doctor and middle{line(length:100%,stroke:.75pt)}else{none},{
      set par(first-line-indent:0pt,justify:false)
      [附件#numbering("一",idx+if middle{3}else{0})：]
      v(if middle{64pt}else if professional or doctor{50pt}else{75pt})
      align(center,text([上海海事大学],font:zh-sans,size:26pt,weight:"bold",fill:if doctor{rgb("#c00000")}else{rgb("#1d41d5")}))
      v(if doctor{48pt}else{31pt})
      align(center,text(doc-title,font:zh-sans,size:22pt,weight:"bold"))
      v(if professional{79pt}else{87pt})
      pad(left:47pt,right:34pt,grid(columns:(108pt,1fr),align:(right+top,left+top),column-gutter:1pt,
        inset:(bottom:17pt),
        ..paired-label([论文题目：],text(meta.title,size:16pt)),
        ..paired-label([姓　　名：],authors.join("、")),
        ..paired-label([学　　号：],g("student_id")),
        ..paired-label(major-title,g("major")),
        ..if professional or doctor{(
          [培养类型：],
          text(if doctor{[ #checkbox(g("training"),"统招生")　#checkbox(g("training"),"硕博连读")]}else{[ #checkbox(g("training"),"全日制")　#checkbox(g("training"),"非全日制")]},size:12pt)
        )}else{()},
        ..paired-label([指导教师：],g("advisor")),
        ..if professional{paired-label([实践导师：],g("practice_advisor"))}else{()},
        ..paired-label([入学日期：],g("enrol_date")),..paired-label([报告日期：],g("report_date")),
        ..paired-label([报告地点：],g("report_place"))
      ))
      v(1fr)
      align(center,text([研究生院制表],size:12pt))
    })
  }
  let outline=if middle{
    ("开题时拟定的研究方案、进度计划及调整","课题研究进展、阶段性成果和创新点","后续工作、可能的困难与保障措施","发表、录用与投稿的论文情况","参考文献（不占字数）")
  }else{
    ("课程学习、参加科研和学术活动等情况","选题背景、目的和意义","国内外研究现状及发展动态","主要研究内容、目标和关键问题","研究方法、技术路线、试验手段与关键技术","年度研究计划与预期成果","研究基础和已有成果","研究条件与可能的困难、问题及对策","参考文献（不占字数）")
  }
  let titlebox(x)=align(center,text(x,font:zh-sans,size:16pt,weight:"bold"))
  if not blind{
    titlebox([说　明]);v(11pt)
    [#doc-title 是研究生培养和学位论文工作的环节。]
    block[一、报告内容]
    if middle{[重点说明论文完成情况、阶段成果、方案调整、后续思路、进度和存在的问题。]}
    else{[重点说明专业学习、论文选题、研究方法、技术路线、研究基础、预期成果与创新。]}
    if professional{[专业学位应说明实践（实验）、联合培养及相应专业标准。]}
    block[二、报告撰写]
    let wordcount=if doctor{if middle{"15000"}else{"12000"}}else{if middle{"8000"}else{"6000"}}
    [正文不少于 #wordcount 字。正文及参考文献撰写按学校学位论文格式规范。]
    if not middle or doctor{
      let refs=if doctor{if middle{"80"}else{"50"}}else{"20"}
      [参考文献不少于 #refs 篇。]
      if professional{[外文资料不少于五分之二。]}
      else{[外文资料不少于二分之一；近五年文献不少于三分之一。学术学位硕士开题的马克思主义理论学科，外文不少于四分之一。]}
    }
    block[三、报告保存]
    [依据答辩专家意见修改，经导师审核签字后，以 PDF 上传研究生信息管理系统。]
    if professional{
      block[四、学位论文类别]
      [法律硕士、工程管理、工程硕士、工商管理、应用统计、翻译硕士、会计按各专业类型选择适用的学位论文类别。]
    }
    pagebreak(weak:true)
  }
  titlebox([学位论文#(phase)报告正文])
  if not blind{
    block[撰写大纲：]
    if middle and professional{enum(start:0,[校内外实习实践工作总结。])}
    enum(spacing:3pt,..outline.map(x=>[ #x ]))
    v(14pt)
  }
  slots.body
  if slots.bibliography not in (none,[]){heading(numbering:none)[参考文献];render-bib(slots.bibliography)}
  if "appendix" in slots{pagebreak(weak:true);slots.appendix}
  if not blind{
    pagebreak(weak:true)
    titlebox([上海海事大学#doc-title]);titlebox([评审意见表]);v(10pt)
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
    let tab(..cells)=table(columns:(44pt,1fr,56pt,1fr,58pt,1fr),stroke:.55pt,inset:5pt,align:left+horizon,..cells.pos())
    if professional{
      tab([学号],g("student_id"),[学生姓名],authors.join("、"),[专业/领域],g("major"),
        [论文类别],g("thesis_type"),[联系电话],g("phone"),[电子邮箱],g("email"))
    }else{
      tab([学号],g("student_id"),[学生姓名],authors.join("、"),[联系电话],g("phone"),
        [邮箱],g("email"),[导师],g("advisor"),[导师电话],g("advisor_phone"))
    }
    align(center,[#checkbox(g("round"),"第一次"+phase)　　　#checkbox(g("round"),"第二次"+phase)])
    if professional{
      align(center,[实践导师信息])
      tab([姓名],g("practice_advisor"),[性别],g("practice_gender"),[职称/职务],g("practice_rank"),
        [专业],g("practice_major"),[所在单位],g("practice_unit"),[电话],g("practice_phone"),
        [通讯地址],table.cell(colspan:2,g("practice_address")),[邮箱],table.cell(colspan:2,g("practice_email")))
    }
    let comment(title,k,result,key)=block(width:100%,breakable:true,stroke:.55pt,inset:7pt,{
      block(sticky:true,title)
      [考核成绩：#checkbox(g(result),"通过")，#checkbox(g(result),"不通过")]
      v(6pt)
      s(k)
      if s(k)==[]{v(83pt)}
      align(right,[#key：　　　　　　　　#linebreak()年　　月　　日])
    })
    comment(if professional{[校内导师考核意见]}else{[导师考核意见]},"advisor-opinion","advisor_result",[导师签字])
    if professional{comment([实践导师考核意见],"practice-opinion","practice_result",[导师签字])}
    pagebreak(weak:true)
    let people=g("panel").split("\n").filter(x=>x!="").map(x=>x.replace("；",";").split(";"))
    table(columns:(45pt,1fr,1fr,1fr,60pt,60pt),rows:29pt,stroke:.55pt,inset:4pt,align:center+horizon,
      table.header([], [姓名],[职称],[学科专业],[是否博导],[签字]),
      ..range(calc.max(4,people.len())).map(i=>{
        let p=people.at(i,default:())
        (if i==0{[组长]}else{[成员]},p.at(0,default:[]),p.at(1,default:[]),p.at(2,default:[]),p.at(3,default:[]),[])
      }).flatten())
    if not middle{
      [选题是否属于本学科领域（含交叉学科）：#checkbox(g("field"),"是")　#checkbox(g("field"),"不是")]
      if professional{[选题是否符合专业学位论文要求：#checkbox(g("professional_eligibility"),"是")　#checkbox(g("professional_eligibility"),"不是")]}
      if doctor{[选题与学科专业方向的契合度：#checkbox(g("discipline_fit"),"符合")　#checkbox(g("discipline_fit"),"不符合")]}
    }
    comment([专家组评审意见],"panel-opinion","panel_result",[组长签字])
  }
}

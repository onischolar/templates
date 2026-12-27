#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let final=false
  let blind=meta.is_blind
  let evidence=final and meta.at("output",default:"report")=="evidence"
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let g(k)=meta.at(k,default:"")
  let safe(k)=if blind{""}else{g(k)}
  let font=(..latin-serif,..zh-serif)
  let pg=(paper:"a4",margin:(x:25.4mm,y:25.4mm),header:none,footer:none,numbering:none)
  let next()=pagebreak(weak:true)
  let fmt(c,n:12pt,b:false)=text(c,font:font,size:n,weight:if b{"bold"}else{"regular"})
  let ctr(c,n:16pt)=align(center,fmt(c,n:n,b:true))
  let field(c)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),c)
  let txt(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt);c})
  let lim(unused,k)=if k in slots{slots.at(k)}else{v(10mm)}
  let rows(v)=v.split("\n").filter(x=>x!="").map(x=>x.replace("；",";").split(";"))
  let marker(a,b)=[#if a==b{[☑]}else{[□]} #b]
  let sub(c)=block(width:100%,sticky:true,above:9pt,below:7pt,txt(fmt(c,n:14pt,b:true)))
  let frame(c)=block(width:100%,inset:6pt,stroke:.55pt,c)
  let form(fs)=table(columns:(34mm,1fr),stroke:.6pt,inset:5pt,..fs.map(((l,c))=>(txt(l),txt(c))).flatten())
  let members()={
    let input=rows(safe("members"))
    let given=input.map(x=>x.first())
    let extra=names.filter(x=>x not in given and (final or x!=names.first(default:"")))
    let people=input+extra.map(x=>(x,))
    table(columns:(11mm,1fr,1fr,1.3fr,1.3fr,1.35fr),stroke:.6pt,inset:4pt,
      table.header([序号],[姓名],[学号],[专业班级],[所在学院],[项目分工]),
      ..range(calc.max(5,people.len())).map(i=>{
        let person=people.at(i,default:())
        (str(i+1),..range(5).map(n=>person.at(n,default:"")))
      }).flatten())
  }
  let sign(l)=align(right,txt([#l #h(28mm) 年　月　日]))
  let level=if final{("国家级","省级","校级")}else{("省级","校级")}
  let kinds=("创新训练","创业训练","创业实践")
  let leader=names.first(default:"")
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  set document(title:meta.title,author:names)
  set text(font:font,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5pt,spacing:5pt)
  if not blind{
    page(..pg,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      if not evidence{fmt(if final{[附件 5]}else{[附件 2-1]})}
      v(14mm)
      if evidence{
        ctr([大学生创新创业训练计划项目],n:22pt);v(12pt);ctr([研究成果],n:26pt);v(8pt)
        align(center,level.map(x=>marker(g("level"),x)).join(h(8pt)))
      }else{ctr(if final{[大学生创新创业训练项目结题报告书]}else{[大学生创新训练计划项目申请书]},n:22pt)}
      v(14mm)
      let project=([项目名称：],meta.title)
      let info=if final{
        (project,([项目编号：],g("project_id")),([项目负责人：],leader),
         ..if evidence{(([项目组成员：],names.slice(calc.min(names.len(),1)).join("、")),)}else{()},
         ([专业班级：],g("class_name")),([所在学院：],g("college")),([起止年月：],g("started_and_ended")),
         ([电　话：],g("phone")),([E-mail：],g("email")),([填表日期：],g("form_date")))
      }else{
        (([项目编号：],[]),project,([项目负责人：],leader),([联系电话：],g("phone")),([所在学院：],g("college")),
         ([学　号：],g("student_id")),([专业班级：],g("class_name")),([指导教师：],g("mentor")),
         ([E-mail：],g("email")),([申请日期：],g("apply_date")),([起止年月：],g("started_and_ended")))
      }
      align(center,grid(columns:(37mm,90mm),row-gutter:7pt,
        ..info.map(((k,x))=>(fmt(k,n:14pt),field(fmt(x,n:14pt)))).flatten()))
      v(1fr);ctr(if evidence{[湖南科技大学创新创业学院制]}else{[湖南科技大学]});v(5mm)
    })
  }
  if evidence{
    set page(..pg)
    if not blind{
      ctr([填 写 说 明]);v(10pt)
      enum([只填写立项后取得的项目相关成果。],
        [据实填写有效成果，并附相应扫描件、截图或证明。],
        [有该类别成果才填写对应栏目，没有时省略。],
        [成果附件作为单独 PDF 提交学院审核。])
      next()
    }
    for (k,t) in (("papers",[论文成果]),("intellectual-property",[知识产权]),("awards",[竞赛获奖]),
      ("media",[媒体报道]),("transfer",[成果转化]),("commercial",[商业经营]),("funding",[基金支持])){
      if not blind and k in slots{ctr(t);v(8pt);slots.at(k);next()}
    }
    slots.body
    if slots.bibliography not in (none,[]){sub([参考文献]);render-bib(slots.bibliography)}
    if "appendix" in slots{slots.appendix}
    return
  }
  if not final and not blind{
    page(..pg,{
      ctr([填 写 说 明]);v(14pt)
      enum([各项内容如实填写，表达明确、简明。],
        [申请人可以是个人或团队，首页只填负责人，项目编号留空。],
        [A4纸左侧装订，可加页但不得改变表内格式及必填内容。],
        [经负责人所在学院审核、初评并签署意见后，按学校要求报送。])
    })
  }
  set page(..pg)
  sub([一、基本情况])
  form(if final{
    (([项目名称],meta.title),([项目类型],kinds.map(x=>marker(g("project_type"),x)).join(h(6pt))),
      ([成果形式],g("outcome")),([立项时间],g("start_date")),([完成时间],g("end_date")),([验收时间],g("review_date")))
  }else{
    (([项目名称],meta.title),([项目级别],level.map(x=>marker(g("level"),x)).join(h(6pt))),
      ([项目类型],kinds.map(x=>marker(g("project_type"),x)).join(h(6pt))),
      ([所属学科],grid(columns:(1fr,1fr),[学科一级门类 #g("discipline_i")],[学科二级类 #g("discipline_ii")])),
      ([申请金额及起止年月],[#g("amount") 元　#g("started_and_ended")]),
      ..if not blind{(([负责人姓名及简况],[#leader　性别：#g("gender")　民族：#g("nationality")　出生年月：#g("birth")]),
        ([学号及联系电话],[#g("student_id")　宅：#g("home_phone")　手机：#g("phone")]),
        ([指导教师及电话],[#g("mentor")　#g("mentor_phone")]))}else{()},
      ([项目简介],{if "abstract" in slots{slots.abstract};if "abstract-en" in slots{slots.at("abstract-en")}}),
      ..if not blind{(([负责人曾参与科研的情况],lim(none,"student-research")),
        ([指导教师承担科研课题情况],lim(none,"mentor-research")),([指导教师对本项目的支持情况],lim(none,"mentor-support")))}else{()})
  })
  if not blind{sub(if final{[项目主要研究人员]}else{[项目组主要成员]});members()}
  if final{
    sub([二、项目执行情况简介]);frame({
      if "execution" in slots{slots.execution}
      if "abstract" in slots{slots.abstract}
      if "abstract-en" in slots{slots.at("abstract-en")}
    })
    sub([三、研究总结报告]);frame({if "summary" in slots{slots.summary};slots.body})
    sub([四、经费使用情况]);frame({
      let a=g("budget_totals").replace("；",";").split(";")
      txt([经费合计 #a.at(0,default:"") 元，其中，学校配套 #a.at(1,default:"") 元，学院配套 #a.at(2,default:"") 元，其他 #a.at(3,default:"") 元。])
      txt([经费支出情况：]);lim(none,"spending")
    })
  }else{
    sub([二、立项依据])
    for (k,t) in (("purpose",[（一）研究目的]),("research-content",[（二）研究内容]),
      ("current-state",[（三）国内外研究现状和发展动态]),("innovation",[（四）创新点与项目特色]),
      ("roadmap",[（五）技术路线、拟解决的问题及预期成果]),("schedule",[（六）项目研究进度安排]),
      ("conditions",[（七）已有基础])){
      sub(t)
      if k=="research-content"{frame({if k in slots{slots.at(k)};slots.body})}else if k in slots{frame(slots.at(k))}
    }
    sub([三、经费预算]);let b=g("budget")
    table(columns:(1.5fr,1fr,1.3fr,.8fr,.8fr),stroke:.6pt,inset:4pt,
      table.header([开支科目],[预算经费（元）],[主要用途],[前半阶段],[后半阶段]),
      ..if b!=""{rows(b).map(x=>range(5).map(i=>x.at(i,default:""))).flatten()}
      else{("预算经费总额","1. 业务费","（1）计算、分析、测试费","（2）能源动力费","（3）会议、差旅费",
        "（4）文献检索费","（5）论文出版费","2. 仪器设备购置费","3. 实验装置试制费","4. 材料费","学校批准经费").map(x=>(x,[],[],[],[])).flatten()})
  }
  if slots.bibliography not in (none,[]){sub([参考文献]);render-bib(slots.bibliography)}
  if "appendix" in slots{sub([附页]);slots.appendix}
  if not blind{
    if "acknowledgements" in slots{slots.acknowledgements}
    if not final{let x=("mentor-opinion","college-opinion","experts-opinion")
      for (i,k) in x.enumerate(){sub(([四、指导教师意见],[五、院系专家组意见],[六、学校专家组意见]).at(i));frame(lim(none,k))}
    }else{sub([五、学院评审意见]);frame({lim(none,"college-opinion");sign([专家组组长（签章）：])})}
    sub(if final{[六、学校创新创业训练计划领导小组审核意见]}else{[七、大学生创新创业训练计划领导小组审批意见]})
    frame({lim(none,"approval");sign([负责人（签章）：])})
  }
}

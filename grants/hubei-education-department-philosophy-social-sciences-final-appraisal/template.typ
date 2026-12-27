#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:10.5pt)
  let blind=meta.is_blind
  let g(k)={let v=meta.at(k,default:"");if v==none {""} else {v}}
  let p(k)=if blind {""} else {g(k)}
  let a=if blind {()} else {meta.authors}
  let boss=a.at(0,default:(:))
  let team=a.slice(calc.min(1,a.len()))
  let name(a)=a.at("name",default:"")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let unit=if p("unit")=="" {aff(boss)} else {p("unit")}
  let cols(s)=s.replace("｜","|").split("|")
  let ln(s)=s.split("\n").filter(x=>x!="").map(cols)
  let at(a,n)=a.at(n,default:"")
  let br()=pagebreak(weak:true)
  let td(n,x)=table.cell(colspan:n,x)
  let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let ck(k,v)=if k==v {[☑]} else {[□]}
  let hd(x,size:14pt)=block(above:0pt,below:5pt,sticky:true,text(font:zh-sans,size:size,x))
  let sg(t,x:122pt)=pad(left:x,text(size:12pt,t))
  let vt(s)={set par(leading:1pt,spacing:1pt);for (i,c) in s.clusters().enumerate(){if i>0 {linebreak()};text(c)}}
  let w(s,width)=context {
    for m in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=m.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width <= width {text(t)} else {
        let o="";for c in t.clusters() {if o!="" and measure(text(o+c)).width>width {text(o);linebreak();o=c}else{o+=c}};text(o)
      }
    }
  }
  set document(title:meta.title,author:a.map(name))
  set page(paper:"a4",margin:(left:90pt,right:84pt,top:78pt,bottom:78pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:9pt,spacing:9pt)
  let cv(f)={
    v(130pt*f);align(center,text(font:zh-sans,size:24pt)[湖北省教育厅哲学社会科学研究项目]);v(64pt*f)
    align(center,text(font:zh-sans,size:22pt)[鉴定结项审批书]);v(36pt*f)
    align(center,text(size:14pt)[（2022 版）]);v(37pt*f)
    pad(left:54pt,right:15pt,{
      set text(font:zh-serif,size:14pt)
      for (l,s) in (([项 目 编 号],p("number")),([项 目 名 称],meta.title),([项 目 类 别],g("category")),([项目负责人],name(boss)),([所在单位（盖章）],unit),([填 表 日 期],p("date"))) {
        grid(columns:(122pt,1fr),align:left+bottom,l,block(width:100%,above:0pt,below:0pt,inset:(bottom:3pt),stroke:(bottom:.45pt),if s=="" {box(height:12pt)} else {w(s,219pt)}))
        v(30pt*f)
      }
    })
    v(31pt*f);align(center,text(size:14pt)[湖北省教育厅　制])
  }
  context {
    let fit(l:0.0,h:1.0,n:10)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:421pt,cv(f))).height < 681pt {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br()
  v(95pt);align(center,text(font:zh-sans,size:18pt)[填　表　说　明]);v(47pt)
  {
    set text(size:14pt);set par(leading:17pt,spacing:17pt,first-line-indent:2em)
    [一、按照表内栏目和有关规定认真如实填写，所填栏目不够用时可加附页。]
    parbreak();[二、主题词需填写反映成果内容的 3–5 个关键词。]
    parbreak();[三、无内容填写的栏目可空白。选择性栏目请在选择项上打钩。]
  }
  br();hd([一、基本数据表],size:16pt)
  let pf=cols(p("profile"));let tm=cols(g("timeline"));let pub=cols(g("publication"));let sh=g("appraisal")
  let q=(24pt,53pt,63pt,63pt,61pt,59pt,45pt,53pt)
  {
    set text(font:zh-sans,size:9pt)
    table(columns:q,align:center+horizon,inset:4pt,stroke:.55pt,
      td(2,hc(22pt,[项目名称])),td(6,w(meta.title,335pt)),
      td(2,hc(22pt,[主 题 词])),td(6,w(g("topics"),335pt)),
      td(2,hc(22pt,[原计划成果形式])),td(2,w(g("proposed"),117pt)),td(2,[现成果形式]),td(2,w(g("current"),89pt)),
      td(2,hc(22pt,[原计划完成时间])),w(at(tm,0),55pt),[定稿时间],w(at(tm,1),53pt),[鉴定时间],td(2,w(at(tm,2),89pt)),
      td(2,hc(22pt,[成 果 字 数])),w(at(pub,0),55pt),[报送成果套数],w(at(pub,1),53pt),[是否需要出版],td(2,w(at(pub,2),89pt)),
      td(2,hc(22pt,[（计划）出版时间、单位])),td(2,w(at(pub,3),117pt)),td(2,[未能出版原因]),td(2,w(at(pub,4),89pt)),
      td(2,hc(22pt,[获 奖 情 况])),td(2,w(at(pub,5),117pt)),td(2,[转摘、引用情况]),td(2,w(at(pub,6),89pt)),
      td(2,hc(22pt,[结 项 种 类])),td(6,[#ck(sh,"normal") A．正常　#ck(sh,"early") B．提前　#ck(sh,"later") C．延期　#ck(sh,"exempt") D．免于鉴定　#ck(sh,"withdraw") E．申请撤销或中止]),
      td(8,hc(25pt,[项目负责人及主要参加人员简况])),
      table.cell(rowspan:5,vt("负责人")),hc(23pt,[姓 名]),w(name(boss),55pt),[性别],w(at(pf,0),53pt),[民族],w(at(pf,1),37pt),[出生日期#linebreak()#w(at(pf,2),45pt)],
      hc(23pt,[身份证号]),td(6,w(at(pf,3),336pt)),
      hc(23pt,[所在单位]),td(2,w(unit,117pt)),[职务],w(at(pf,4),51pt),[专业职称],w(at(pf,5),45pt),
      hc(23pt,[研究专长]),w(at(pf,6),55pt),[学历],w(at(pf,7),53pt),[学位],w(at(pf,8),37pt),[联系电话#linebreak()#w(at(pf,9),45pt)],
      hc(23pt,[通信地址]),td(4,w(at(pf,10),238pt)),[邮政编码],w(at(pf,11),45pt))
    let et=ln(p("team"))
    let n=if team.len()==0 {5} else {team.len()}
    table(columns:(24pt,43pt,62pt,143pt,53pt,96pt),align:center+horizon,inset:4pt,stroke:.55pt,
      table.header(repeat:true,table.cell(inset:(x:0pt,y:3pt),[主要#linebreak()参加人]),hc(20pt,[排序]),[姓　名],[单　位],[职　称],[承担任务]),
      ..range(n).map(i=>{
        let o=team.at(i,default:(:));let e=et.at(i,default:())
        ([],hc(20pt,if i < team.len() {str(i+1)} else {[]}),w(name(o),54pt),w(aff(o),135pt),w(at(e,0),45pt),w(at(e,1),88pt))
      }).flatten())
  }
  let bx(h,c,tail:[])=block(width:100%,above:0pt,below:0pt,stroke:.55pt,inset:6pt,breakable:true,context {
    let mh=measure(block(width:409pt,c)).height;c
    if mh < h {v(h - mh)}
    tail
  })
  br();hd([二、项目完成总体情况])
  let contents={
    [预期计划执行情况；成果内容以及研究方法的突出特色、主要建树及创新；学术价值和应用价值；不足和问题；尚需深入研究的问题。]
    parbreak();slots.at("body",default:[]);if slots.at("bibliography",default:none) not in (none,[],[ ]) {render-bib(slots.bibliography)}
  }
  bx(340pt,contents,tail:if blind {[]} else {block(breakable:false,{sg([项目负责人签字：],x:194pt);v(18pt);sg([年　月　日],x:219pt)})})
  v(27pt)
  let l=ln(p("works"))
  block(breakable:l.len()>0,{
    hd([三、项目成果一览表])
    set text(size:9pt)
    table(columns:(34pt,49pt,66pt,123pt,149pt),inset:4pt,stroke:.55pt,align:center+horizon,
      table.header(repeat:true,hc(25pt,[序号]),[作　者],[成果形式],[出版或发表题目],[出版或发表单位及时间]),
      ..range(calc.max(l.len(),5)).map(i=>{
        let r=l.at(i,default:())
        (hc(22pt,str(i+1)),w(at(r,0),41pt),w(at(r,1),58pt),w(at(r,2),115pt),w(at(r,3),141pt))
      }).flatten())
  })
  br();v(28pt);hd([四、主要成果简介])
  bx(350pt,{
    [提示：];parbreak()
    [1、“主要成果简介”是结项的必需材料，供项目成果的介绍、宣传、推广、转化使用。];parbreak()
    [2、主要内容应包括：研究成果的框架和基本内容；研究内容的前沿性和创新性；研究方法；学术价值、应用价值或社会影响等。（著作类成果限 3000 字，论文类成果限 1500 字）];parbreak()
    slots.at("principal_outcome",default:[])
  })
  v(35pt);hd([五、其他重要成果摘要])
  bx(195pt,{
    [提示：];parbreak()
    [1.“其他重要成果摘要”是结项的可选材料，供项目成果的介绍、宣传、推广、转化使用。];parbreak()
    [2、主要内容应包括：研究内容的前沿性和创新性，学术价值、应用价值或社会影响等。（著作类成果限 3000 字，论文类成果限 1500 字）];parbreak()
    slots.at("other_outcome",default:[])
  })
  if not blind {
    br();hd([六、经费决算表])
    let fy=cols(p("finance"));let fe=ln(p("expenses"))
    let ay=ln(p("annuals"))
    pad(left:-5pt,table(columns:(53pt,64pt,52pt,52pt,52pt,52pt,52pt,52pt),stroke:.55pt,inset:4pt,align:center+horizon,
      hc(51pt,[批准经费]),w(at(fy,0),56pt),[实拨经费],w(at(fy,1),44pt),[实际使用经费],w(at(fy,2),44pt),[节余],w(at(fy,3),44pt),
      ..range(calc.max(1,int(calc.ceil(ay.len()/5)))).map(i=>{
        (table.cell(colspan:2,rowspan:2,[年度支出]),hc(25pt,[年度]),..range(5).map(j=>w(at(ay.at(i*5+j,default:()),0),44pt)),
         hc(25pt,[金额#linebreak()（万元）]),..range(5).map(j=>w(at(ay.at(i*5+j,default:()),1),44pt)))
      }).flatten()))
    pad(left:-5pt,table(columns:(29pt,88pt,76pt,236pt),stroke:.55pt,inset:4pt,align:center+horizon,
      td(2,hc(26pt,[类　别])),[金　额],[主要支出内容说明],
      ..("图书资料费","数据采集费","差旅费","设备费","会议费","咨询费","劳务费","印刷费","其他").enumerate().map(((i,n))=>{
        let e=fe.at(i,default:())
        (if i==0 {table.cell(rowspan:9,vt("直接费用"))} else {none},hc(25pt,text(n)),w(at(e,0),64pt),w(at(e,1),228pt)).filter(i=>i!=none)
      }).flatten(),
      td(2,hc(25pt,[间接费用])),w(at(fe.at(9,default:()),0),64pt),w(at(fe.at(9,default:()),1),213pt),
      td(2,hc(25pt,[合计])),w(at(fe.at(10,default:()),0),64pt),w(at(fe.at(10,default:()),1),228pt)))
    v(12pt);bx(92pt,{[项目经费支出需要特别说明的事项：];parbreak();slots.at("finance_explanation",default:[])})
    br();hd([七．声明和授权])
    let au=g("authorization")
    table(columns:(26pt,395pt),inset:8pt,stroke:.55pt,align:left+horizon,
      vt("声明"),{
        text(size:15pt)[本人提交的所有研究成果不存在署名及知识产权方面的争议。#linebreak()特此声明。]
        v(40pt);sg([项目责任人或首席专家（签章）：],x:60pt);v(16pt);align(right,[年　月　日]);v(20pt)
      },
      vt("授权书"),{
        set text(size:12pt);set par(leading:12pt,spacing:12pt,first-line-indent:2em)
        [兹授权湖北省教育厅对通过鉴定的本项目研究成果享有下述权利：]
        parbreak();[1、授权湖北省教育厅将通过鉴定的项目最终成果在指定的出版社出版，并在出版前按鉴定专家意见和出版社要求，对最终成果进行修改，但声明保留作者的署名权及获得相应稿酬的权利。]
        parbreak();[2、授权湖北省教育厅将本《鉴定结项审批书》中的《最终成果简介》在“湖北高校思政网”刊载，或结集出版。在不改变原意的前提下，可以根据需要进行删改，也可以请作者本人配合修改。]
        parbreak();[3、授权湖北省教育厅在“湖北高校思政网”使用本项目的成果电子版。]
        parbreak();[（#ck(au,"agree")同意；#ck(au,"decline")不同意。在相应方框打“√”，不注明视为同意）]
        v(53pt);sg([授权人（项目责任人或首席专家）（签章）：],x:68pt);v(20pt);align(right,[年　月　日]);v(18pt)
      })
    br();hd([八、审核意见])
    table(columns:(28pt,393pt),inset:4pt,stroke:.55pt,align:left+horizon,
      vt("学校财务部门审核意见"),{[（自筹经费项目无需填写此项）];v(151pt);sg([财务部门负责人（签章）　　财务部门盖章],x:37pt);v(12pt);align(right,[年　月　日]);v(8pt)},
      vt("学校科研部门审核意见"),{v(171pt);sg([科研管理部门负责人（签章）　　 科研管理部门公章],x:26pt);v(12pt);align(right,[年　月　日]);v(8pt)},
      vt("省教育厅审核意见"),{v(165pt);sg([审核人（签章）：　　　　年　月　日],x:87pt);v(8pt)})
  }
}

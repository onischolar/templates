#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:10.5pt)
  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let public(k)=slots.at(k,default:[])
  let pvt(k)=if blind {""} else {get(k)}
  let people=if blind {()} else {meta.authors}
  let lead=people.at(0,default:(:))
  let split(s)=s.replace("｜","|").split("|")
  let rows(k)=get(k).split("\n").filter(l=>l!="").map(split)
  let a(r,i)=r.at(i,default:"")
  let edge=.5pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  set text(font:zh-sans,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,justify:false)
  let br()=pagebreak(weak:true)
  let wrap(s,ww)=context {
    let safe=calc.max(8pt,ww - 3pt)
    for m in s.matches(regex("[!-~]+|[^!-~]+")) {
      let value=m.text
      if value.match(regex("^[!-~]+$"))==none or measure(text(value)).width<=safe {text(value)}
      else {
        let part=""
        for c in value.clusters() {
          if part!="" and measure(text(part+c)).width > safe {text(part);linebreak();part=c} else {part+=c}
        }
        text(part)
      }
    }
  }
  let centerline(t,s:12pt,b:false)=block(width:100%,above:0pt,below:0pt,align(center,text(size:s,weight:if b {"bold"} else {"regular"},t)))
  let hd(t,s:12pt)=block(sticky:true,above:0pt,below:8pt,text(size:s,weight:"bold",t))
  let tick(on)=box(width:8pt,height:8pt,baseline:-.5pt,stroke:.55pt,if on {
    place(line(start:(.85pt,3.9pt),end:(3pt,6pt),stroke:.8pt));place(line(start:(3pt,6pt),end:(6.9pt,1.2pt),stroke:.8pt))
  })
  let choose(value,options)={
    for (k,l) in options {tick(value==k);h(2pt);l;h(9pt)}
  }
  let labelrow(k,val)=grid(columns:(115.75pt,310.35pt),align:(left+horizon,left+horizon),k,
    block(width:100%,above:0pt,below:0pt,stroke:(bottom:.45pt),val))
  let leadinfo=split(pvt("lead_info"));let advisor=split(pvt("advisor"))
  let cover(f)={
    v(8pt);[项目编号：#(if pvt("project_code")=="" {box(width:32.9pt,height:10pt,place(bottom+left,dx:.05pt,dy:4.6pt,line(length:32.9pt,stroke:.5pt)))} else {underline(pvt("project_code"))})]
    v(83pt*f);centerline([教育学部学生科研基金项目],s:22pt)
    v(24pt*f);centerline([结项报告],s:22pt)
    v(121pt*f)
    set text(size:14pt)
    for (k,vv) in (
      ([项　目　名　称],wrap(meta.title,303pt)),
      ([项　目　类　型],choose(get("type"),(("open",[自由申报]),("bid",[招标])))),
      ([项　目　组　别],choose(get("group"),(("master",[硕士生组]),("doctor",[博士生组]),("bid",[招标组])))),
      ([项 目 负 责 人],wrap(lead.at("name",default:""),303pt)),
      ([所　在　院　所],wrap(a(leadinfo,0),303pt)),([项目负责人手机],wrap(a(leadinfo,1),303pt)),
      ([项目负责人信箱],wrap(a(leadinfo,2),303pt)),([指导教师姓名],wrap(a(advisor,0),303pt)),
      ([指导教师职称],wrap(a(advisor,1),303pt)),([指导教师单位],wrap(a(advisor,2),303pt))
    ) {labelrow(k,vv);v(13pt*f)}
    v(17pt*f);centerline([北京师范大学教育学部]);v(8pt*f);centerline([教学办公室])
  }
  context {
    let height(f)=measure(block(width:415.3pt,cover(f))).height
    let fit(lo:0.0,hi:1.0,n:9)={
      let m=(lo+hi)/2
      if n==0 {lo} else if height(m) < 694pt {fit(lo:m,hi:hi,n:n - 1)} else {fit(lo:lo,hi:m,n:n - 1)}
    }
    cover(fit())
  }
  br();v(64pt);centerline([填 表 说 明],s:16pt,b:true);v(103pt)
  {
    set text(size:14pt)
    set par(leading:32.8pt,spacing:23pt)
    for (i,p) in (
      [项目负责人按要求如实填写“教育学部学生科研基金项目结项报告”（简称“结项报告”），并提供必要的附件材料，作为项目验收和评估的主要依据。],
      [填写“结项报告”要求保证内容真实，数据准确。所有栏目必填，不得有空缺，所填栏目不够用时可加附页。],
      [封面总编号由教育学部教学办公室统一编写。],
      [“结项报告”用 A4 纸打印，一式一份，于左侧装订成册。]
    ).enumerate() {grid(columns:(36pt,1fr),[#{i+1}、],p);v(10pt)}
  }
  let frame(t,ww:426.1pt,min:0pt,hold:false)=context {
    let ht=measure(block(width:ww - 11pt,t)).height
    pad(left:-5.5pt,block(width:ww,above:0pt,below:0pt,stroke:edge,inset:5.5pt,breakable:not hold,
      {t;if ht < min - 11pt {v(min - 11pt - ht)}}))
  }
  br();hd([一、总结报告（3000～5000 字）],s:5pt)
  frame({hd([项目综述：],s:10.5pt);public("body")},ww:407.7pt,min:665.75pt)
  br()
  frame({hd([项目研究计划要点、执行情况、主要进展：],s:10.5pt);public("progress")},min:373pt)
  frame({hd([项目特色、创新点及研究取得的成果：],s:10.5pt);public("innovations")},min:301pt)
  br()
  frame({hd([成果形式（名称）及合作交流情况：],s:10.5pt);public("collaboration")},min:326pt)
  frame({
    hd([应用前景评价及必要的说明：],s:10.5pt);block(sticky:true,breakable:true,public("outlook"))
    if not blind {v(if public("outlook")==[] {225pt} else {12pt});align(right)[项目负责人签字：　　　　　年　月　日]}
  },min:350pt)
  br()
  hd([二、　经费使用情况])
  let funds=split(pvt("finance"))
  let money=if blind {()} else {rows("budget")}
  let finance-cell(t,h:23.7pt,al:center)=grid(columns:(0pt,1fr),align:al+horizon,box(height:h),t)
  let desc=([1、材料费],[2、测试化验加工/被试费],[3、差旅费],[4、出版/文献/信息传播/知识产权事务费],[5、其他],[合计])
  block(width:464.4pt,above:0pt,below:0pt,
    table(columns:(117pt,116.9pt,56.7pt,118.8pt,55pt),stroke:edge,inset:4pt,align:center+horizon,
      table.cell(colspan:5,finance-cell(text(size:12pt,weight:"bold")[项目经费支出情况（单位：元）],h:77.4pt)),
      table.cell(colspan:1,finance-cell([经费来源])),table.cell(colspan:2,[资助经费]),table.cell(colspan:2,[支出经费]),
      finance-cell([教育学部]),table.cell(colspan:2,wrap(a(funds,0),165.6pt)),table.cell(colspan:2,wrap(a(funds,1),165.8pt)),
      table.cell(colspan:5,finance-cell(text(size:12pt,weight:"bold")[经费支出预算（单位：元）])),
      table.cell(colspan:2,finance-cell([支出经费])),table.cell(colspan:2,[支出金额（元）]),[说明],
      ..desc.enumerate().map(((i,t))=>{
        let row=money.at(i,default:())
        (table.cell(colspan:2,align:left+horizon,finance-cell(t,al:left)),table.cell(colspan:2,wrap(a(row,0),167.5pt)),table.cell(align:left+horizon,wrap(a(row,1),47pt)))
      }).flatten()))
  if not blind {v(18pt);align(right)[项目负责人签字：　　　　　年　月　日]}
  let ma=rows("members")
  let mm=(40.55pt,72.85pt,63pt,62.9pt,92.15pt,85.05pt,56.7pt)
  let nr=calc.max(4,people.len(),ma.len())
  let member-table={
  hd([三、成员合作情况])
  pad(left:-5.5pt,block(width:473.2pt,above:0pt,below:0pt,
    table(columns:mm,stroke:edge,inset:4pt,align:center+horizon,
      table.header(repeat:true,table.cell(colspan:2)[成员],[学号],[专业],[实际的任务分工],[承担的任务占总任务的百分比],[本人签字]),
      ..range(nr).map(i=>{
        let pp=people.at(i,default:(:));let rr=ma.at(i,default:())
        let caption=if i==0 {[主#linebreak()持#linebreak()人]} else if i==1 {[参#linebreak()加#linebreak()人]} else {[]}
        (table.cell(breakable:false,grid(columns:(0pt,1fr),align:center+horizon,box(height:42.9pt),caption)),
         table.cell(breakable:false,wrap(pp.at("name",default:""),64.85pt)),
         wrap(if blind {""} else {a(rr,0)},55pt),wrap(if blind {""} else {a(rr,1)},54.9pt),
         wrap(a(rr,2),84.15pt),wrap(a(rr,3),77.05pt),[])
      }).flatten())))
  }
  v(20pt)
  context {
    let fits = measure(block(width:415.3pt, member-table)).height < 620pt
    block(width:100%, above:0pt, below:0pt, breakable:not fits, member-table)
  }
  br()
  hd([四、项目组对项目完成情况的自我评价])
  frame({text(size:10pt)[（项目投入情况、是否达到预期目标、解决了哪些问题、还存在哪些问题、有何建议和意见等）]
    v(10pt);public("self-evaluation")},ww:423.6pt,min:689.3pt)
  if not blind {
    br();hd([五、指导教师意见：])
    frame({
      hd([指导教师对项目的评语：],s:10.5pt);v(176pt)
      text(size:12pt,weight:"bold")[项目完成情况：□合格　□不合格]
      v(13pt);align(right)[指导教师签字：　　　　　年　月　日]
    },ww:411.2pt,min:281.3pt,hold:true)
    v(17pt);hd([六、评审专家意见：])
    let approval(t,sign,h)=pad(left:-5.5pt,block(width:426.1pt,above:0pt,below:0pt,breakable:false,
      table(columns:(31.75pt,394.35pt),stroke:edge,inset:5.5pt,align:center+horizon,
        t,grid(columns:(0pt,1fr),align:bottom+right,box(height:h),sign))))
    approval([评#linebreak()审#linebreak()专#linebreak()家#linebreak()意#linebreak()见],[评审专家 签字：　　　　　年　月　日],215.3pt)
    v(17pt);hd([七、教育学部意见：])
    approval([管#linebreak()理#linebreak()意#linebreak()见],[教学部长 签字：　　　　　年　月　日],96pt)
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}
  slots.at("appendix",default:[])
}

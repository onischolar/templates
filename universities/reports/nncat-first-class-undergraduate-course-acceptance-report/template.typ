#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let b=meta.is_blind
  let auth=if b {()}else{meta.authors}
  let lead=auth.at(0,default:(:))
  let name(x)=x.at("name",default:"")
  let g(k)={let x=meta.at(k,default:"");if x==none {""}else{str(x)}}
  let p(k)=if b {""}else{g(k)}
  let dept=lead.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let sp(x)=x.replace("｜","|").split("|")
  let list(x)=x.split(";").filter(y=>y!="").map(sp)
  let at(l,i)=l.at(i,default:"")
  let s(k)=slots.at(k,default:[])
  let safe(x,w)=context {
   let t=if x==none {""}else{str(x)}
   for m in t.matches(regex("[!-~]+|[^!-~]+")){
    let z=m.text
    if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w {text(z)}
    else {
     let a=""
     for c in z.clusters() {if a!="" and measure(text(a+c)).width>w {text(a);linebreak();a=c}else{a+=c}}
     text(a)
    }
   }
  }
  let td(n,x)=table.cell(colspan:n,x)
  let mb(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let line(w)=box(width:w,height:.55pt,baseline:-2pt,fill:black)
  let val(x,w)=if x==none or x=="" {line(w)}else{underline(safe(x,w))}
  let h1(x)=block(sticky:true,above:0pt,below:11pt,text(font:zh-sans,size:15pt,weight:"bold",x))
  let frame(x,cut:true)=block(width:100%,inset:6pt,stroke:.55pt,above:0pt,below:0pt,breakable:cut,x)
  let room(m,x)=context {let z=measure(block(width:403pt,x)).height;x;if z < m {v(m - z)}}
  let fields=sp(g("course_info"))
  set document(title:meta.title,author:auth.map(name))
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt))
  set text(font:zh-fangsong,size:14pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:12pt,spacing:12pt)
  let cover(f)={
   text(font:zh-sans,size:16pt)[附件3-5：]
   v(127pt*f)
   align(center,text(font:zh-sans,size:24pt,weight:"bold")[南昌应用技术师范学院])
   v(32pt*f)
   align(center,text(font:zh-sans,size:23pt,weight:"bold")[一流本科建设课程培育项目验收报告])
   v(36pt*f)
   align(center,text(size:20pt)[（校企合作课程）])
   v(90pt*f)
   set text(size:16pt)
   for (k,x) in (([所属学院：],dept),([课程名称：],meta.title),([课程负责人：],name(lead)),([联系电话：],p("phone")),([填表日期：],p("fill_date"))) {
    grid(columns:(116pt,1fr),align:(right,left),pad(right:8pt,k),safe(x,263pt))
    v(16pt*f)
   }
   v(30pt*f)
   align(center,text(size:18pt)[教务处制])
   v(13pt*f)
   align(center,if g("revision_date")=="" {[二○二五年十一月]}else{safe(g("revision_date"),320pt)})
  }
  context {
   let fit(l:0.0,r:1.0,n:9)={
    let q=(l+r)/2
    if n==0 {l}else if measure(block(width:415pt,cover(q))).height < 693pt {fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}
   }
   cover(fit())
  }
  pagebreak(weak:true)
  v(22pt)
  align(center,text(size:18pt,weight:"bold",font:zh-sans)[填写要求])
  v(44pt)
  {
   set text(size:14pt)
   set par(leading:47.8pt,spacing:36.2pt,first-line-indent:2em)
   for t in (
    [1.验收表的各项内容要实事求是，真实可靠。文字表达要明确、简洁。所在学院应严格审核，对所填内容的真实性负责。],
    [2.表格文本中外文名词第一次出现时，要写明全称和缩写，再次出现时可以使用缩写。],
    [3.本表栏目未涵盖的内容，需要说明的，请在说明栏中注明。],
    [4.有可能涉密和不宜大范围公开的内容不可作为验收内容填写。],
    [5.正文内容一律选用仿宋GB2312四号字体；通过调整字号、行间距，删除多余的行，缩减内容（仅填写与本项目相关的方面），将表格调整为单张双面打印。如表格篇幅不够，可另按所填表格格式附纸。],
    [6.纸质材料提交时验收报告与成果材料合并装订成册。],
   ) {par(t)}
  }
  pagebreak(weak:true)
  set page(footer:align(center,context text(font:latin-serif,size:10pt,str(counter(page).get().first()))),footer-descent:40%)
  counter(page).update(1)
  h1([一、课程基本信息])
  let mark(k,x)=if g(k)==x {[●]}else{[○]}
  let checkbox(x)=box(width:10pt,height:10pt,baseline:1pt,stroke:.5pt,align(center,text(size:8pt,if g("course_tags").replace("；",";").split(";").contains(x) {[√]}else{[]})))
  let types=((mark("course_group","通识课"),[通识课]),(mark("course_group","公共基础课"),[公共基础课]),(mark("course_group","专业课"),[专业课]))
  {
   set text(size:12pt)
   table(columns:(123pt,292pt),stroke:.55pt,align:center+horizon,inset:(x:4pt,top:0pt,bottom:5.8pt),
    mb(25pt,[课程名称]),safe(meta.title,281pt),
    mb(39pt,[课程分类]),align(left,{
      for (m,t) in types {m;t;h(10pt)}
      linebreak()
      for x in ("思想政治理论课","创新创业教育课","教师教育课","实验课"){checkbox(x);h(2pt);text(x);h(7pt)}
    }),
    mb(24pt,[课程性质]),[#mark("nature","必修")必修　#mark("nature","选修")选修],
    mb(24pt,[开课年级]),safe(at(fields,0),281pt),
    mb(24pt,[面向专业]),safe(at(fields,1),281pt),
    mb(24pt,[学　分]),safe(at(fields,2),281pt),
    mb(46pt,[学　时]),align(left,[总学时：#safe(at(fields,3),226pt)\ 企业教师授课学时：#safe(at(fields,4),192pt)\ 校内教师授课学时：#safe(at(fields,5),192pt)]),
    mb(24pt,[先修（前序）课程名称]),safe(at(fields,6),281pt),
    mb(24pt,[后续课程名称]),safe(at(fields,7),281pt),
    mb(47pt,[主要教材]),align(left,{text(size:10.5pt)[书名、书号、作者、出版社、出版时间（上传封面及版权页）];if g("textbooks")!="" {linebreak();safe(g("textbooks"),281pt)}}),
    mb(48pt,[最近两期开课时间]),align(left,{
      let terms=sp(g("periods"))
      for i in range(2) {if i>0 {linebreak()};if at(terms,i)=="" {[年　月　日—　年　月　日]}else{safe(at(terms,i),170pt)};text(size:10.5pt)[（上传教务系统截图）]}
    }),
    mb(24pt,[最近两期学生总人数]),safe(g("enrolment"),281pt),
   )
   text(size:10.5pt)[注：教务系统截图须至少包含课程编码、选课编码、开课时间、授课教师姓名等信息。]
  }
  h1([二、授课教师（教学团队）])
  let profiles=list(p("team"))
  let team=auth.enumerate().map(((i,x))=>{
   let f=profiles.at(i,default:())
   (str(i+1),name(x),at(f,1),at(f,2),at(f,3),at(f,4),at(f,5),at(f,0))
  })
  let inner=team.filter(x=>x.last()!="企业")
  let outer=team.filter(x=>x.last()=="企业")
  let form(w,label,data,count,base)={
   set text(size:11pt)
   table(columns:w,stroke:.55pt,align:center+horizon,inset:(x:3pt,top:0pt,bottom:6.1pt),
    table.header(repeat:true,td(7,mb(22pt,label)),mb(24pt,[序号]),[姓名],[出生年月],[职务],[职称],[手机号码],[教学任务]),
    ..(data+range(calc.max(0,count - data.len())).map(i=>())).enumerate().map(((i,x))=>range(7).map(j=>{
      let q=if j==0 and x.len()==0 {if base==5 and i>0 {""}else{str(base+i)}}else{at(x,j)}
      if j==0 {mb(27pt,safe(q,w.at(j)-6pt))}else{safe(q,w.at(j)-6pt)}
    })).flatten(),
   )
  }
  let cw=(33pt,46pt,53pt,44pt,45pt,67pt,127pt)
  form(cw,[课程团队主要成员（校内）],inner,3,1)
  form(cw,[课程团队主要成员（企业）],outer,2,5)
  v(13pt)
  h1([三、课程建设情况])
  frame({
   let data=(
    ([（一）教学理念落实情况],[要求：坚持立德树人，以学生发展为中心，致力于学生创新思维、合作沟通、解决实际复杂问题能力和终身学习力等的培养，促进学生德智体美劳全面发展。],"body"),
    ([（二）课程团队建设情况],[要求：课程团队教学改革意识强烈，理念先进，人员结构和任务分工合理；课程团队组建虚拟教研室，加强学术领域研究成果和行业产业领域先进产品、技术、生产流程等交流、研讨和培训；课程负责人要深入合作单位了解与所建设课程相对接的工作场景，熟练掌握工作场景对课程建设的基本要求；课程聘请的合作单位教师承担本门课程课时不少于该门课程总课时的1/4。],"team_build"),
    ([（三）课程目标达成情况],[要求：课程目标符合专业人才培养目标，关注课程对应的职业能力要求达成，注重知识、能力和价值塑造的达成。],"goals"),
    ([（四）课程内容更新和教学方法改革情况],[要求：课程内容结构符合学生学习和身心成长规律；课程内容依据专业前沿、技术革命和产业变革前瞻性动态更新；采用项目式、探究式和合作式等教学方式方法。],"method"),
    ([（五）教材选用及出版情况],[要求：教材建设与选用符合学校相关制度规定。鼓励教师编写校企合作课程教材，学校对校企合作课程教材进行专门立项。],"texts"),
    ([（六）教学资源建设情况],[要求：校企合作共同制订教学大纲、考试大纲、教学案例；共同设计教学课件、学习项目、创新创业项目等；共同建设思想性、科学性和时代性特点的多种形式课程资源。课程资源在相应平台建设并利于学生使用。],"resources"),
    ([（七）课程管理与评价情况],[要求：针对教学目标、教学内容、教学组织等采用多元化考核评价，注重过程性考核和表现性评价，诊断改进积极有效。教学过程材料完整，可借鉴可监督。],"evaluation"),
   )
   for (title,guide,slot) in data {
    room(125pt,{block(sticky:true,text(weight:"bold",title));block(above:0pt,below:5pt,text(size:12pt,fill:red,guide));s(slot)})
   }
  })
  pagebreak(weak:true)
  h1([四、课程建设成果])
  let aw=(41pt,51pt,66pt,91pt,59pt,55pt,52pt)
  let results=list(p("results"))
  table(columns:aw,stroke:.55pt,align:center+horizon,inset:(x:3pt,top:0pt,bottom:6.1pt),
   table.header(repeat:true,mb(34pt,[时间]),[类别],[名称],[颁发部门],[等级/出版社],[完成人],[完成人在成果中的排序]),
   ..(results+range(calc.max(0,3 - results.len())).map(i=>())).map(x=>range(7).map(i=>if i==0 {mb(34pt,safe(at(x,i),aw.at(i)-6pt))}else{safe(at(x,i),aw.at(i)-6pt)})).flatten(),
  )
  if slots.bibliography not in (none,[]) {render-bib(slots.bibliography)}
  v(19pt)
  h1([五、后续建设规划])
  frame(room(265pt,{block(sticky:true,[（今后三年课程的持续建设计划、需要进一步解决的问题，改革方向和改进措施等。）]);s("plan")}))
  pagebreak(weak:true)
  h1([六、课程建设经费使用情况])
  let bills=list(p("bills"))
  let billrows=bills+range(calc.max(0,7 - bills.len())).map(i=>())
  table(columns:(111pt,85pt,112pt,107pt),stroke:.55pt,align:center+horizon,inset:(x:4pt,top:1pt,bottom:7.2pt),
   table.header(repeat:true,mb(23pt,[使用项目]),[金额（元）],[使用项目],[金额（元）]),
   ..billrows.map(x=>(mb(22pt,safe(at(x,0),100pt)),safe(at(x,1),75pt),safe(at(x,2),101pt),safe(at(x,3),96pt))).flatten(),
   td(4,align(left,[合计支出建设经费：#val(p("total"),70pt)元。])),
  )
  v(13pt)
  h1([七、附件材料清单])
  frame({
   for x in (
    [1.教学设计样例说明。提供一节代表性课程的完整教学设计和教学实施流程说明，尽可能细致地反映出教师的思考和教学设计，在文档中应提供不少于5张教学活动的图片。要求教学设计样例应具有较强的可读性，表述清晰流畅。],
    [2.最近一学期的教学日历（学院盖章）],
    [3.最近一学期的测验、考试（考核）及答案（成果等）（学院盖章）],
    [4.最近两学期的学生成绩分布统计（学院盖章）],
    [5.最近一学期的课程教学大纲（课程负责人签字）],
    [6.最近一学期的课程教案（课程负责人签字）],
    [7.最近一学期学生评教结果统计（学院盖章）],
    [8.最近一次学校对课堂教学评价（随附1—2份督导或同行听课评议表）（质量与评估办公室盖章）],
    [9.课程建设成果。所提供的材料请按类型序号列出材料目录，有序打印装订和排列（电子版）。],
   ) {par(x)}
   if not b {s("attachments")}
  })
  if not b {
   pagebreak(weak:true)
   h1([八、课程负责人诚信承诺（请保持在一页）])
   frame(cut:false,{[本人已认真填写并检查以上材料，保证内容真实。];v(24pt);align(right,pad(right:58pt,[课程负责人（签字）：]));v(16pt);align(right,pad(right:30pt,[年　月　日]))})
   v(15pt)
   h1([九、验收意见])
   frame(cut:false,{
     [所在学院验收意见]
     v(116pt)
     align(right,pad(right:45pt,[学院院长（签字）（公章）：]))
     v(12pt)
     align(right,pad(right:28pt,[年　月　日]))
   })
   frame(cut:false,{[专家审核意见];v(60pt);align(right,pad(right:58pt,[专家签字：]));v(11pt);align(right,pad(right:30pt,[年　月　日]))})
   frame(cut:false,{[教务处意见];v(47pt);align(right,pad(right:53pt,[教务处签章：]));v(9pt);align(right,pad(right:27pt,[年　月　日]))})
  }
}


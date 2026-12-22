#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:16pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:12pt,leading:12pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold",size:16pt))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold",font:zh-sans)
  let cent(c,s)=align(center,text(c,size:s,weight:"bold",font:zh-sans))
  let sheet=(paper:"a4",margin:(x:27mm,y:26mm),numbering:none,header:none,footer:none)
  set text(size:13pt)
  set par(leading:9pt,spacing:9pt)
  let row(name,value)=grid(columns:(96pt,1fr),align:left+horizon,b(name),
    block(width:100%,stroke:(bottom:.6pt),inset:(bottom:3pt),if value==""{v(14pt)}else{value}))
  page(..sheet,{
    v(74pt)
    cent([广 东 财 经 大 学],28pt)
    v(89pt)
    cent([实　习　记　录　本],34pt)
    v(10pt)
    cent([（供学生用）],16pt)
    v(36pt)
    row([实习单位],field("unit"));v(33pt)
    row([实习时间],field("time"));v(33pt)
    [#underline([#field("school")　　])院（系）　#underline([#field("major")　　])专业　#underline([#field("grade")　　])年级]
    v(33pt)
    row([学　　号],field("student_id"));v(33pt)
    row([姓　　名],names.join("、"));v(67pt)

  })
  page(..sheet,{
    align(center,[教 务 部 制]);v(38pt)
    cent([说　明],20pt)
    v(27pt)
    [实习记录本用于记载学生实习的全程情况并积累资料。学生按要求记录实习岗位、内容和体会，供指导教师了解和检查。]
  })
  set page(..sheet)
  let log-title(date:[],post:[])={
    cent([实 习 日 记],18pt)
    align(center,date)
  }
  let diary(post:[],work:[],notes:[])=table(columns:(1fr,),stroke:.5pt,inset:(x:5pt,y:6pt),
    [实习部门或岗位：#post],
    table.cell(align:left+top,breakable:true,{block(sticky:true,b([实习内容：]));work}),
    table.cell(align:left+top,breakable:true,{block(sticky:true,b([实习记事和体会]));notes;if notes==[]{v(56pt)}}),
  )
  log-title(date:if field("date")==""{[年　月　日　星期　　晴、阴、雨]}else{[#field("date")　星期#field("weekday")　#field("weather")]})
  diary(post:field("department"),work:slots.body,notes:slot("day-1-notes"))
  for i in range(2,31){
    let current=slot("day-"+str(i))
    if current!=[]{
      v(30pt)
      log-title(date:[　年　月　日　星期　　晴、阴、雨])
      diary(work:current)
    }
  }
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
  if not blind{
    page(paper:"a4",flipped:true,margin:(x:12mm,y:15mm),header:none,footer:none,{
      cent([实 习 考 勤 表],18pt)
      v(18pt)
      let line=field("attendance").split("\n").filter(a=>a!="")
      let rows=range(1,13).map(m=>{
        let matching=line.map(a=>a.replace("｜","|").split("|")).find(a=>a.at(0,default:"")==str(m))
        (numbering("一",m),..range(1,37).map(i=>if matching==none{""}else{matching.at(i,default:"")}))
      })
      set text(size:8pt)
      table(columns:(35pt,..range(31).map(i=>1fr),..range(5).map(i=>21pt)),stroke:.35pt,inset:0pt,align:center+horizon,rows:22pt,
        [日期/月],..range(1,32).map(str),[旷工],[事假],[病假],[迟到],[早退],..rows.flatten())
      v(12pt)
      [考勤人：]
      parbreak()
      [符号：旷工Ⅹ，事假○，病假●，迟到⊙。早退⊙，出勤√]
    })
    cent([实 习 鉴 定 及 成 绩 考 核 表],20pt)
    v(33pt)
    let boxrow(z,content,s)=(b(z),table.cell(breakable:true,{content;if content==[]{v(60pt)};s}))
    table(columns:(73pt,1fr),stroke:.65pt,inset:7pt,align:left+top,
      ..boxrow([自我鉴定],slot("self-review"),[学生签名：　　　　　年　月　日]),
      ..boxrow([实习单位鉴定],slot("unit-review"),[实习单位指导教师签名：  实习单位盖章　　年　月　日]),
      ..boxrow([教师指导与评语],slot("teacher-review"),[成绩：#field("final_grade")　　　　签名：　　　年　月　日]),
    )
  }
}

#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let aa=if blind{()}else{meta.at("authors",default:())}
  let people=aa.slice(0,calc.min(5,aa.len()))
  let lead=people.at(0,default:(:))
  let peers=people.slice(calc.min(1,people.len()))
  let wrap(x,w)=context {
    (if x==none{""}else{str(x)}).replace(regex("[A-Za-z0-9_]{5,}"),m=>{
      if measure(text(font:zh-fangsong,size:12pt,m.text)).width>w {
        m.text.clusters().join("\u{200b}")
      } else {m.text}
    })
  }
  let name(u)=u.at("name",default:"")
  let dept(u)=u.at("affiliation_list",default:()).map(e=>e.name).dedup().join("；")
  let val(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
  let pv(k)=if blind{""}else{val(k)}
  let slot(k)=slots.at(k,default:[])
  let tx(s,n:12pt,b:false,f:zh-fangsong)=text(font:f,lang:"zh",top-edge:n,bottom-edge:0pt,size:n,weight:if b{"bold"}else{"regular"},s)
  let check(on)=box(width:8pt,height:8pt,stroke:.6pt,if on{place(top+left,polygon((1pt,4pt),(2pt,3.5pt),(3.5pt,5.5pt),(7pt,1pt),(7.6pt,1.5pt),(3.7pt,7pt),fill:black))})
  let field(k,x)=grid(columns:(71pt,1fr),align:left+horizon,tx(k,n:15pt),
    block(width:100%,stroke:(bottom:.55pt),inset:(bottom:1.5pt),tx(if x==""{[ ]}else{x},n:15pt)))
  let frame(k,x,min:0pt)=block(width:100%,breakable:true,stroke:.6pt,above:0pt,below:0pt,inset:(x:7pt,y:9pt),{
    block(sticky:true,below:12pt,tx(k))
    if min > 0pt{context{let m=measure(block(width:401pt,x)).height;x;if m < min{v(min - m)}}}else{x}
  })
  let side(k,x,flow:false)=table(columns:(20pt,1fr),stroke:.55pt,inset:0pt,align:center+horizon,
    stack(dir:ttb,spacing:1pt,..k.clusters().map(c=>tx(c))),table.cell(align:if flow {left+top} else {left},x))
  let lead-data=pv("leader_data").split("｜")
  let team-data=pv("team_data").split("；").map(x=>x.split("｜"))
  let career=pv("career_table").split("；").map(x=>x.split("｜"))
  let budget=val("cost_table").split("；").map(x=>x.split("｜"))
  let amount=if val("amount")==""{"10000"}else{val("amount")}
  let period=if val("period")==""{[2027 年 1 月至　　　　年　月]}else{val("period")}
  set document(title:meta.title,author:people.map(name))
  set text(font:zh-fangsong,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true,above:10pt,below:10pt)
  set table(stroke:.55pt,inset:(x:4pt,y:6pt))
  show figure:set block(above:20pt,below:20pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  {
    set page(paper:"a4",margin:(left:79.4pt,right:73.7pt,top:104.9pt,bottom:82pt))
    set par(leading:6pt,spacing:6pt,justify:false)
    let cover-content(reduction:0pt)={
    v(32pt)
    align(center,tx([海南热带海洋学院],n:22pt,b:true))
    v(12pt)
    align(center,tx([新工科、新农科、新文科研究与实践],n:22pt,b:true))
    v(12pt)
    align(center,tx([项目申报书],n:22pt,b:true))
    v(75pt - reduction*.45)
    field([项目名称：],meta.title)
    v(20pt)
    grid(columns:(71pt,1fr),align:left+top,tx([项目类别：],n:15pt),{
      for (i,k) in (("a",[A 新工科]),("b",[B 新农科]),("c",[C 新文科])){
        tx([#k　#check(val("project_kind")==i)],n:15pt)
        if i!="c"{v(7pt)}
      }
    })
    v(14pt)
    field([申 请 人：],name(lead))
    v(10pt)
    field([所在部门：],dept(lead))
    v(10pt)
    field([联系电话：],pv("phone"))
    v(10pt)
    field([电子邮箱：],lead.at("email",default:""))
    v(10pt)
    field([填表日期：],pv("submission_date"))
    v(97pt - reduction*.55)
    align(center,tx([海南热带海洋学院教务处],n:16pt))
    v(6pt)
    align(center,tx([2026 年制],n:16pt))
    }
    context {let overflow=calc.max(0pt,measure(block(width:442.18pt,above:0pt,below:0pt,cover-content())).height - 652pt);cover-content(reduction:overflow)}
  }
  {
    set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt))
    side("项目简况",table(columns:(68pt,1fr,32pt,1.3fr),align:left+horizon,
      [项目名称],table.cell(colspan:3,meta.title),
      [对应项目指南编号],val("guide_id"),[起止年月],period))
    if not blind {
      side("项目负责人",{
        table(columns:(55pt,1fr,42pt,1fr,52pt,1fr),align:left+horizon,
          [姓名],name(lead),[性别],wrap(lead-data.at(0,default:""),70pt),[出生年月],wrap(lead-data.at(1,default:""),70pt),
          [联系电话],table.cell(colspan:2,pv("phone")),[最终学位/学历],table.cell(colspan:2,lead-data.at(2,default:"")),
          table.cell(colspan:2,[专业技术职务/行政职务]),table.cell(colspan:4,lead-data.at(3,default:"")))
        frame([主要教学工作简历（近三年）],table(columns:(.85fr,1.55fr,.9fr,.65fr,1.15fr),align:center+horizon,
          table.header([时间],[课程名称],[授课对象],[学时],[所在单位]),
          ..range(calc.max(4,career.len())).map(i=>{
            let row=career.at(i,default:())
            range(5).map(j=>wrap(row.at(j,default:""),401pt*(.85,1.55,.9,.65,1.15).at(j)/5.1 - 8pt))
          }).flatten()))
        frame([主要教学改革和科研工作情况],slot("research-cv"),min:75pt)
      },flow:true)
      side("主要成员（不含负责人）",table(columns:(57pt,34pt,59pt,85pt,1fr,34pt),align:center+horizon,
        table.header([姓名],[性别],[职称],[工作单位],[项目分工],[签字]),
        ..range(calc.max(4,peers.len())).map(i=>{
          let u=peers.at(i,default:(:))
          let d=team-data.at(i,default:())
          (name(u),wrap(d.at(0,default:""),26pt),wrap(d.at(1,default:""),51pt),wrap(dept(u),77pt),wrap(d.at(2,default:""),118pt),[])
        }).flatten()))
    }
    frame([一、项目拟解决的问题和工作目标（不超过 1000 字）],slot("aims"),min:158pt)
    frame([二、项目工作基础（与本项目研究与实践相关的前期工作基础，不超过 2000 字）],slot("previous-work"),min:171pt)
    frame([三、项目的改革思路和举措（列明项目研究与实践的主要思路、具体措施、创新点等，建议列出清晰的图表，不超过 3000 字）],slots.body,min:110pt)
    frame([四、项目计划及预期成果（项目执行的时间表，可考核的项目完成结果，可示范推广的经验等，不超过 2000 字）],slot("project-plan"),min:135pt)
    block(sticky:true,above:12pt,below:10pt,tx([五、经费预算（单位：元）],f:zh-serif))
    {
      set text(font:zh-serif)
      table(columns:(1.7fr,1fr,1fr,.9fr),align:center+horizon,
        table.header([预算科目名称],val("year_one"),val("year_two"),[合计]),
        ..([差旅费/会议费/国际合作与交流费],[出版/文献/信息传播/知识产权事务费],[耗材费],[印刷费],[资料费],[合计]).enumerate().map(((i,k))=>{
          let d=budget.at(i,default:())
          (k,d.at(0,default:""),d.at(1,default:""),d.at(2,default:if i==5{amount}else{""}))
        }).flatten())
    }
    if not blind {
      block(breakable:false,stroke:.6pt,inset:9pt,{
        block(sticky:true,below:13pt,tx([六、诚信承诺]))
        [本人承诺项目组提交的各项信息准确、真实，如有虚假，愿意承担相应责任。]
        v(18pt)
        align(right,[申请人签字：　　　　　　　　　])
        align(right,[　　　年　　　月　　　日　　　])
      })
    }
    let bib=slot("bibliography")
    if bib!=[]{render-bib(bib)}
  }
}

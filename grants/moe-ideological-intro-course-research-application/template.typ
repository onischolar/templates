#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let aa=if blind{()}else{meta.at("authors",default:())}
  let lead=aa.at(0,default:(:))
  let peers=aa.slice(calc.min(1,aa.len()))
  let nm(a)=a.at("name",default:"")
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).dedup().join("；")
  let val(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
  let pv(k)=if blind{""}else{val(k)}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],())
  let rows(k,hidden:false)=(if hidden{pv(k)}else{val(k)}).split("；").map(r=>r.split("｜"))
  let t(c,n:10.5pt,f:zh-serif,b:false)=text(font:f,lang:"zh",size:n,top-edge:n,bottom-edge:0pt,weight:if b{"bold"}else{"regular"},c)
  let label(k,v)=pad(left:72pt,right:64pt,grid(columns:(106pt,1fr),align:left+horizon,
    t(k,n:16pt,f:zh-fangsong),block(width:100%,stroke:(bottom:.55pt),inset:(bottom:1.5pt),
      t(if v==""{[ ]}else{v},n:16pt,f:zh-fangsong))))
  let prose(c)=if has(c) {
    set par(first-line-indent: (amount: 21pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  } else { c }
  let frame(k,x,min:0pt)=block(width:100%,stroke:.55pt,breakable:true,inset:(x:6pt,y:7pt),above:11pt,below:0pt,{
    block(sticky:true,below:8pt,t(k))
    if min > 0pt{context{let hd=measure(block(width:444pt,prose(x))).height;prose(x);if hd < min{v(min - hd)}}}else{prose(x)}
  })
  let information=pv("applicant_info").split("｜")
  let assigned=rows("member_data",hidden:true)
  let supports=rows("budget_rows")
  let years=val("year_budget").split("｜")
  let source=if pv("school")!=""{pv("school")}else{unit(lead)}
  let footer=align(center,t(context counter(page).display("1"),n:9pt,f:latin-serif))
  set document(title:meta.title,author:aa.map(nm))
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:9pt,spacing:9pt,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:10.5pt)
  show heading:set block(sticky:true,above:13pt,below:9pt)
  show figure:set block(above:19.5pt,below:19.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set table(stroke:.55pt,inset:(x:4pt,y:5pt))
  if not blind {
    {
      set page(paper:"a4",margin:(left:67pt,right:67pt,top:61pt,bottom:52pt))
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      // Long filled fields may wrap; reserve their real height within the original cover.
      context {
        let data = (([项 目 名 称：],meta.title),([项目负责人：],nm(lead)),([所 在 学 校：],source),([学 校 代 码：],pv("school_code")),([申 请 日 期：],pv("fill_date")))
        let extra = data.map(((k,value))=>calc.max(0pt,measure(block(width:461.3pt,label(k,value))).height - measure(block(width:461.3pt,label(k,""))).height)).sum()
        v(calc.max(12pt,120pt - extra))
      }
      t([附件 1],n:16pt)
      v(30pt)
      align(center,t([2026 年教育部高校思政课教师研究专项],n:20pt,b:true))
      v(22pt)
      align(center,t([“习近平新时代中国特色社会主义思想概论”],n:20pt,b:true))
      v(4pt)
      align(center,t([课程研究项目],n:20pt,b:true))
      v(78pt)
      align(center,t([申请评审书],n:22pt,f:zh-sans,b:true))
      v(69pt)
      label([项 目 名 称：],meta.title)
      v(19pt)
      label([项目负责人：],nm(lead))
      v(19pt)
      label([所 在 学 校：],source)
      v(19pt)
      label([学 校 代 码：],pv("school_code"))
      v(19pt)
      label([申 请 日 期：],pv("fill_date"))
      v(1fr)
      align(center,t([教育部社会科学司制],n:16pt,f:zh-kai))
      v(5pt)
      align(center,t([2026 年 5 月],n:16pt,f:zh-kai))
    }
    {
      set page(paper:"a4",margin:(x:67pt,top:72pt,bottom:69pt),footer-descent:26%,footer:footer)
      counter(page).update(1)
      block(sticky:true,below:9pt,t([A 表：]))
      table(columns:(63pt,1fr,70pt,1fr),align:left+horizon,fill:rgb("#c0c0c0"),
        table.header(table.cell(colspan:4,[申请人信息])),
        [姓名],nm(lead),[性别],information.at(0,default:""),
        [职称],information.at(1,default:""),[出生年月],information.at(2,default:""),
        [所在部门],unit(lead),[外语语种],information.at(3,default:""),
        [最后学历],information.at(4,default:""),[最后学位],information.at(5,default:""),
        [职务],information.at(6,default:""),[E-Mail],lead.at("email",default:""),
        [通讯地址],information.at(7,default:""),[邮编],information.at(8,default:""),
        [固定电话],information.at(9,default:""),[手机],information.at(10,default:""))
      let held=rows("held_projects",hidden:true)
      table(columns:(1.1fr,1.65fr,1fr,.72fr),align:left+horizon,
        table.header(table.cell(colspan:4,[申请者作为负责人承担省级以上社科研究项目情况以及完成情况]),
          [项目来源类别],[课题名称（项目编号）],[批准时间],[是否完成]),
        ..range(calc.max(2,held.len())).map(i=>{
          let r=held.at(i,default:())
          range(4).map(j=>r.at(j,default:""))
        }).flatten())
      frame([申请者本人近三年来与本课题有关的主要研究成果（注明刊物的年、期或出版社、出版日期，限 800 字）],s("applicant-research"),min:74pt)
      block(sticky:true,above:9pt,below:5pt,t([课题组主要成员情况及签名]))
      table(columns:(59pt,70pt,78pt,1fr,1fr,46pt),align:left+horizon,
        table.header([姓名],[出生日期],[职称/职务],[工作单位],[分工情况],[签名]),
        ..range(calc.max(2,peers.len())).map(i=>{
          let a=peers.at(i,default:(:))
          let p=assigned.at(i,default:())
          (nm(a),p.at(0,default:""),p.at(1,default:""),unit(a),p.at(2,default:""),[])
        }).flatten())
      frame([以上成员近三年来与本课题有关的主要研究成果，注明刊物的年、期或出版社、出版日期（限 800 字）],s("team-research"),min:72pt)
    }
  }
  {
    set page(paper:"a4",margin:(x:67pt,top:72pt,bottom:69pt),footer-descent:26%,footer:footer)
    if blind{counter(page).update(1)}
    v(26.5pt)
    block(sticky:true,below:9pt,text(fill:red,t([B 表（自此往下不得出现申请人个人身份信息，否则申请书作废！）])))
    table(columns:(108pt,135pt,108pt,1fr),align:left+horizon,fill:rgb("#c0c0c0"),
      [课题名称],table.cell(colspan:3,meta.title),
      [研究方向及代码],table.cell(colspan:3,val("direction_code")),
      [研究类别],val("research_type"),[计划完成时间],val("end_date"),
      [最终成果形式],table.cell(colspan:3,val("result_type")),
      [申请经费总额（万元）],val("requested_funding"),[其他来源经费（万元）],val("other_support"))
    frame([一、本课题研究对“习近平新时代中国特色社会主义思想概论”课教学的实际应用价值，目前相关研究的现状和趋势（限 2 页，不能加页）],s("context"),min:73pt)
    frame([二、本课题的研究目标、研究内容、拟突破的重点和难点（限 2 页，不能加页）],slots.body)
    frame([三、本课题的研究思路和研究方法、计划进度、前期研究基础及资料准备情况（限 2 页，不能加页）],s("methods-plan"),min:73pt)
    frame([四、本课题研究的中期成果、最终成果，研究成果的预计去向，包括为课程教学体系设计、课件制作、教学案例编写、精品课程开发、成果推广服务范围及媒体宣传等。（限 800 字）],s("results"),min:73pt)
    block(sticky:true,above:12pt,below:8pt,t([五、经费预算（单位：万元）]))
    table(columns:(113.4pt,63.7pt,1fr),align:left+horizon,fill:rgb("#c0c0c0"),
      table.header([类别],[金额（万元）],[说明]),
      ..([直接费用合计],[业务费],[劳务费],[设备费],[间接经费],[其中外拨经费]).enumerate().map(((i,k))=>{
        let a=supports.at(i,default:())
        (k,a.at(0,default:""),a.at(1,default:""))
      }).flatten())
    table(columns:(145pt,1fr,1fr,1fr),align:center+horizon,
      table.cell(rowspan:2,[申请经费年度预算（不含其他来源经费）]),[年份],[2026 年],[2027 年],
      [金额（万元）],years.at(0,default:""),years.at(1,default:""))
    if has(s("bibliography")){render-bib(s("bibliography"))}
  }
}

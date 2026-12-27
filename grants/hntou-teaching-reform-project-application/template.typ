#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let aa=if blind{()}else{meta.at("authors",default:())}
  let people=aa.slice(0,calc.min(5,aa.len()))
  let leader=people.at(0,default:(:))
  let teammates=people.slice(calc.min(1,people.len()))
  let name(u)=u.at("name",default:"")
  let dept(u)=u.at("affiliation_list",default:()).map(e=>e.name).dedup().join("；")
  let val(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
  let pv(k)=if blind{""}else{val(k)}
  let slot(k)=slots.at(k,default:[])
  let lines(k,hidden:false)=(if hidden{pv(k)}else{val(k)}).split("；").map(s=>s.split("｜"))
  let t(s,n:12pt,b:false,f:zh-serif)=text(font:f,lang:"zh",size:n,top-edge:n,bottom-edge:0pt,weight:if b{"bold"}else{"regular"},s)
  let h(s)=block(sticky:true,above:13pt,below:12pt,t(s,n:14pt,b:true))
  let frame(s,x,min:0pt)=block(width:100%,breakable:true,stroke:.6pt,above:0pt,below:0pt,inset:(x:10pt,y:12pt),{
    block(sticky:true,below:10pt,t(s))
    if min > 0pt {context{let sh=measure(block(width:426pt,x)).height;x;if sh < min{v(min - sh)}}}else{x}
  })
  let label(k,x)=grid(columns:(84pt,1fr),align:left+horizon,t(k,n:15pt,b:true),
    block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2pt),t(if x==""{[ ]}else{x},n:15pt)))
  let previous(k,head,n:4)=table(columns:(1fr,1.7fr,1fr,1fr,1.1fr).slice(0,head.len()),align:center+horizon,inset:(x:3pt,top:1.8pt,bottom:6.2pt),
    table.header(..head),
    ..range(calc.max(n,lines(k,hidden:true).len())).map(i=>{
      let row=lines(k,hidden:true).at(i,default:())
      range(head.len()).map(j=>row.at(j,default:""))
    }).flatten())
  let side(label,x)=table(columns:(21pt,1fr),stroke:.55pt,inset:0pt,align:center+horizon,block(width:12pt,{set par(leading:1pt,spacing:1pt);t(label);v(5pt)}),table.cell(align:left, x))
  let budget=lines("budget_rows")
  let facts=pv("applicant_details").split("｜")
  let parts=lines("member_details",hidden:true)
  let stat=pv("team_counts").split("｜")
  let amount=if val("amount")==""{"10000"}else{val("amount")}
  let period=if val("period")==""{[2027 年 1 月至　　年　月]}else{val("period")}
  set document(title:meta.title,author:people.map(name))
  set page(paper:"a4",margin:(x:74pt,top:80pt,bottom:69pt),footer-descent:28%)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,justify:true)
  set table(stroke:.55pt,inset:(x:4pt,top:4pt,bottom:6pt))
  set heading(numbering:"1.1")
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true,above:12pt,below:12pt)
  show figure:set block(above:22pt,below:22pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  {
    set page(footer:none)
    set par(leading:7pt,spacing:7pt,justify:false)
    v(46pt)
    align(center,t([海南热带海洋学院],n:26pt,b:true))
    v(7pt)
    align(center,t([教育教学改革研究项目申请书],n:26pt,b:true))
    v(91pt)
    pad(left:40pt,right:38pt,{
      label([项 目 名 称],meta.title)
      v(20pt)
      label([申　请　人],name(leader))
      v(20pt)
      label([联 系 电 话],pv("phone"))
      v(20pt)
      label([电 子 邮 箱],leader.at("email",default:""))
      v(20pt)
      label([所 在 学 院],[#dept(leader)　　（盖 章）])
      v(20pt)
      label([申 请 日 期],if pv("fill_date")==""{[　　年　　月　　日]}else{pv("fill_date")})
    })
    v(100pt)
    align(center,t([海南热带海洋学院制],n:15pt,f:zh-sans))
  }
  {
    set page(numbering:"1")
    h([一、简表])
    side([项目简况],table(columns:(64pt,1.6fr,65pt,1.5fr),align:left+horizon,
      [项目名称],table.cell(colspan:3,meta.title),
      [申请经费],[#amount 元],[起止年月],period))
    if not blind {
      side([项目负责人],{
      table(columns:(67pt,1fr,48pt,1fr,45pt,1fr,62pt,1fr),align:left+horizon,
        [姓 名],name(leader),[性别],facts.at(0,default:""),[民族],facts.at(1,default:""),[出生年月],facts.at(2,default:""),
        [专业技术职务],table.cell(colspan:3,facts.at(3,default:"")),[学历],facts.at(4,default:""),[学位],facts.at(5,default:""))
      frame([教学工作简历],previous("teaching_rows",([时 间],[课 程 名 称],[授课对象],[学 时],[所 在 单 位])))
      frame([教学改革和科学研究工作简历],previous("research_rows",([时 间],[项 目 名 称],[获奖情况])))
      })
      side([项目组],{
      table(columns:6,align:center+horizon,[总人数],[高级职务],[中级职务],[初级职务],[博士],[硕士],
        str(people.len()),..range(5).map(i=>stat.at(i,default:"")))
      table(columns:(53pt,40pt,34pt,60pt,82pt,84pt,1fr),align:center+horizon,inset:(x:3pt,top:1.8pt,bottom:6.2pt),
        table.header([姓 名],[性 别],[年 龄],[专业技术职务],[工作单位],[项目中的分工],[签名（手签）]),
        ..range(calc.max(4,teammates.len())).map(i=>{
          let u=teammates.at(i,default:(:))
          let d=parts.at(i,default:())
          (name(u),d.at(0,default:""),d.at(1,default:""),d.at(2,default:""),dept(u),d.at(3,default:""),[])
        }).flatten())
      })
    }
    if not blind and teammates.len() == 0{pagebreak(weak:true)}
    h([二、立项依据])
    frame([1. 项目的研究意义],slot("significance"),min:264pt)
    frame([2. 国内外研究现状分析],slot("state-of-research"),min:264pt)
    let bib=slot("bibliography")
    frame([3. 主要参考文献及出处],if bib==[]{[]}else{render-bib(bib)},min:45pt)
    h([三、项目实施方案及实施计划])
    frame([1. 具体研究内容、研究目标和拟解决的关键问题],slots.body)
    frame([2. 实施方案、具体实施计划（含年度进展情况）及可行性分析],slot("implementation"),min:80pt)
    frame([3. 项目预期的成果和效果（包括成果形式，预期推广、应用范围、受益学生数等）],slot("outcomes"),min:80pt)
    frame([4. 本项目的特色与创新之处],slot("innovation"),min:80pt)
    h([四、项目研究基础])
    frame([1. 与本项目有关的教学改革工作积累和已取得的教学改革工作成绩],slot("prior-work"),min:80pt)
    frame([2. 学校已具备的教学改革基础和环境，学校对项目的支持情况（含有关政策、经费及其使用管理机制、保障条件等，可附有关文件），尚缺少的条件和拟解决的途径],slot("conditions"),min:80pt)
    frame([3. 申请者和项目组成员所承担的教学改革和科学研究项目情况],slot("private-projects"),min:80pt)
    h([五、经费预算（单位：元）])
    table(columns:(1.7fr,1fr,1fr,.8fr),align:center+horizon,
      table.header([预算科目],val("budget_year_one"),val("budget_year_two"),[合计]),
      ..([差旅费/会议费/国际合作与交流费],[出版/文献/信息传播/知识产权事务费],[耗材费],[印刷费],[资料费],[合计]).enumerate().map(((i,s))=>{
        let r=budget.at(i,default:())
        (s,r.at(0,default:""),r.at(1,default:""),r.at(2,default:if i==5{amount}else{""}))
      }).flatten())
    if not blind {
      block(breakable:false,{
        h([六、申请人承诺])
        t([本人将按照学校有关规定，规范使用项目经费，按时完成项目申请书所列的各项研究与建设工作，提交教改研究成果。],n:14pt,f:zh-fangsong)
        v(20pt)
        align(right,t([申请人（签字）：　　　　　　　　　],n:14pt,f:zh-fangsong))
        align(right,t([　　　　年　　　月　　　日　　　　],n:14pt,f:zh-fangsong))
      })
    }
  }
}

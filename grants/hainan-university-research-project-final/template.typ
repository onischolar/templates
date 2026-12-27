#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:14pt)
  let blind=meta.is_blind
  let get(k)={let x=meta.at(k,default:"");if x==none {""} else {x}}
  let pv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let nth(row,i)=row.at(i,default:"")
  let value(k,i)=nth(split(pv(k)),i)
  let list(k)=pv(k).split("\n").filter(s=>s!="").map(split)
  let authors=if blind {()} else {meta.authors}
  let lead=authors.at(0,default:(:))
  let leader=lead.at("name",default:"")
  let members=if authors.len()>1 {authors.slice(1).map(a=>a.name).join("、")} else {""}
  let school=if pv("school")=="" {lead.at("affiliation_list",default:()).map(a=>a.name).join("；")} else {pv("school")}
  let title=meta.title
  let b(t)=text(weight:"bold",t)
  let c(t)=align(center,t)
  let u=[年　月　日]
  let br()=pagebreak(weak:true)
  let unit(s,u)=if s!="" {s+" "+u} else {u}
  set document(title:title,author:authors.map(a=>a.name))
  set text(font:zh-sans,size:14pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:11.75pt,spacing:11.75pt)
  set page(paper:"a4",margin:(left:72pt,right:72pt,top:72pt,bottom:72pt),header:none,footer:none)
  let minrow(h,v)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),v)
  let w(s,width)=context {
    for q in (if s==none {""} else {s}).matches(regex("[!-~]+|[^!-~]+")) {
      let word=q.text
      if word.match(regex("^[!-~]+$"))==none or measure(text(word)).width <= width {text(word)} else {
        let run=""
        for x in word.clusters() {if run!="" and measure(text(run+x)).width > width {text(run);linebreak();run=x} else {run+=x}}
        text(run)
      }
    }
  }
  let cover(f)={
    v(70pt*f);c(text(size:22pt,weight:"bold")[海南省高等学校教育教学改革研究、]);v(6pt*f)
    c(text(size:22pt,weight:"bold")[科学研究项目结题报告书]);v(103pt*f)
    pad(left:39pt,{
      for (k,s) in (([项目编号：],pv("code")),([项目名称：],title),([项目负责人：],leader),([项目组成员：],members),([所在学校：],school),([起止时间：],if pv("dates")=="" {"20    年　月　至 20    年　月"} else {pv("dates")})) {
        grid(columns:(108pt,276pt),align:left+bottom,k,w(s,267pt));v(14.25pt*f)
      }
    });v(124pt*f);c(text(weight:"bold")[海南省教育厅制])
  }
  context {
    let find(l:0.0,h:1.0,n:9)={let m=(l+h)/2;if n==0 {l} else if measure(block(width:451pt,cover(m))).height < 685pt {find(l:m,h:h,n:n - 1)} else {find(l:l,h:m,n:n - 1)}}
    cover(find())
  }
  br()
  pad(left:13pt,right:13pt,{
    v(8pt);b([研究工作总结（可另附页）]);v(11pt)
    block(width:100%,inset:5pt,stroke:.55pt,above:0pt,below:0pt,{
      [请按下列提纲编写，要求简明扼要，实事求是，以学术总结为主，不超过 2000 字。];parbreak()
      [1.主要研究内容及研究方法；];parbreak()
      [2.主要研究结果，特别要说明主要的科学发现和创新之处，并有具体的内容和必要的数据；];parbreak()
      [3.此项研究的科学意义和应用前景，学术界的反映和引用；];parbreak()
      [4.与预期计划和目标比较，说明完成情况及存在的问题。];parbreak()
      slots.body
      context {let used=measure(block(width:410pt,slots.body)).height;if used < 380pt {v(380pt-used)}}
      if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}
      if not blind {block(breakable:false,{v(32pt);pad(left:174pt,[项目负责人（签章）：#linebreak()#u])})}
    })
  })
  br()
  c(b([表 1 海南省高等学校教育教学改革研究、科学研究项目结题简表]));v(15pt)
  {
    set text(size:12pt)
    set par(leading:3pt,spacing:3pt)
    table(columns:(46.0pt,38.0pt,11.5pt,0.5pt,45.0pt,11.0pt,11.0pt,22.5pt,0.5pt,22.5pt,22.5pt,11.5pt,33.5pt,0.5pt,1.5pt,20.5pt,29.5pt,4.5pt,0.5pt,11.0pt,11.0pt,11.5pt,22.0pt,22.5pt,9.5pt,13.0pt,23.0pt),stroke:.55pt,inset:(x:2pt,top:2pt,bottom:6pt),align:center+horizon,
table.cell(x:0,y:0,colspan:3,rowspan:1,minrow(28.0pt,text("批 准 号"))),
table.cell(x:3,y:0,colspan:2,rowspan:1,w(pv("code"),50pt)),
table.cell(x:5,y:0,colspan:6,rowspan:1,text("项 目 名 称")),
table.cell(x:11,y:0,colspan:16,rowspan:1,w(title,250pt)),
table.cell(x:0,y:1,colspan:3,rowspan:1,minrow(28.0pt,text("项目负责人"))),
table.cell(x:3,y:1,colspan:2,rowspan:1,w(leader,50pt)),
table.cell(x:5,y:1,colspan:6,rowspan:1,text("项目组成员")),
table.cell(x:11,y:1,colspan:16,rowspan:1,w(members,250pt)),
table.cell(x:0,y:2,colspan:3,rowspan:2,minrow(60.5pt,text("实际参加人数"))),
table.cell(x:3,y:2,colspan:6,rowspan:1,text("高级")),
table.cell(x:9,y:2,colspan:5,rowspan:1,text("中级")),
table.cell(x:14,y:2,colspan:8,rowspan:1,text("初级")),
table.cell(x:22,y:2,colspan:5,rowspan:1,text("其他")),
table.cell(x:3,y:3,colspan:6,rowspan:1,w(value("headcount",0),37pt)),
table.cell(x:9,y:3,colspan:5,rowspan:1,w(value("headcount",1),37pt)),
table.cell(x:14,y:3,colspan:8,rowspan:1,w(value("headcount",2),37pt)),
table.cell(x:22,y:3,colspan:5,rowspan:1,w(value("headcount",3),37pt)),
table.cell(x:0,y:4,colspan:3,rowspan:2,minrow(60.5pt,text("研究经费"))),
table.cell(x:3,y:4,colspan:7,rowspan:1,text("资助总额（含配套）")),
table.cell(x:10,y:4,colspan:5,rowspan:1,w(unit(value("fund-wan",0),"万元"),105pt)),
table.cell(x:15,y:4,colspan:3,rowspan:2,text("研究\n期限")),
table.cell(x:18,y:4,colspan:7,rowspan:1,text("计划完成年月")),
table.cell(x:25,y:4,colspan:2,rowspan:1,w(value("period",0),34pt)),
table.cell(x:3,y:5,colspan:7,rowspan:1,text("实际支出金额")),
table.cell(x:10,y:5,colspan:5,rowspan:1,w(unit(value("fund-wan",1),"万元"),105pt)),
table.cell(x:18,y:5,colspan:7,rowspan:1,text("实际完成年月")),
table.cell(x:25,y:5,colspan:2,rowspan:1,w(value("period",1),34pt)),
table.cell(x:0,y:6,colspan:1,rowspan:4,minrow(142.0pt,text("完\n成\n论\n著"))),
table.cell(x:1,y:6,colspan:9,rowspan:1,text("学 术 会 议 交 流")),
table.cell(x:10,y:6,colspan:8,rowspan:1,text("期  刊  发  表")),
table.cell(x:18,y:6,colspan:9,rowspan:1,text("专 著 出 版")),
table.cell(x:1,y:7,colspan:1,rowspan:1,[]),
table.cell(x:2,y:7,colspan:3,rowspan:1,text("大会特邀报告")),
table.cell(x:5,y:7,colspan:5,rowspan:1,text("分组报告或展示")),
table.cell(x:10,y:7,colspan:3,rowspan:1,text("全国性\n期刊")),
table.cell(x:13,y:7,colspan:8,rowspan:1,text("国 外 学 术 刊 物")),
table.cell(x:21,y:7,colspan:3,rowspan:1,text("已出版")),
table.cell(x:24,y:7,colspan:3,rowspan:1,text("拟出版")),
table.cell(x:1,y:8,colspan:1,rowspan:1,text("国际")),
table.cell(x:2,y:8,colspan:3,rowspan:1,w(value("publications",0),37pt)),
table.cell(x:5,y:8,colspan:5,rowspan:1,w(value("publications",1),37pt)),
table.cell(x:10,y:8,colspan:3,rowspan:2,w(value("publications",2),37pt)),
table.cell(x:13,y:8,colspan:8,rowspan:2,w(value("publications",3),37pt)),
table.cell(x:21,y:8,colspan:3,rowspan:2,w(value("publications",4),37pt)),
table.cell(x:24,y:8,colspan:3,rowspan:2,w(value("publications",5),37pt)),
table.cell(x:1,y:9,colspan:1,rowspan:1,text("国内")),
table.cell(x:2,y:9,colspan:3,rowspan:1,w(value("domestic",0),37pt)),
table.cell(x:5,y:9,colspan:5,rowspan:1,w(value("domestic",1),37pt)),
table.cell(x:0,y:10,colspan:1,rowspan:4,minrow(94.5pt,text("研\n究\n成\n果"))),
table.cell(x:1,y:10,colspan:9,rowspan:1,text("评议、鉴定")),
table.cell(x:10,y:10,colspan:9,rowspan:1,text("发明、专利")),
table.cell(x:19,y:10,colspan:8,rowspan:1,text("已 推 广")),
table.cell(x:1,y:11,colspan:9,rowspan:3,w(value("outputs",0),37pt)),
table.cell(x:10,y:11,colspan:9,rowspan:3,w(value("outputs",1),37pt)),
table.cell(x:19,y:11,colspan:8,rowspan:3,w(value("outputs",2),37pt)),
table.cell(x:0,y:14,colspan:1,rowspan:3,minrow(110.5pt,text("学\n术\n奖\n励"))),
table.cell(x:1,y:14,colspan:11,rowspan:1,text("国  家  级")),
table.cell(x:12,y:14,colspan:11,rowspan:1,text("省  部  级")),
table.cell(x:23,y:14,colspan:3,rowspan:2,text("国际学术奖")),
table.cell(x:26,y:14,colspan:1,rowspan:2,text("其它")),
table.cell(x:1,y:15,colspan:3,rowspan:1,text("自然\n科学奖")),
table.cell(x:4,y:15,colspan:2,rowspan:1,text("科技\n进步奖")),
table.cell(x:6,y:15,colspan:2,rowspan:1,text("发明奖")),
table.cell(x:8,y:15,colspan:4,rowspan:1,text("人文社科奖")),
table.cell(x:12,y:15,colspan:4,rowspan:1,text("自然\n科学奖")),
table.cell(x:16,y:15,colspan:4,rowspan:1,text("科技进步奖")),
table.cell(x:20,y:15,colspan:3,rowspan:1,text("人文社科奖")),
table.cell(x:1,y:16,colspan:3,rowspan:1,w(value("awards",0),37pt)),
table.cell(x:4,y:16,colspan:2,rowspan:1,w(value("awards",1),37pt)),
table.cell(x:6,y:16,colspan:2,rowspan:1,w(value("awards",2),37pt)),
table.cell(x:8,y:16,colspan:4,rowspan:1,w(value("awards",3),37pt)),
table.cell(x:12,y:16,colspan:4,rowspan:1,w(value("awards",4),37pt)),
table.cell(x:16,y:16,colspan:4,rowspan:1,w(value("awards",5),37pt)),
table.cell(x:20,y:16,colspan:3,rowspan:1,w(value("awards",6),37pt)),
table.cell(x:23,y:16,colspan:3,rowspan:1,w(value("awards",7),37pt)),
table.cell(x:26,y:16,colspan:1,rowspan:1,w(value("awards",8),37pt)),
table.cell(x:0,y:17,colspan:1,rowspan:2,minrow(60.5pt,text("人\n才\n培\n养"))),
table.cell(x:1,y:17,colspan:6,rowspan:1,text("博士")),
table.cell(x:7,y:17,colspan:10,rowspan:1,text("硕士")),
table.cell(x:17,y:17,colspan:10,rowspan:1,text("学士")),
table.cell(x:1,y:18,colspan:6,rowspan:1,w(value("students",0),37pt)),
table.cell(x:7,y:18,colspan:10,rowspan:1,w(value("students",1),37pt)),
table.cell(x:17,y:18,colspan:10,rowspan:1,w(value("students",2),37pt)))
  }
  br();set page(paper:"a4",flipped:true,margin:(x:72pt,y:72pt),header:none,footer:none)
  c(text(size:16pt,weight:"bold")[表 2　海南省高等学校教育教学改革研究、科学研究项目研究成果目录]);v(28pt)
  {
    set text(size:12pt)
    let data=list("results")
    let rows=if data.len()==0 {range(7).map(i=>(if i==6 {"…"} else {str(i+1)},(),))} else {data.enumerate().map(((i,r))=>(str(i+1),r))}
    table(columns:(24pt,171pt,26pt,77pt,149pt,149pt,104pt),stroke:.55pt,inset:(x:3pt,top:3pt,bottom:6pt),align:center+horizon,
      table.header([序#linebreak()号],[成 果 名 称],[成#linebreak()果#linebreak()形#linebreak()式],[主要完成者],[刊物年期、出版社和出版日期、使用单位],[授奖单位、奖励名称、等级及日期],[获准专利国别#linebreak()类别及专利号]),
      ..rows.map(((i,r))=>(grid(columns:(0pt,1fr),box(height:21pt),i),..range(6).map(k=>w(nth(r,k),(165,19,70,142,142,96).at(k)*1pt)))).flatten())
    v(16pt)
    [备注：1、成果形式主要为著作（包括专著、编著、译著、教材等）、论文、专利、奖励、专业建设、课程建设、学生成果等。];parbreak()
    [2、请附成果鉴定证明书、成果评审证书、奖励证书、专利证书或代表性论著复印件一份。]
    slots.at("appendix",default:[])
  }
  br();set page(width:522pt,height:737pt,flipped:false,margin:(x:62.35pt,y:72pt),header:none,footer:none)
  {
    set text(size:12pt)
    c(text(size:16pt,weight:"bold")[表 3　经费决算表]);v(6pt)
    grid(columns:(210pt,155pt),align:left+horizon,[单位名称：#w(school,140pt)],[单位：元])
    let finance-rows()={
      let supplied=list("detail")
      let data=if supplied.len()==0 {range(4).map(_=>())} else {supplied}
      (
        ..data.enumerate().map(((j,r))=>(table.cell(x:0,y:6+j,colspan:2,minrow(23.75pt,w(nth(r,0),99pt))),table.cell(x:2,y:6+j,colspan:7,w(nth(r,1),187pt)),table.cell(x:9,y:6+j,colspan:3,w(nth(r,2),105pt)))).flatten(),
        table.cell(x:0,y:6+data.len(),colspan:2,minrow(23.75pt,[合 计])),table.cell(x:2,y:6+data.len(),colspan:7,w(value("totals",0),187pt)),table.cell(x:9,y:6+data.len(),colspan:3,w(value("totals",1),105pt)),
        table.cell(x:0,y:7+data.len(),colspan:2,minrow(23.75pt,[结 余])),table.cell(x:2,y:7+data.len(),colspan:10,w(value("totals",2),274pt)),
      )
    }
    table(columns:(81.5pt,27.5pt,19.0pt,67.5pt,15.5pt,23.5pt,39.5pt,7.5pt,0.5pt,39.5pt,36.0pt,41.5pt),stroke:.55pt,inset:(x:2pt,top:2pt,bottom:6pt),align:center+horizon, table.cell(x:0,y:0,colspan:3,rowspan:1,minrow(24.0pt,text("项目名称"))), table.cell(x:3,y:0,colspan:9,rowspan:1,w(title,265pt)), table.cell(x:0,y:1,colspan:3,rowspan:1,minrow(24.0pt,text("项目负责人"))),
table.cell(x:3,y:1,colspan:2,rowspan:1,w(leader,72pt)),
table.cell(x:5,y:1,colspan:2,rowspan:1,text("项目编号")),
table.cell(x:7,y:1,colspan:5,rowspan:1,w(pv("code"),85pt)),
table.cell(x:0,y:2,colspan:3,rowspan:1,minrow(24.0pt,text("总经费"))),
table.cell(x:3,y:2,colspan:9,rowspan:1,w(value("fund-yuan",0),265pt)),
table.cell(x:0,y:3,colspan:1,rowspan:1,minrow(36.5pt,text("教育厅\n资助经费"))),
table.cell(x:1,y:3,colspan:2,rowspan:1,w(value("fund-yuan",1),38pt)),
table.cell(x:3,y:3,colspan:1,rowspan:1,text("学校配套\n经费")),
table.cell(x:4,y:3,colspan:2,rowspan:1,w(value("fund-yuan",2),55pt)),
table.cell(x:6,y:3,colspan:2,rowspan:1,text("自筹")),
table.cell(x:8,y:3,colspan:2,rowspan:1,w(value("fund-yuan",3),43pt)),
table.cell(x:10,y:3,colspan:1,rowspan:1,text("其它\n经费")),
table.cell(x:11,y:3,colspan:1,rowspan:1,w(value("fund-yuan",4),33pt)),
table.cell(x:0,y:4,colspan:12,rowspan:1,minrow(24.0pt,text("经  费  决  算  明  细"))),
table.cell(x:0,y:5,colspan:2,rowspan:1,minrow(24.0pt,text("科       目"))),
table.cell(x:2,y:5,colspan:7,rowspan:1,text("预算经费")),
table.cell(x:9,y:5,colspan:3,rowspan:1,text("经费支出")),
..finance-rows())
    v(6pt)
    {
      set par(leading:4pt,spacing:4pt)
      [说明：项目经费分为直接费用和间接费用，直接经费科目可参照设备费、材料费、测试化验加工费、燃料动力费、差旅费、会议费、国际合作与交流费、出版/文献/信息传播/知识产权事务费、劳务费、专家咨询费和其他支出。]
      if not blind {block(breakable:false,{v(16pt);[项目负责人：　　　　　财务处负责人：];parbreak();c([（公章）]);align(left)[#u　　　　　　#u]})}
    }
  }
  if not blind {
    br()
    for label in ([学校教务/科研部门意见：],[学校审核意见：],[省教育厅意见：]) {
      block(width:100%,height:185pt,stroke:.55pt,inset:8pt,above:0pt,below:0pt,breakable:false,{
        b(label);v(90pt);c([（公章）]);c(u)
      })
    }
  }
}

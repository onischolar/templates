#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let lead=authors.at(0,default:(:))
  let members=authors.slice(calc.min(1,authors.len()))
  let n(a)=a.at("name",default:"")
  let u(a)=a.at("affiliation_list",default:()).map(e=>e.name).join("；")
  let p(k)={let x=meta.at(k,default:"");if blind or x==none{""}else{str(x)}}
  let row(s)=s.replace("｜","|").split("|")
  let get(a,i)=a.at(i,default:"")
  let fields=row(p("lead"))
  let team=p("team").replace("；",";").split(";").map(row)
  let fund=row(p("budget"))
  let s(k)=slots.at(k,default:[])
  let safe(x,w)=context {
    let z=if x==none{""}else{str(x)}
    for m in z.matches(regex("[!-~]+|[^!-~]+")){
      let v=m.text
      if v.match(regex("^[!-~]+$"))==none or measure(text(v)).width<=w{text(v)}
      else{let a="";for c in v.clusters(){if a!="" and measure(text(a+c)).width>w{text(a);linebreak();a=c}else{a+=c}};text(a)}
    }
  }
  let cov(k,x,line:false)=grid(columns:(80pt,1fr),align:horizon,strong(k),
    if x=="" and line {box(width:16pt,height:.55pt,fill:black)}else{block(width:240pt,above:0pt,below:0pt,safe(x,234pt))})
  let cover(q)={
    move(dy:9.3pt,text(font:zh-sans,size:14pt)[附件])
    v(163.8pt*q)
    align(center,text(size:22pt,weight:"bold")[上海交通大学2026年度卓越工程师])
    v(16.9pt*q)
    align(center,text(size:22pt,weight:"bold")[教育改革项目申报书])
    v(105.7pt*q)
    pad(left:63.1pt,{
      set text(size:16pt)
      for (a,x,l) in (([项目名称：],meta.title,true),([负 责 人：],n(lead),false),([单　　位：],u(lead),false),([联系邮箱：],p("mail"),true)){
        cov(a,x,line:l);v(19.7pt*q)
      }
    })
    v(31.5pt*q)
    align(center,text(size:16pt,weight:"bold")[国家卓越工程师学院])
    v(15pt*q)
    align(center,text(size:16pt)[2026年7月])
  }
  set document(title:meta.title,author:authors.map(n))
  set page(paper:"a4",margin:(x:90pt,y:72pt))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:8pt,spacing:8pt)
  context {
    let fit(l:0.0,r:1.0,n:8)={let q=(l+r)/2;if n==0 {l}else if measure(block(width:415pt,cover(q))).height < 690pt{fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
    cover(fit())
  }
  pagebreak(weak:true)
  let header(x)=block(sticky:true,above:14pt,below:6pt,text(font:zh-sans,size:14pt,x))
  let frame(x)=block(width:100%,inset:5pt,stroke:.55pt,breakable:true,above:0pt,below:0pt,x)
  let minimum(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let span(n,x)=table.cell(colspan:n,x)
  let room(h,x)=context {let y=measure(block(width:405pt,x)).height;x;if y < h{v(h - y)}}
  let wide(x)=pad(left:-21pt,right:-25pt,x)
  v(40.5pt)
  header([一、基本信息])
  v(2.4pt)
  {set text(size:10.5pt);wide(table(columns:(112.5pt,66.9pt,82.4pt,65.8pt,74.4pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:4pt,top:3pt,bottom:6.7pt),
    minimum(57.2pt,text(size:10.5pt)[负责人姓名]),safe(n(lead),55pt),text(size:10.5pt)[工　号],safe(get(fields,0),55pt),text(size:10.5pt)[来　校#linebreak()工作时间],safe(get(fields,1),51pt),
    minimum(25pt,[职　称]),safe(get(fields,2),52pt),[职　务],safe(get(fields,3),55pt),[研究专长],safe(get(fields,4),111pt),
    minimum(25pt,[出生年月]),safe(get(fields,5),52pt),[最后学位],safe(get(fields,6),55pt),[工作部门],safe(get(fields,7),111pt),
    minimum(25pt,[手　机]),span(2,safe(p("phone"),140pt)),[E-MAIL],span(2,safe(p("mail"),141pt)),
    minimum(25pt,[项目名称]),span(5,safe(meta.title,335pt))))}
  let fieldspec=(44.3pt,68.2pt,66.9pt,39.1pt,43.3pt,93.3pt,1fr)
  let teamspec=([姓名],[工号],[职称],[学位],[工作部门],[研究专长])
  let td(i)={
    let a=members.at(i,default:(:))
    let d=team.at(i,default:())
    (minimum(22pt,safe(n(a),46pt)),safe(get(d,0),35pt),safe(get(d,1),40pt),safe(get(d,2),40pt),safe(if get(d,3)==""{u(a)}else{get(d,3)},80pt),safe(get(d,4),87pt))
  }
  let few=members.len()<=5
  let tr=if few { 
    let z=(table.cell(rowspan:6,[项目组成员]),..teamspec)
    for i in range(5){z+=td(i)}
    z
  }else{
    (table.header([项目组成员],..teamspec),)+members.enumerate().map(((i,a))=>([],)+td(i)).flatten()
  }
  {set text(size:10.5pt);wide(table(columns:fieldspec,stroke:.55pt,align:center+horizon,inset:(x:4pt,top:2pt,bottom:6.7pt),..tr))}
  header([二、项目设计论证])
  let sections=(([1. [项目背景] 梳理国内外工程教育研究动态，结合学校工作实际，阐述项目必要性和价值。],"body"),
    ([2. [项目内容] 研究对象、总体框架、重点难点、主要目标等。],"content"),
    ([3．[思路方法] 基本思路、具体研究方法、进度安排与实施计划等。],"method"),
    ([4．[预期成果] 请列出可测量可检查的成果形式及数量（若项目立项，预期成果将在结项答辩时作为考核项目任务完成情况的重要依据）。],"expected"))
  let intro=[本表参照以下提纲撰写，不超过5000字。]
  let entry((a,k),h)={
    block(sticky:true,above:3pt,below:6pt,a)
    room(h,s(k))
  }
  context {
    let exact=few and sections.all(((a,k))=>measure(block(width:450pt,s(k))).height < 28pt) and slots.at("bibliography",default:none) in (none,[])
    let outline(x)=pad(left:-26pt,right:-26pt,frame(x))
    if exact {
      outline({
        set text(size:10.5pt)
        block(sticky:true,below:6pt,strong(intro))
        for item in sections.slice(0,3) {entry(item,45pt)}
      })
      pagebreak(weak:true)
      outline({set text(size:10.5pt);entry(sections.at(3),82pt)})
    } else {
      outline({
        block(sticky:true,below:8pt,strong(intro))
        for item in sections {entry(item,57pt)}
        if slots.at("bibliography",default:none) not in (none,[]) {render-bib(slots.bibliography)}
      })
    }
  }
  header([三、申请人与本项目有关的近三年研究成果])
  frame({
    block(sticky:true,below:9pt,[（发表的论文应注明名称、等级、发表刊物及本人的排名，课题应注明名称、等级、发布单位及本人的排名）])
    room(165pt,if not blind{s("record")})
  })
  header([四、经费预算])
  block(sticky:true,below:5pt,text(font:zh-fangsong)[（人员劳务费科目不超过总经费预算的60%,请务必按照实际操作认真填写）])
  let bills=([图书资料费],[印刷费],[会议费],[市内交通费],[国内差旅费],[人员费],[劳务费],[其他])
  {set text(size:10.5pt);table(columns:(40.2pt,77.2pt,88.5pt,36.9pt,103.3pt,1fr),stroke:.55pt,align:center+horizon,inset:(x:4pt,top:3pt,bottom:6.7pt),
    table.header([序号],[经费开支科目],[金额（万元）],[序号],[经费开支科目],[金额（万元）]),
    ..range(4).map(i=>(minimum(25.9pt,str(i+1)),bills.at(i),safe(get(fund,i),73pt),str(i+5),bills.at(i+4),safe(get(fund,i+4),75pt))).flatten(),
    span(5,[合计]),safe(get(fund,8),66pt))}
  block(breakable:false,{header([五、项目负责人承诺])
  frame({
    [我承诺对本申报书填写的各项内容的真实性负责，保证没有知识产权争议。如获准立项，我承诺遵守学校相关规定，按计划认真开展研究工作，取得预期研究成果，完成项目任务。]
    v(94pt)
    block(width:100%,breakable:false,align(right,stack(dir:ttb,spacing:8pt,[项目负责人：　　],[年　　月　　日])))
  })})
}

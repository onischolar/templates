#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:14pt)
  let b=meta.is_blind
  let a=if b {()}else{meta.authors}
  let lead=a.at(0,default:(:))
  let who(x)=x.at("name",default:"")
  let unit(x)=x.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let g(k)={let x=meta.at(k,default:"");if x==none {""}else{str(x)}}
  let p(k)=if b {""}else{g(k)}
  let parse(s)=s.split(";").filter(v=>v!="").map(v=>v.replace("｜","|").split("|"))
  let at(xs,i)=xs.at(i,default:"")
  let safe(x,w)=context {
    let x=if x==none {""}else{str(x)}
    for m in x.matches(regex("[!-~]+|[^!-~]+")) {
      let z=m.text
      if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w {text(z)}
      else {
        let rr=""
        for c in z.clusters() {if rr!="" and measure(text(rr+c)).width>w {text(rr);linebreak();rr=c}else{rr+=c}}
        text(rr)
      }
    }
  }
  let ss(k)=slots.at(k,default:[])
  let span(n,x)=table.cell(colspan:n,x)
  let line(w)=box(width:w,height:.58pt,baseline:-2pt,fill:black)
  let vrow(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let frame(x)=block(width:100%,inset:5.5pt,stroke:.6pt,above:0pt,below:0pt,breakable:true,x)
  let written(w,min,c)=context {
    let h=measure(block(width:w,c)).height
    c
    if h < min {v(min - h)}
  }
  let widths=(28.2pt,47.2pt,42pt,52.5pt,110.2pt,204.8pt)
  let tv(s)=stack(dir:ttb,spacing:9pt,..s.clusters().map(c=>text(c)))
  set document(title:meta.title,author:a.map(who))
  set page(paper:"a4",margin:56.7pt)
  set text(font:zh-serif,size:14pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:11.75pt,spacing:11.75pt)
  let cover(f)={
    v(4pt*f)
    text(size:16pt,font:zh-sans)[附件3]
    v(98pt*f)
    align(center,text(font:zh-serif,size:24pt,weight:"bold")[山东医药大学校级教学改革与研究立项项目])
    v(58pt*f)
    align(center,text(font:zh-serif,size:36pt,tracking:8pt,weight:"bold")[结题报告书])
    v(98pt*f)
    for (i,(k,x)) in (([项目名称],meta.title),([项目编号],p("project_no")),([项目主持人],who(lead)),([所在单位],unit(lead)),([联系电话],p("telephone")),([E—mail],p("email"))).enumerate() {
      grid(columns:(140pt,1fr),align:(center,left),
        text(size:if i==0 {16pt}else{14pt},weight:if i==0 {"bold"}else{"regular"},k),
        if x==none or x=="" {if i in (1,3,4) {line(3.1pt)}}else{safe(x,328pt)},
      )
      v((if i==0 {15pt}else if i==1 {13pt}else{21pt})*f)
    }
    v(101pt*f)
    align(center,text(font:zh-kai,size:16pt)[山东医药大学教务处])
    v(7pt*f)
    align(center,text(size:10.5pt,if g("cover_date")=="" {[2026 年 12 月]}else{g("cover_date")}))
  }
  context {
    let fit(l:0.0,r:1.0,n:9)={
      let m=(l+r)/2
      if n==0 {l}else if measure(block(width:482pt,cover(m))).height < 727pt {fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}
    }
    cover(fit())
  }
  pagebreak(weak:true)
  v(29pt)
  let profiles=parse(p("member_profiles"))
  let members=if a.len()==0 {range(6).map(i=>())}else{a.enumerate().map(((i,x))=>{
    let f=profiles.at(i,default:())
    (who(x),at(f,0),at(f,1),unit(x),at(f,2))
  })}
  let label="项目组人员情况".clusters()
  table(columns:widths,stroke:.6pt,align:center+horizon,inset:(x:4pt,top:2pt,bottom:6.5pt),
    table.header(repeat:true,[项],vrow(25pt,[姓名]),[职称],[学历],[所在单位],[项目中的分工]),
    ..(members+range(calc.max(0,6 - members.len())).map(i=>())).enumerate().map(((i,v))=>(
     vrow(24pt,label.at(i+1,default:"")),..range(5).map(j=>safe(at(v,j),widths.at(j+1)-8pt)),
    )).flatten(),
  )
  let choose(k,x)={
    let mark=if g(k)=="yes" {[√]}else{[]}
    box(width:12pt,height:11pt,baseline:1pt,stroke:.55pt,align(center,text(size:9pt,mark)))
    h(3pt)
    x
  }
  let pwidth=453pt
  let items={
   grid(columns:(1.2fr,0.6fr,1fr),row-gutter:6pt,
     choose("result_report",[项目研究报告]),choose("result_article",[论文]),choose("result_book",[专著（教材）]),
     choose("result_courseware",[多媒体教学课件]),choose("result_other",[其它]),[] )
   if g("result_other")=="yes" {linebreak();safe(g("other_result"),438pt)}
   block(above:4pt,below:4pt,text(size:12pt)[（注：请在相应成果复选框内打“√”，其它请具体说明）])
  }
  let mixed(label,areas)={
    table(columns:(28.2pt,1fr),stroke:.6pt,align:(center+horizon,left+top),inset:0pt,
      table.cell(breakable:true,tv(label)),
      table.cell(breakable:true,{for area in areas {frame(area)}}),
    )
  }
  mixed("项目成果材料",(
    items,
    written(pwidth,91pt,{[发表的论文（名称、刊物名称、期号、出版时间，论文、奖励证书的复印件附后）];if not b {ss("articles")}}),
    written(pwidth,109pt,{[出版的专著名称、出版社、出版时间（原件1份）];if not b {ss("books")}}),
    written(pwidth,134pt,{[项目的获奖（请将相关证明材料附后）];if not b {ss("awards")}}),
  ))
  pagebreak(weak:true)
  mixed("经费使用情况",(
    written(pwidth,186pt,{
     [经费使用情况（总额、图书资料费、数据采集费、调研差旅费、设备购置和使用费、会议费、咨询费等、余额，根据财务系统实际情况填写）]
     if not b {ss("funding");v(58pt);align(right,pad(right:90pt,[项目负责人（签章）：]));v(23pt);align(right,pad(right:102pt,[年　月　日]))}
    }),
  ))
  pagebreak(weak:true)
  let w=461pt
  frame(written(w,663pt,{
    block(sticky:true,[研究工作总结简介（研究的重点和难点；任务完成情况；主要改革成果和实践效果；特色及创新点；成果水平和实际推广应用价值等）])
    ss("body")
    if slots.at("bibliography",default:none) not in (none,[]) {render-bib(slots.bibliography)}
  }))
  if not b {
    pagebreak(weak:true)
    let experts=parse(p("experts"))
    let expert-l="专家组成员名单".clusters()
    let ew=(58.4pt,81pt,98pt,98pt,145.5pt)
    table(columns:ew,stroke:.6pt,inset:(x:4pt,top:4pt,bottom:6.5pt),align:center+horizon,
     table.header(repeat:true,[专],vrow(25pt,[姓名]),[学科专业],[专业技术职务],[签字]),
     ..(experts+range(calc.max(0,6 - experts.len())).map(i=>())).enumerate().map(((i,q))=>(
        vrow(32pt,expert-l.at(i+1,default:"")),
        ..range(3).map(j=>safe(at(q,j),ew.at(j+1)-8pt)),[],
     )).flatten(),
    )
    frame({text(size:12pt)[备注：不少于5人，副高以上职称，有项目研究相关的学科背景。];v(1pt)})
    frame(written(w,265pt,{
      [专家组评审意见（研究报告、主要成果、创新点及对教育教学改革的应用或影响情况）：]
      v(171pt)
      align(right,pad(right:106pt,[专家组组长签字：]))
      v(13pt)
      align(right,pad(right:70pt,[年　月　日]))
    }))
    frame(written(w,108pt,[#metadata(none)<sdmpu-org>项目承担单位对项目研究及管理工作的评价：]))
    context {if locate(<sdmpu-org>).position().y>500pt {pagebreak(weak:true)}}
    frame(block(width:100%,height:270pt,{
      v(188pt)
      align(center,[学院负责人（签章）：　　　　　　 学院公章：])
      v(41pt)
      align(right,pad(right:84pt,[年　月　日]))
    }))
    frame(block(width:100%,height:378pt,breakable:false,{
      [学校管理部门意见：]
      v(250pt)
      align(center,[负责人（签章）：　　　　　　　　　 公章：])
      v(35pt)
      align(right,pad(right:48pt,[年　月　日]))
    }))
  }
}


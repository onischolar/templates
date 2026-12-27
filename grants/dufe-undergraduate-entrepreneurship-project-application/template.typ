#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let all=if blind {()} else {meta.at("authors",default:())}
  let aa=all.slice(0,calc.min(5,all.len()))
  let a=aa.at(0,default:(:))
  let get(k)=meta.at(k,default:"")
  let kind=if get("project_kind")=="practice"{[创业实践项目]}else{[创业训练项目]}
  let priv(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  let exists(v)=v not in ("",none,[],())
  let name(a)=a.at("name",default:"")
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).dedup().join("；")
  let tx(n,c,bold:false,font:zh-sans)=text(font:font,size:n,weight:if bold{"bold"}else{"regular"},top-edge:n,bottom-edge:0pt,c)
  let rule(x)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:2pt),tx(15pt,if exists(x){x}else{[ ]},bold:true))
  let rows(s)=s.split("；").map(r=>r.split("｜"))
  let ad=rows(priv("student_details"))
  let advisers=rows(priv("adviser_details"))
  let take(a,i)=a.at(i,default:"")
  let rowHeight(y,x)=grid(columns:(0pt,1fr),align:horizon,box(height:y),x)
  let cell(i,x)=table.cell(colspan:i,x)
  let section(t,c,min:0pt)=block(width:100%,breakable:true,stroke:.7pt,above:0pt,below:0pt,inset:(x:5.5pt,y:5.5pt),{
    block(sticky:true,below:8.8pt,tx(10.5pt,t,bold:true))
    if min > 0pt{
      context {
        let h=measure(block(width:423pt,c)).height
        c
        if h < min{v(min - h)}
      }
    } else {c}
  })
  set document(title:meta.title,author:aa.map(name))
  set text(font:zh-sans,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:8.8pt,spacing:8.8pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:8.8pt,below:8.8pt)
  show heading: set text(size:10.5pt)
  show figure:set block(above:19.3pt,below:19.3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set table(stroke:.55pt,inset:(x:3pt,y:4pt))
  set footnote(numbering:"1")
  {
    set page(paper:"a4",margin:(left:84.2pt,right:76.4pt,top:91.6pt,bottom:102pt))
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    move(dx: -3.9pt,align(center,tx(26pt,[东北财经大学],bold:true)))
    v(36.4pt)
    move(dx: -3.9pt,align(center,tx(26pt,[大学生创新创业训练计划项目],bold:true)))
    v(36.4pt)
    move(dx: -3.9pt,align(center,tx(26pt,[申　报　书],bold:true)))
    context {
      let u=if exists(priv("college")){priv("college")}else{unit(a)}
      let wide=measure(tx(15pt,meta.title,bold:true)).width > 233pt or measure(tx(15pt,u,bold:true)).width > 233pt
      v(if wide{128pt}else{196pt})
      for (label,value) in (([项 目 名 称：],meta.title),([项 目 类 别：],kind),([项 目 负 责 人：],name(a)),([负责人所在学院：],u)){
        pad(left:31.8pt,right:48pt,grid(columns:(124pt,1fr),align:left+horizon,tx(15pt,label,bold:true),rule(value)))
        v(if wide{18pt}else{27pt})
      }
    }
    v(1fr)
    move(dx: -3.9pt,align(center,tx(14pt,[东北财经大学创新创业学院制])))
  }
  {
    set page(paper:"a4",margin:(left:84.2pt,right:76.4pt,top:72pt,bottom:80pt),footer-descent:28%,footer:align(center,tx(9pt,context counter(page).display("1"),font:latin-serif)))
    counter(page).update(1)
    v(17pt)
    table(columns:(82pt,1fr),align:center+horizon,
      rowHeight(28pt,[项目名称]),meta.title,
      rowHeight(22pt,[项目所属专业]),get("subject"),
      rowHeight(15pt,[项目来源]),get("origin"),
      rowHeight(20pt,[项目申报方式]),[ #get("route") #if exists(priv("team_name")){[（#priv("team_name")）]} ])
    table(columns:(23pt,61pt,53pt,61pt,60pt,64pt,112pt),align:center+horizon,
      table.header([],rowHeight(14pt,[学号]),[姓名],[学院],[专业],[手机号],[邮箱]),
      ..range(5).map(i=>{
        let au=aa.at(i,default:(:))
        let d=ad.at(i,default:())
        (rowHeight(24pt,if i==0{[负责人]}else if i==1{[项目组成员]}else{[]}),take(d,0),name(au),if take(d,1)!=""{take(d,1)}else{unit(au)},take(d,2),take(d,3),if take(d,4)!=""{take(d,4)}else{au.at("email",default:"")})
      }).flatten())
    table(columns:(23pt,61pt,53pt,80pt,58pt,58pt,101pt),align:center+horizon,
      table.header([],rowHeight(22pt,[工号]),[姓名],[部门或工作单位],[职称],[职务],[手机号]),
      ..range(3).map(i=>{
        let r=advisers.at(i,default:())
        (rowHeight(17pt,if i==0{[指导教师]}else{[]}),take(r,0),take(r,1),take(r,2),take(r,3),take(r,4),take(r,5))
      }).flatten())
    section([项目简介（500 字以内）],slot("abstract"),min:55pt)
    pagebreak(weak:true)
    section([一、项目的基本情况及创新内容],slots.body,min:160pt)
    section([二、创业团队介绍],slot("team-background"),min:160pt)
    pagebreak(weak:true)
    section([三、行业及市场前景],slot("industry-and-market"),min:272pt)
    section([四、产品制造或服务创新],slot("product-and-service"),min:272pt)
    pagebreak(weak:true)
    section([五、项目投资预算及融资计划],slot("investment-plan"),min:170pt)
    section([六、项目运营模式],slot("operations"),min:170pt)
    section([七、项目风险预测及应对措施],slot("risks"),min:170pt)
    pagebreak(weak:true)
    section([八、财务预测],slot("financial-forecast"),min:240pt)
    if exists(slot("bibliography")){render-bib(slot("bibliography"))}
  }
}

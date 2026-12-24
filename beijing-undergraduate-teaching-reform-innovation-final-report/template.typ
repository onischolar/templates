#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let v0(k)=meta.at(k,default:none)
  let val(k)=if v0(k)==none {""}else {v0(k)}
  let pv(k)=if named {val(k)}else {""}
  let body(k)=slots.at(k,default:none)
  let pr(k)=if named {body(k)}else {none}
  let has(x)=x not in (none,"",[],[ ])
  let persons=if named {meta.authors.map(a=>a.name)}else {()}
  let lead=if named {if has(pv("lead")) {pv("lead")}else {persons.at(0,default:"")}}else {""}
  let sg=latin-serif+zh-serif
  let fs=zh-fangsong+latin-serif
  let he=zh-strong
  let dim=(x:90pt,y:72pt)
  let lt(x)=text(sg,size:12pt,x)
  let tx(a,x,font:sg,bold:false)=text(font:font,size:a,top-edge:a,bottom-edge:0pt,weight:if bold {"bold"}else {"regular"},x)
  let ct(a,x,font:sg,bold:false)=align(center,tx(a,x,font:font,bold:bold))
  let br()=pagebreak(weak:true)
  let head=none
  set document(title:meta.title,author:persons)
  set page(paper:"a4",margin:dim,header:head,footer:none)
  set text(font:sg,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let cover(x,k)=grid(columns:(112pt,1fr),align:right+bottom,column-gutter:6pt,tx(18pt,x,font:fs),
    block(width:100%,above:0pt,below:0pt,inset:(bottom:3pt),stroke:(bottom:.6pt),if has(k) {align(left,tx(18pt,k,font:fs))}else {[#h(1pt)]}))
  context {
  let cover-body(reduction:0pt)={
  let hint=measure(block(width:203pt,tx(18pt,meta.title,font:fs))).height
  let stretch=calc.max(0pt,hint - 21pt)
  v(calc.max(21pt,45pt - stretch*.2))
  pad(left:246pt,tx(14pt,[编号：#h(2pt)#pv("project_no")],font:he,bold:true))
  v(95pt - reduction*.40)
  ct(22pt,[北京高等教育“本科教学改革创新项目”],font:he)
  v(76pt - reduction*.35)
  ct(38pt,[结题报告书],bold:true)
  {
    let wide=203pt
    let extra=calc.max(0pt,measure(block(width:wide,tx(18pt,meta.title,font:fs))).height - 18pt)
    v(calc.max(8pt,calc.max(25pt,91pt - extra*.7) - reduction*.25))
    pad(x:if stretch>90pt {35pt}else {50pt},{
      cover([项目名称],meta.title);v(23pt)
      cover([项目负责人],lead);v(23pt)
      cover([项目类别],val("category_name"));v(23pt)
      cover([学校名称],pv("institution"))
    })
  }
  v(calc.max(17pt,56pt - stretch*.30))
  ct(16pt,[北京市教育委员会制],font:zh-kai)
  }
  let overflow=calc.max(0pt, measure(block(width:415.28pt,above:0pt,below:0pt,cover-body())).height - 695pt)
  cover-body(reduction:overflow)
  }
  br()
  let rules=(x,y)=>.5pt
  let small(x)=tx(11pt,x,font:sg)
  let wid=436pt
  let hcell(x,min:29pt,w:1,a:center)=table.cell(colspan:w,align:a+horizon,
    grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),small(x),box(width:0pt,height:calc.max(1pt,min - 8pt))))
  let parse(k,n)=pv(k).split("\n").filter(x=>x!="").map(x=>{
    let row=x.split("｜")
    range(n).map(i=>row.at(i,default:""))
  })
  let listed=parse("members",5)
  let members=if listed.len()>0 {listed}else {persons.filter(x=>x!=lead).map(x=>(x,"","","",""))}
  let groups=(1366,1076,1654,1220,1461,1943).map(x=>x*1fr)
  let mem(i)=members.at(i,default:("","","","","")).map(x=>hcell(x,min:28pt))
  let mini=calc.max(6,calc.min(12,members.len()))
  let mlabel=table.cell(rowspan:mini,align:center+horizon,[项目组#linebreak()成员情况])
  let profile=if has(val("started")) {val("started")}else {[　年　月]}
  let terminal=if has(val("completed")) {val("completed")}else {[　年　月]}
  let names=(pv("lead_title"),pv("lead_position"),pv("lead_major"),pv("lead_phone"))
  let desc=(([研究论文#linebreak()（公开发表, 省市#linebreak()以上学术会议）],"papers","papers_count",130pt),([研究报告],"reports","reports_count",112.5pt),([其他],"other","other_count",100pt))
  let info(table-content)=align(center,block(width:wid,above:0pt,below:0pt,table-content))
  info(table(columns:groups,stroke:rules,inset:(x:3.5pt,y:4pt),align:center+horizon,
    table.cell(rowspan:2,align:center+horizon,[项目负责#linebreak()人情况]),
    ..([姓名],[职称],[职务],[专业],[电话]).map(x=>hcell(x,min:36pt)),
    ..(lead,..names).map(x=>hcell(x)),
    mlabel,..range(mini).map(mem).flatten()))
  if members.len()>mini {
    info(table(columns:groups,stroke:rules,inset:(x:3.5pt,y:4pt),align:center+horizon,
      table.header([项目组成员情况],[姓名],[职称],[职务],[专业],[电话],repeat:true),
      ..range(mini,members.len()).map(i=>([],..mem(i))).flatten()))
  }
  info(table(columns:groups,stroke:rules,inset:(x:3.5pt,y:4pt),align:center+horizon,
    hcell([项目研究#linebreak()起止时间],min:51pt),table.cell(colspan:5,grid(columns:(1fr,1fr),align:center, [起始：#profile],[完成：#terminal])),
    hcell([项目成果形式],w:2),hcell([名称],w:3),hcell([数量]),
    ..desc.map(x=>{
      let content=pr(x.at(1));let h=x.last()
      (table.cell(colspan:2,x.first()),
       table.cell(colspan:3,align:left+top,block(above:0pt,below:0pt,if has(content) {align(left,content)}else {v(h - 8pt)})),
       hcell(val(x.at(2))))
    }).flatten()))
  br()
  let linehead(h,a:left)=block(width:100%,above:0pt,below:0pt,sticky:true,stroke:.5pt,inset:(x:6pt,y:5pt),align(a,tx(15pt,h)))
  let entry(x,min:0pt,sign:none)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:(left:.5pt,right:.5pt,bottom:.5pt),
    inset:5pt,{
      if has(x) {
        align(left,x)
        context {
          let xt=measure(block(width:wid - 10pt,above:0pt,below:0pt,x)).height
          if xt < min {v(min - xt)}
        }
      }else {v(min)}
      if sign!=none {v(12pt);align(right,sign)}
    })
  let compact(h,x,min:0pt,centered:false,sign:none)={
    linehead(h,a:if centered {center}else {left})
    entry(x,min:min,sign:sign)
  }
  let boxgroup(f)=align(center,block(width:wid,above:0pt,below:0pt,breakable:true,f))
  let a1=body("abstract")
  let a2=body("body")
  let refs=slots.bib_entries
  let work=[
    #a2
    #if slots.bibliography not in (none,[],[ ]) {v(9pt);slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:refs)}
  ]
  boxgroup({
    compact([一、项目主要内容（1000字以内）],a1,min:250pt)
    compact([二、研究的重点和难点，主要改革成果和创新点（1500字以内）],if has(a2) or slots.bibliography not in (none,[],[ ]) {work}else {none},min:340pt)
  })
  br()
  boxgroup({
    compact([三、项目实际推广应用情况（500字以内）],body("promotion"),min:250pt)
    compact([专家鉴定意见（1000字以内）],pr("expert-opinion"),min:232pt,centered:true,sign:[专家组组长（签字）：#h(44pt)#linebreak()年　　　月　　　日])
  })
  br()
  let experts=parse("experts",3)
  let exp=range(calc.max(3,experts.len())).map(i=>{
    let x=experts.at(i,default:("","",""))
    (hcell(str(i+1),min:39pt),..x.map(y=>hcell(y,min:39pt)),hcell([],min:39pt))
  })
  info(table(columns:(820,1141,2153,2199,2153).map(x=>x*1fr),inset:(x:3.5pt,y:4pt),stroke:rules,align:center+horizon,
    table.header(hcell([专家组名单],w:5,min:39pt),..([编号],[姓名],[单位],[职称职务],[签名]).map(x=>hcell(x,min:39pt)),repeat:true),..exp.flatten()))
  boxgroup({
    compact([项目主持学校意见（100字以内）],pr("school-opinion"),min:375pt,centered:true,sign:[学校名称（盖章）#h(42pt)#linebreak()年　　　月　　　日])
  })
  br()
  boxgroup({
    compact([项目主管部门意见（100字以内）],pr("authority-opinion"),min:245pt,centered:true,sign:[北京市教育委员会（盖章）#h(24pt)#linebreak()年　　　月　　　日])
  })
}

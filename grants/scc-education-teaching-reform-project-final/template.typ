#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let lead=authors.at(0,default:(:))
  let n(a)=a.at("name",default:"")
  let get(k)={let z=meta.at(k,default:"");if z==none{""}else{str(z)}}
  let private(k)=if blind{""}else{get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let rows(s)=s.replace("；",";").split(";").filter(a=>a!="").map(split)
  let idx(a,i)=a.at(i,default:"")
  let person=rows(private("people"))
  let amounts=split(private("funding"))
  let costs=rows(private("costs"))
  let s(k)=slots.at(k,default:[])
  let safe(x,w)=context {
    let r=if x==none{""}else{str(x)}
    for m in r.matches(regex("[!-~]+|[^!-~]+")){
      let v=m.text
      if v.match(regex("^[!-~]+$"))==none or measure(text(v)).width<=w {text(v)}
      else {
        let b=""
        for c in v.clusters(){if b!="" and measure(text(b+c)).width>w{text(b);linebreak();b=c}else{b+=c}}
        text(b)
      }
    }
  }
  let kai(x)=text(font:zh-kai,x)
  let mincell(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let rule(x)=box(width:x,height:.5pt,baseline:-1pt,fill:black)
  let covrow(a,x)=grid(columns:(101pt,1fr),align:(left,left),text(weight:"bold",a),if x=="" {rule(271pt)}else{block(width:271pt,below:0pt,above:0pt,stroke:(bottom:.45pt),safe(x,267pt))})
  set document(title:meta.title,author:authors.map(n))
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),footer-descent:40%,footer:context align(center,text(font:zh-serif,size:12pt,numbering("1",counter(page).get().first()))))
  set text(font:zh-fangsong,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:11.4pt,spacing:11.4pt)
  let dept=if private("department")!=""{private("department")}else{lead.at("affiliation_list",default:()).map(x=>x.name).join("；")}
  let cover(q)={
    v(90pt*q)
    set text(font:zh-kai)
    align(center,text(size:36pt,weight:"bold")[苏州百年职业学院])
    v(24pt*q)
    align(center,text(size:36pt,weight:"bold")[校级科研项目结题报告书])
    v(113pt*q)
    pad(left:31pt,right:12pt,{
      set text(size:16pt)
      for (a,x) in (([项目名称],meta.title),([所属部门],dept),([项目负责人],n(lead)),([项目编号],private("project_id")),([结项时间],private("final_date"))){
        covrow(a,x);v(15pt*q)
      }
    })
    v(24pt*q)
    align(center,text(size:14pt,weight:"bold")[苏州百年职业学院发展规划与科技部（新时代职业教育研究中心）制])
    v(8pt*q)
    align(center,text(size:14pt,weight:"bold")[2026年10月])
  }
  context {
    let fit(l:0.0,r:1.0,n:8)={let q=(l+r)/2;if n==0 {l}else if measure(block(width:415pt,cover(q))).height<=687pt {fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
    cover(fit())
  }
  pagebreak(weak:true)
  let col=(51pt,72pt,64pt,67pt,64pt,1fr)
  let pcells(a,i,label,h)={
    let d=idx(person,i)
    let d=if d==""{()}else{d}
    (kai(text(weight:"bold",label)),mincell(h,safe(n(a),61pt)),safe(idx(d,0),53pt),safe(idx(d,1),56pt),safe(idx(d,2),53pt),safe(idx(d,3),78pt))
  }
  let members=authors.slice(calc.min(1,authors.len()))
  let vertical=body=>stack(dir:ttb,spacing:1pt,..body.clusters().map(c=>kai(text(weight:"bold",c))))
  let people-cells=if members.len()<=4 {
    let b=()
    for i in range(4){
      let x=pcells(members.at(i,default:(:)),i+1,[],54pt)
      if i==0 {b.push(table.cell(rowspan:4,align:center+horizon,vertical("主要参加人情况")))}
      b+=x.slice(1)
    }
    b
  }else{
    members.enumerate().map(((i,a))=>pcells(a,i+1,if i==0{[主要参加人情况]}else{[]},54pt)).flatten()
  }
  table(columns:col,align:center+horizon,stroke:.5pt,inset:(x:5.4pt,y:3pt),
    table.header(..([项目成员],[姓名],[职称],[职务],[专业],[电话]).map(x=>mincell(42pt,kai(text(weight:"bold",x))))),
    ..pcells(lead,0,[负责人情况],54pt),..people-cells)
  v(6pt)
  let emph(x)=text(weight:"bold",x)
  let funding-head=(
    [学校下拨经费(元)：],[二级单位支持经费（元）：],[自筹经费（元）：],
  )
  let amounts-frame=stack(dir:ttb,spacing:3pt,..funding-head.enumerate().map(((i,k))=>[ #k#safe(idx(amounts,i),151pt)]))
  table(columns:(122pt,83pt,49pt,1fr),align:center+horizon,stroke:.5pt,inset:(x:5.4pt,y:4pt),
    emph[经费概况],table.cell(colspan:3,align:left,emph(amounts-frame)))
  let bills=range(calc.max(5,costs.len())).map(i=>{
    let x=idx(costs,i)
    let x=if x==""{()}else{x}
    (mincell(21pt,safe(idx(x,0),120pt)),safe(idx(x,1),146pt))
  })
  table(columns:(122pt,132pt,1fr),align:center+horizon,stroke:.5pt,inset:(x:5.4pt,y:4pt),
    ..(if bills.len()==5 {
      (table.cell(rowspan:6,emph[费用使用情况]),emph[支出科目],emph[金额])+bills.flatten()
    }else{
      (table.header(emph[费用使用情况],emph[支出科目],emph[金额]),)+bills.map(c=>([],)+c).flatten()
    }),
    table.cell(colspan:3,grid(columns:(1fr,1fr),align:left,emph[项目计划完成时间：#safe(private("plan_date"),100pt)],emph[项目实际完成时间：#safe(private("actual_date"),100pt)])))
  v(8pt)
  let approver(x)=align(right,stack(dir:ttb,spacing:8pt,x,[年　　 月　　 日]))
  let frame(x)=block(width:100%,inset:6pt,stroke:.5pt,above:0pt,below:0pt,breakable:true,x)
  let room(h,x)=context {let y=measure(block(width:403pt,x)).height;x;if y < h{v(h - y)}}
  let refs=slots.at("bib_entries",default:())
  let content={
    s("body")
    s("conclusion")
    if slots.bibliography not in (none,[]) {render-bib(slots.bibliography)}
    s("attachments")
  }
  frame({
    block(sticky:true,kai(emph[研究工作总结简介（研究的重点和难点；任务完成情况<注明成果具体形式等>；主要改革成果和实践效果；成果水平和实际推广应用价值；项目进一步实施方案等，表格篇幅可自行加页扩展）]))
    v(12pt)
    room(406pt,content)
    block(breakable:false,approver(kai[项目负责人签字：]))
  })
  let sign(title,height,mark)=block(breakable:false,above:0pt,below:0pt,frame({
    align(center,kai(text(size:16pt,weight:"bold",title)));v(5pt);line(length:100%,stroke:.5pt);v(height);kai(approver(mark))
  }))
  sign([所属部门意见],114pt,stack(dir:ttb,spacing:8pt,[所属部门负责人签字：],[（所属部门盖章）]))
  sign([鉴定专家组意见],182pt,[专家组组长签字：])
  sign([学校管理意见],100pt,stack(dir:ttb,spacing:8pt,[负责人签字：],[（发展规划与科技部（新时代职业教育研究中心）章）]))
}

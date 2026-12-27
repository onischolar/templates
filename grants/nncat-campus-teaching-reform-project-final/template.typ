#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let b=meta.is_blind
  let a=if b {()}else{meta.authors}
  let lead=a.at(0,default:(:))
  let who(x)=x.at("name",default:"")
  let get(k)={let x=meta.at(k,default:"");if x==none {""}else{str(x)}}
  let p(k)=if b {""}else{get(k)}
  let unit(x)=x.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let split(x)=x.replace("｜","|").split("|")
  let list(x)=x.split(";").filter(q=>q!="").map(split)
  let at(xs,i)=xs.at(i,default:"")
  let sec(k)=slots.at(k,default:[])
  let safe(x,w)=context {
    let t=if x==none {""}else{str(x)}
    for m in t.matches(regex("[!-~]+|[^!-~]+")){
      let z=m.text
      if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w {text(z)}
      else {
        let row=""
        for c in z.clusters(){if row!="" and measure(text(row+c)).width>w{text(row);linebreak();row=c}else{row+=c}}
        text(row)
      }
    }
  }
  let td(n,x)=table.cell(colspan:n,x)
  let row(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let line(w)=box(width:w,height:.58pt,baseline:-2pt,fill:black)
  let field(x,w)=if x==none or x=="" {line(w)}else{underline(safe(x,w))}
  let frame(x,br:true)=block(width:100%,inset:5.5pt,stroke:.55pt,breakable:br,above:0pt,below:0pt,x)
  let room(h,x)=context {let z=measure(block(width:404pt,x)).height;x;if z < h {v(h - z)}}
  let h(t)=block(sticky:true,above:0pt,below:13pt,pad(left:15pt,text(font:zh-sans,size:15pt,t)))
  set document(title:meta.title,author:a.map(who))
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt))
  set text(font:zh-fangsong,size:13pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,justify:false)
  let contact=split(p("contact"))
  let cover(f)={
   v(32pt*f)
   {set text(size:12pt);block(width:162pt,table(columns:(63pt,99pt),stroke:.62pt,inset:3pt,align:center+horizon,row(24pt,[课题编号]),safe(p("project_no"),90pt)))}
   v(80pt*f)
   align(left,text(font:zh-sans,size:25.6pt,weight:"bold")[南昌应用技术师范学院教学改革研究])
   v(35pt*f)
   align(left,text(font:zh-sans,size:25.6pt,weight:"bold")[课题])
   v(40pt*f)
   align(center,text(font:zh-sans,size:36pt)[结题鉴定表])
   v(83pt*f)
   set text(size:18pt)
   for (x,vv) in (([课 题 名 称：],meta.title),([课题主持人：],who(lead)),([所 在 部 门：],unit(lead)),([通 讯 地 址：],at(contact,0)),([联 系 电 话：],at(contact,1)),([电 子 信 箱：],at(contact,2)),([填 表 日 期：],p("fill_date"))) {
     grid(columns:(151pt,1fr),align:(right,left),x,if vv==none or vv=="" {[#box(width:0pt,height:18pt)#line(218pt)]}else{field(vv,255pt)})
     v(16pt*f)
   }
   v(24pt*f)
   align(center,[教务处制])
  }
  context {
   let fit(l:0.0,r:1.0,n:10)={
    let q=(l+r)/2
    if n==0 {l}else if measure(block(width:415pt,cover(q))).height < 694pt {fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}
   }
   cover(fit())
  }
  pagebreak(weak:true)
  v(200pt)
  align(center,text(font:zh-sans,size:18pt,tracking:3pt)[填表说明])
  v(30pt)
  {
   set text(size:16pt)
   set par(leading:15.2pt,spacing:15.2pt,first-line-indent:2em)
   for x in (
    [1．填写此表时，不要减少栏目、改变内容，内容简明扼要。如因篇幅原因需对表格进行调整时，应当以“整页设计”为原则。],
    [2．此表一式三份，学校课题管理部门、教学单位及课题组各一份。办理结题时，此表一式三份报学校课题管理部门。],
    [3．计划完成时间：按《申报书》的计划时间填写。],
    [4．成果形式：指研究报告（必备）、调研报告、实验报告、教改方案、教学计划、教学大纲、课程标准、讲义、实验指导书、教材（含实训教材）、教学课件、教学软件、著作、论文等。],
    [5．经费支出情况：包括图书资料费、国内调查费、计算机使用费、文印费、小型会议费等。],
   ) {par(x)}
  }
  pagebreak(weak:true)
  h([一、基本情况])
  let ends=split(get("dates"));let records=list(p("members"))
  table(columns:(116pt,94pt,110pt,108pt),stroke:.55pt,align:center+horizon,inset:(x:4pt,top:4pt,bottom:6.5pt),
   row(32pt,[课题名称]),td(3,safe(meta.title,305pt)),
   row(32pt,[计划完成时间]),if at(ends,0)=="" {[年　月]}else{safe(at(ends,0),84pt)},
   [实际完成时间],if at(ends,1)=="" {[年　月]}else{safe(at(ends,1),98pt)},
  )
  let data=a+range(calc.max(0,5 - a.len())).map(i=>(:))
  let lab=("课","题","主","要","研究","人员")
  table(columns:(34.9pt,44.2pt,83pt,59pt,116.9pt,90pt),stroke:.55pt,align:center+horizon,inset:(x:4pt,top:2pt,bottom:6pt),
   table.header(repeat:true,[课],row(43pt,[序号]),[姓 名],[职称],[实际承担和完成\ 的课题研究工作],[签 名]),
   ..data.enumerate().map(((i,x))=>{
    let q=records.at(i,default:())
    (row(29.5pt,lab.at(i+1,default:"")),str(i+1),safe(who(x),75pt),safe(at(q,0),50pt),safe(at(q,1),108pt),[])
   }).flatten(),
  )
  let money=split(p("amounts"))
  frame({text(size:12pt)[经费合计 #field(at(money,0),22pt) 元。其中，学校配套资助 #field(at(money,1),22pt) 元，其他自筹经费 #field(at(money,2),22pt) 元。];v(1pt)})
  frame(room(239pt,{block(sticky:true,[经费支出情况]);if not b {sec("funding")}}))
  pagebreak(weak:true)
  set text(size:12pt)
  h([二、研究成果（500字）])
  frame({
   room(282pt,{block(sticky:true,[1．成果形式（研究报告为必备）]);sec("forms")})
   room(219pt,{block(sticky:true,[2．成果的主要观点与内容，实践效果或应用情况，社会影响等]);sec("body");if slots.at("bibliography",default:none) not in (none,[],[ ]) {render-bib(slots.bibliography)}})
   room(133pt,{block(sticky:true,[3.是否符合免结题答辩条件]);if not b {sec("exemption")}})
  })
  if not b {
   pagebreak(weak:true)
   h([三、专家鉴定意见#text(size:12pt)[（此页务必打印到完整一页，不可分开）]])
   frame(br:false,{
    text(size:10.5pt)[（对课题研究的任务、目标、方法，研究成果水平、实践效果、推广价值等进行评价。可另附页。）]
    v(186pt)
    pad(left:115pt,[专家组组长签名：])
    v(43pt)
    table(columns:(45pt,45pt,1fr),inset:3pt,stroke:.55pt,row(25pt,[等级]),[],align(right,pad(right:74pt,[年　　月　　日])))
   })
   v(13pt)
   h([四、专家组成员名单])
   let xs=list(p("experts"))
   let ex=xs+range(calc.max(0,5 - xs.len())).map(i=>())
   table(columns:(59.4pt,68.7pt,59.4pt,134.2pt,106.3pt),stroke:.55pt,align:center+horizon,inset:(x:4pt,top:4pt,bottom:6.5pt),
    table.header(repeat:true,row(25pt,[专家组]),[姓 名],[职　称],[单　位],[签　名]),
    ..ex.enumerate().map(((i,x))=>(row(33pt,if i==0 {[组长]}else if i==1 {[成]}else if i==3 {[员]}),safe(at(x,0),58pt),safe(at(x,1),50pt),safe(at(x,2),122pt),[])).flatten(),
   )
   pagebreak(weak:true)
   h([五、所在学校审核意见#text(size:12pt)[（此页务必打印到完整一页，不可分开）]])
   frame(br:false,{
    text(size:15pt)[学校课题管理部门意见]
    v(200pt)
    align(right,pad(right:76pt,[（盖　　章）]))
    v(20pt)
    pad(left:112pt,[年　　月　　日])
   })
   v(8pt)
   h([六、学校审定意见])
   frame(br:false,{
    v(215pt)
    pad(left:112pt,[（盖　　章）])
    v(21pt)
    pad(left:114pt,[年　　月　　日])
    v(20pt)
   })
  }
}


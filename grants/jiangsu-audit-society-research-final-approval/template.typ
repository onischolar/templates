#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:10.5pt)
  let blind=meta.is_blind
  let get(k)={let v=meta.at(k,default:"");if v==none {""} else {v}}
  let p(k)=if blind {""} else {get(k)}
  let slot(k)=slots.at(k,default:[])
  let split(s)=s.replace("｜","|").split("|")
  let rows(k)=get(k).split("\n").filter(a=>a!="").map(split)
  let at(r,i)=r.at(i,default:"")
  let people=if blind {()} else {meta.authors}
  let lead=people.at(0,default:(:)).at("name",default:"")
  let edge=.55pt
  let br()=pagebreak(weak:true)
  set document(title:meta.title,author:people.map(a=>a.name))
  let folio=context {let x=counter(page).get().first();if x>1 {align(center,text(font:latin-serif,size:9pt,str(x)))}}
  set page(paper:"us-letter",margin:(left:89.9pt,right:68.5pt,top:63pt,bottom:83pt),header:none,footer:folio,footer-descent:26%)
  set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",overhang:false)
  set par(leading:8.8pt,spacing:8.8pt,justify:false)
  let wrap(s,w)=context {
    for m in (if s==none {""} else {s}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=m.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width <= w {text(t)} else {
        let r=""
        for c in t.clusters() {if r!="" and measure(text(r+c)).width > w {text(r);linebreak();r=c} else {r+=c}}
        text(r)
      }
    }
  }
  let clearance(t,blank,filled)=context {v(if measure(block(width:425pt,t)).height < 1pt {blank} else {filled})}
  let cell(t,h)=grid(columns:(0pt,1fr),align:center+horizon,box(height:calc.max(0pt,h)),t)
  let center-title(t,s:14pt,b:false)=block(width:100%,above:0pt,below:0pt,align(center,text(size:s,weight:if b {"bold"} else {"regular"},t)))
  let hd(t,s:15pt)=block(width:100%,sticky:true,above:0pt,below:12pt,text(size:s,weight:"bold",t))
  let frame(t,w,h,x:-5.4pt,hold:false)=context {
    let q=measure(block(width:w - 11pt,t)).height
    pad(left:x,block(width:w,above:0pt,below:0pt,breakable:not hold,stroke:edge,inset:5.5pt,
      {t;if q < h - 11pt {v(h - 11pt - q)}}))
  }
  let cover(f)={
    v(7.5pt)
    pad(left:278.5pt,block(above:0pt,below:0pt,table(columns:(72.3pt,81.5pt),stroke:edge,inset:3pt,align:center+horizon,
      cell(text(size:14pt)[课题编号],22.5pt),wrap(p("code"),72pt))))
    v(94pt*f)
    block(width:432.2pt,above:0pt,below:0pt,align(center,text(size:24pt,font:zh-sans)[江苏省审计学会研究课题结项审批书]))
    v(19pt*f);center-title([（2026—2027年度）],s:22pt)
    v(84pt*f)
    pad(left:15.8pt,{
      set text(size:15pt,font:zh-sans)
      for (x,y) in (([课题名称],meta.title),([课题负责人],lead),([工作单位],p("unit")),([填表日期],p("form_date"))) {
        grid(columns:(94pt,278pt),align:left+bottom,x,block(width:100%,above:0pt,below:0pt,stroke:(bottom:.5pt),{wrap(y,270pt);box(height:17.5pt)}));v(29pt*f)
      }
    })
    v(54pt*f);center-title([江苏省审计学会印制],s:14pt)
  }
  context {
    let fit(l:0.0,h:1.0,n:9)={
      let m=(l+h)/2
      if n==0 {l} else if measure(block(width:453.6pt,cover(m))).height < 629pt {fit(l:m,h:h,n:n - 1)} else {fit(l:l,h:m,n:n - 1)}
    }
    cover(fit())
  }
  let section(t)=block(width:100%,above:0pt,below:0pt,t)
  br();hd([一、课题概况]);v(13pt)
  {
    set text(size:10pt);set par(leading:8.4pt,spacing:8.4pt)
    let q=split(p("lead"))
    section(table(columns:(66.1pt,75.4pt,60.5pt,72.1pt,74.8pt,93.6pt),stroke:edge,inset:3pt,align:center+horizon,
      cell([课题名称],26.2pt),table.cell(colspan:5,wrap(meta.title,359pt)),
      cell([其他结项成#linebreak()果名称（规#linebreak()划、方案、指#linebreak()引等）],65pt),table.cell(colspan:5,wrap(get("other"),358pt)),
      cell([课题负责人],29.6pt),wrap(lead,67pt),[性别],wrap(at(q,0),64pt),[出生年月],wrap(at(q,1),84pt),
      cell([学历],29.6pt),wrap(at(q,2),67pt),[专业职称],wrap(at(q,3),65pt),[研究专长],wrap(at(q,4),85pt),
      cell([工作单位],29.6pt),table.cell(colspan:3,wrap(p("unit"),198pt)),[行政职务],wrap(at(q,5),85pt),
      cell([通讯地址],29.6pt),table.cell(colspan:3,wrap(at(q,6),198pt)),[邮政编码],wrap(at(q,7),85pt),
      cell([联系电话],29.6pt),table.cell(colspan:2,wrap(at(q,8),125pt)),[电子邮箱],table.cell(colspan:2,wrap(at(q,9),157pt))))
    block(width:442.5pt,above:0pt,below:0pt,stroke:edge,cell(text(size:10.5pt,weight:"bold")[课题组成员],45.5pt))
    let ws=(66.1pt,51pt,56.3pt,62.4pt,43.9pt,63.2pt,56.3pt,43.3pt)
    let mm=if people.len()>1 {people.slice(1)} else {()}

    let v=rows("members")
    section(table(columns:ws,stroke:edge,inset:3pt,align:center+horizon,
      table.header(repeat:true,cell([姓 名],38.6pt),[性别],[出生年月],[行政职务#linebreak()或职称],[学历],[研究专长],[工作单位],[签名]),
      ..range(calc.max(4,mm.len(),v.len())).map(i=>{
        let m=mm.at(i,default:(:));let j=v.at(i,default:())
        (cell(wrap(m.at("name",default:""),58pt),29.6pt),
          ..range(6).map(k=>wrap(if blind {""} else {at(j,k)},ws.at(k+1) - 7pt)),[])
      }).flatten()))
    let results=split(get("completion"))
    section(table(columns:(117.1pt,56.3pt,106.3pt,63.2pt,56.3pt,43.3pt),stroke:edge,inset:3pt,align:center+horizon,
      cell([预期成果形式],30.5pt),wrap(at(results,0),48pt),[最终成果形式],wrap(at(results,1),55pt),
      [字数#linebreak()（千字）],wrap(at(results,2),35pt),
      cell([计划完成时间],30.5pt),wrap(at(results,3),48pt),[实际完成时间],wrap(at(results,4),55pt),
      [申请结项#linebreak()时间],wrap(at(results,5),35pt)))
  }
  let d=[　　年　　月　　日]
  let rating=p("rating")
  let tick(k,t)=[#(if rating==k {[☑]} else {[□]})#t]
  br();hd([二、课题总结报告],s:12pt)
  frame({
    for q in ([1. 课题预期研究计划的执行情况。],[2. 课题成果的创新程度、内容特色和主要建树。],
      [3. 调研的总体情况、调研内容的特点和调研获得的主要成果。],[4. 课题成果对审计工作的应用价值。],
      [5. 成果存在的不足或欠缺，尚需深入研究的问题等。],[（限 3000 字以内）]) {q;parbreak()}
    line(length:100%,stroke:.35pt);v(4pt);slot("body")
    clearance(slot("body"),310pt,3pt)
    block(width:100%,breakable:false,above:0pt,below:0pt,{
      if not blind {align(center)[课题负责人签名：　　　　　#linebreak()#d];v(16pt)}
      align(right,text(weight:"bold")[（可另加页）])
      if not blind {
        v(15pt);center-title([课题完成情况自我评价#linebreak()（在相应栏目上划“√”）],s:10.5pt,b:true);v(10pt)
        table(columns:(108pt,108pt,108pt,108pt),stroke:edge,inset:3pt,align:center+horizon,
          cell(tick("excellent",[很好]),31pt),tick("good",[较好]),tick("fair",[一般]),tick("poor",[不好]))
      }
    })
  },442.8pt,601.8pt)
  let records(k,heads,w,n,header-height,rh,hidden)={
    let rr=rows(k);set text(size:10pt);set par(leading:9.3pt,spacing:9.3pt)
    section(table(columns:w,stroke:edge,inset:3pt,align:center+horizon,
      table.header(repeat:true,..heads.enumerate().map(((i,q))=>text(weight:"bold",if i==0 {cell(q,header-height - 6pt)} else {q}))),
      ..range(calc.max(n,rr.len())).map(i=>{
        let ro=rr.at(i,default:());range(w.len()).map(j=>{
          let s=if blind and j in hidden {""} else {at(ro,j)}
          let v=wrap(s,w.at(j) - 8pt)
          if j==0 {cell(v,rh - 6pt)} else {v}
        })
      }).flatten()))
  }
  br();hd([三、课题研究成果]);v(12pt)
  frame({
    center-title([主 要 阶 段 性 成 果],b:true);v(8pt)
    records("stage",([成　果　名　称],[成果#linebreak()形式],[字数#linebreak()（千字）],[第一作者],[发表#linebreak()时间],[发　表　单　位]),
      (157.4pt,35.4pt,49.7pt,56.7pt,37.1pt,106.4pt),5,45pt,33.7pt,(3,))
    v(7pt);center-title([最　终　成　果],b:true);v(8pt)
    records("results",([成　果　名　称],[成果#linebreak()形式],[卷册数],[字数#linebreak()（千字）],[第一#linebreak()作者],[完成发#linebreak()表时间],[发表单位#linebreak()（鉴定单位）]),
      (163.6pt,36.2pt,42.6pt,49.1pt,39.4pt,42.7pt,65pt),4,39.3pt,33.7pt,(4,))
    v(7pt);block(width:100%,above:0pt,below:0pt,breakable:false,{
    center-title([成　果　统　计],b:true);v(8pt)
    let quantities=split(get("quantities"));let word-counts=split(get("word_counts"))
    section(table(columns:(56.6pt,45.8pt,46.8pt,64.2pt,77.4pt,88.3pt,63.5pt),stroke:edge,inset:3pt,align:center+horizon,
      cell([成果形式],19pt),[专著],[论文],[研究报告],[业务指南],[软件数据库],[其　他],
      cell([部、篇数],25pt),..range(6).map(i=>wrap(at(quantities,i),36pt)),
      cell([字　数#linebreak()（千字）],31pt),..range(6).map(i=>wrap(at(word-counts,i),36pt))))
    } )
  },453.6pt,602.3pt,x:0pt)
  br();hd([四、课题最终成果简介])
  frame({
    for q in ([1．课题研究的主要目的和意义。],[2．研究成果的主要内容和重要观点及对策建议。],
      [3．调研的实际价值和对课题最终成果形成产生的作用。],
      [4．课题成果的应用价值，以及决策咨询转化效果（如获领导批示、审计业务部门采用等）。],
      [（限 3000 字以内）]) {q;parbreak()}
    line(length:100%,stroke:.35pt);v(4pt);slot("intro")
    if not blind {
      clearance(slot("intro"),252pt,3pt)
      block(width:100%,breakable:false,above:0pt,below:0pt,align(center)[课题负责人签名：　　　　　　　单位公章：　　　　　#linebreak()#d　　　　　　　　　#d])
    }
  },459.7pt,595.6pt)
  br()
  if not blind {
    hd([五、专家组审核意见],s:14pt)
    frame({text(weight:"bold",size:13pt)[主要内容提示：建议结项意见。];v(210pt);align(center)[负责人签名：　　　　　　#linebreak()#d]},455.4pt,301pt,x:-11.6pt,hold:true)
    v(15pt)
  }
  hd([六、备 注])
  frame({slot("remarks");if slots.at("bibliography",default:none) not in (none,[],[ ]) {render-bib(slots.bibliography)};slot("appendix")},460.2pt,246.5pt,x:-13.4pt)
}

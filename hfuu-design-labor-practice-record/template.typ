#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let p=(paper:"a4",margin:(x:20mm,top:16mm,bottom:22mm))
  let n=calc.floor(calc.min(10,calc.max(1,meta.at("record_count",default:10))))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let pb()=pagebreak(weak:true)
  let t(x,size:10.5pt,b:false)=text(x,font:sf,size:size,weight:if b{"bold"}else{"regular"})
  let title(x,size:16pt)=align(center,text(x,font:hf,size:size,weight:"bold"))
  let rule(x)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,t(x,size:14pt)))
  let folio=context align(center,t(counter(page).display("1"),size:9pt))
  set document(title:meta.title,author:names)
  set page(..p,header:none,footer:none)
  set text(font:sf,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  page(..p,header:none,footer:none,{
    v(32mm);title([合肥大学设计学院],size:36pt);v(16pt)
    title([劳动教育实践活动],size:36pt);v(16pt);title([登记手册],size:36pt)
    v(27mm)
    align(center,block(width:88mm,grid(columns:(22mm,1fr),row-gutter:13pt,align:left+bottom,
      t([专　业：],size:14pt),rule(g("major")),t([年　级：],size:14pt),rule(g("year")),
      t([班　级：],size:14pt),rule(if meta.is_blind{""}else{g("class_name")}),
      t([学　号：],size:14pt),rule(if meta.is_blind{""}else{g("student_id")}),t([姓　名：],size:14pt),rule(names.join("、")))))
    v(1fr);align(center,t([设计学院编制],size:14pt));v(12pt)
    align(center,t(if g("date")==""{[年　　　月]}else{g("date")},size:14pt));v(19mm)
  })
  let policy=g("policy_pdf")!=""
  let policy-count=if policy{calc.floor(calc.max(1,meta.at("policy_pages",default:8)))}else{0}
  page(..p,header:none,footer:none,{
    v(12mm);title([目　录]);v(14mm)
    let entry(text_,num)=block(width:100%,[ #text_ #box(width:1fr,repeat([.])) #num ])
    if policy{entry([合肥大学本科劳动教育实施方案],1);if policy-count>=5{entry([设计学院本科劳动教育实施细则],5)}}
    context {
      let k=query(<practice-record-start>).first()
      entry([设计学院劳动教育实践活动记录],counter(page).at(k.location()).first())
      if not meta.is_blind{
        let m=query(<practice-assessment-start>).first()
        entry([劳动教育实践活动评分表],counter(page).at(m.location()).first())
      }
    }
  })
  if policy{oni-embed-pdf-pages(g("policy_pdf"),pages:range(1,policy-count+1))}
  set page(..p,header:none,footer:folio,numbering:"1")
  counter(page).update(policy-count+1)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let seq=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.75em)]}
    block(sticky:true,above:8pt,below:5pt,strong(seq+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  let kinds=(("specialist",[专业性劳动实践]),("innovative",[创新性劳动实践]),("service",[服务性劳动实践]),("daily",[日常生活劳动实践]))
  for i in range(1,n+1){
    if i>1 and calc.odd(i){pb()}
    if not calc.odd(i){v(9mm)}
    if i==1{[ #metadata(none) <practice-record-start> ]}
    let item(k)=g("activity_"+str(i)+"_"+k)
    let key="activity-"+str(i)
    let checked(k,c)=[#if item("kind")==k{[☑]}else{[□]}#c]
    let card={
    title([劳动教育实践活动记录])
    table(columns:(20mm,1fr,20mm,1fr),inset:6pt,stroke:.55pt,align:center+horizon,
      [活动名称],table.cell(colspan:3,item("name")),
      [起止时间],item("time"),[地点],item("place"),
      [组织单位],item("organizer"),[活动类型],
      align(left,[#checked(..kinds.at(0)) #checked(..kinds.at(1)) \ #checked(..kinds.at(2)) #checked(..kinds.at(3))]),
      [活动内容],table.cell(colspan:3,align:left+top,align(left,{
        if i==1 and has("body"){s("body")}
        if has(key){s(key)}else if i!=1 or not has("body"){v(48mm)}
      })),
      table.cell(colspan:4,align(left,[
        认定学分　#item("credits")　　　认定学时　#item("hours")　　　认定签字
      ])))}
    block(breakable:has(key) or (i==1 and has("body")),card)
  }
  if not meta.is_blind{
    pb();[ #metadata(none) <practice-assessment-start> ];title([劳动教育实践活动评分表])
    table(columns:(1.7fr,1fr,1fr,1fr),inset:9pt,stroke:.55pt,align:center+horizon,
      [活动类别],[活动次数],[学时],[学分],
      ..(kinds.map(x=>(x.last(),[],[],[]))).flatten(),[其他],[],[],[],
      [评分],[百分制成绩],[],[五级制成绩],
      table.cell(colspan:4,[评价教师（签名）：　　　　　　　　年　　　月　　　日]))
    for (k,x) in (("programme-opinion",[专业负责人意见]),("faculty-opinion",[学院审核意见])){
      block(width:100%,stroke:.55pt,inset:6pt,breakable:true,{
        strong(x);v(6pt);if has(k){s(k)}else{v(15mm)}
        align(right,[签字：　　　　　年　　　月　　　日])
      })
    }
  }
  if slots.bibliography not in (none,[]){
    pb();heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){pb();heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}

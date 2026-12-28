#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let val(k,secret:false,default:"")={
    let x=meta.at(k,default:none)
    if secret and blind{""}else if x in (none,""){default}else{x}
  }
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],"")
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let black=zh-sans
  let fs=zh-fangsong
  let bodyfont=(..zh-serif,..latin-serif).dedup()
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm),header:none,footer:none,numbering:none)
  let tx(x,z:12pt,f:bodyfont,b:false)=text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b{"bold"}else{"regular"},x)
  let mid(x)=align(center,x)
  let plain(x)={set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt); x}
  let core(school-kind:"")=val(school-kind,secret:true)
  let row(k,value,sz:16pt,face:black)=grid(columns:(88pt,1fr),align:left+top,tx(k,z:sz,f:face,b:true),
    block(width:224.2pt,above:0pt,below:0pt)[
      #place(bottom+left,dx:-6pt,dy:3.9pt,line(length:224.2pt,stroke:.5pt))
      #if not has(value){box(height:16pt,width:0pt)}else{tx(value,z:sz,f:fs,b:true)}
    ])
  let cohort=val("cohort")
  let named-date=val("submission_date",secret:true)
  let month=val("submission_month",secret:true)
  let advisor=core(school-kind:"advisor")
  let subtitle=val("subtitle")
  let compact=(names.len()>0 and names.join("、").len()>14) or meta.title.len()>45 or ("school","major","student_class","student_id","advisor","advisor_title","second_advisor","second_title").any(k=>str(core(school-kind:k)).len()>13)
  let signed-advisor=[#advisor#if has(core(school-kind:"advisor_title")){[（#core(school-kind:"advisor_title")）]}]
  let types=(
    ("task","二、毕业论文（设计）课题任务书"),
    ("proposal","三、毕业论文（设计）开题报告"),
    ("interim","四、毕业论文（设计）中期报告"),
    ("similarity","五、毕业论文（设计）查重报告"),
    ("supervision","六、毕业论文（设计）指导教师审阅表"),
    ("review","七、毕业论文（设计）评阅教师评阅表"),
    ("defense","八、毕业论文（设计）答辩评审表"),
  )
  let attachment(k)=val(k+"_pdf",secret:true)
  let amount(k)=calc.max(1,val(k+"_pages",default:1))
  let processes=types.filter(x=>has(attachment(x.first())))
  let artwork=attachment("works")
  let page-next()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set page(..sheet)
  set text(font:bodyfont,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  let fill-fields()=pad(left:62.3pt,right:23pt,{
    for (key,value) in (([学　　院：],core(school-kind:"school")),([专　　业：],core(school-kind:"major")),([姓　　名：],names.join("、")),([班　　级：],core(school-kind:"student_class")),([学　　号：],core(school-kind:"student_id")),([指导教师：],signed-advisor)){
      block(above:0pt,below:0pt,row(key,value))
      v(if compact{6pt}else{15.9pt})
    }
    if has(core(school-kind:"second_advisor")){
      block(above:0pt,below:0pt,row([], [#core(school-kind:"second_advisor")#if has(core(school-kind:"second_title")){[（#core(school-kind:"second_title")）]}]))
      v(if compact{6pt}else{15.9pt})
    }
    block(above:0pt,below:0pt,row([评定成绩：],[]))
  })
  plain({
    v(7pt)
    pad(right:28pt,mid(tx([海南热带海洋学院],z:42pt,f:black,b:true)))
    v(12pt)
    pad(right:28pt,mid(tx([Hainan Tropical Ocean University],z:22pt,f:latin-serif)))
    v(if compact{26pt}else{72pt})
    pad(right:28pt,mid(tx([#cohort 届本科毕业论文（设计）],z:22pt,f:black,b:true)))
    v(if compact{24pt}else{53pt})
    pad(right:28pt,mid(block(width:91%,plain(tx(meta.title,z:26pt,f:black,b:true)))))
    if has(subtitle){v(7pt);mid(tx(subtitle,z:15pt,f:black,b:true))}
    v(1fr)
    v(12pt)
    fill-fields()
    v(if compact{15pt}else{131pt})
  })
  page-next()
  let index-item(l,d)=block(width:100%,above:0pt,below:0pt,[
    #tx(l,z:14pt,f:black) #box(width:1fr,repeat[·]) #d
  ])
  let span(a,b)=if a==b{str(a)}else{str(a)+"–"+str(b)}
  let main-start=label("paper-start")
  let finish=label("paper-finish")
  plain({
    v(37.4pt)
    mid(tx([目　录],z:22pt,f:black,b:true))
    v(84.1pt)
    mid(tx([第一部分　设计说明书],z:18pt,f:black))
    v(52.2pt)
    pad(left:26.2pt,right:26.2pt,index-item([一、设计说明书],context link(main-start)[#span(1,counter(page).at(locate(finish)).first()-counter(page).at(locate(main-start)).first()+1+if has(artwork){amount("works")}else{0})]))
    if processes.len()>0{
      v(87.5pt)
      mid(tx([第二部分　过程管理资料],z:18pt,f:black))
      v(51.5pt)
      pad(left:26.2pt,right:26.2pt,{
        for (k,l) in processes{
          index-item(l,context {
            let p=counter(page).at(locate(label(k))).first()-counter(page).at(locate(main-start)).first()+1
            link(label(k),span(p,p+amount(k)-1))
          })
          v(24.6pt)
        }
      })
    }
  })
  page-next()
  plain({
    v(if compact{30pt}else{108pt})
    mid(tx([#cohort 届本科生毕业设计说明书],z:22pt,f:black,b:true))
    v(if compact{20pt}else{47.7pt})
    mid(block(width:90%,plain(tx(meta.title,z:26pt,f:black,b:true))))
    if has(subtitle){v(7pt);mid(tx(subtitle,z:15pt,f:black,b:true))}
    v(1fr)
    pad(left:45.4pt,right:24pt,{
      let rows=(
        ([学　　　　院：],core(school-kind:"school"),[],[]),
        ([专　　　　业：],core(school-kind:"major"),[],[]),
        ([学 生 姓 名：],names.join("、"),[],[]),
        ([班　　　　级：],core(school-kind:"student_class"),[学号],core(school-kind:"student_id")),
        ([指导教师姓名：],advisor,[职称],core(school-kind:"advisor_title")),
      )
      if has(core(school-kind:"second_advisor")){rows.push(([],core(school-kind:"second_advisor"),[职称],core(school-kind:"second_title")))}
      rows.push(([提 交 日 期：],if has(named-date){named-date}else{[年　月　日]},[],[]))
      for (l,x,h2,y) in rows{
        if compact and h2!=[]{
          block(above:0pt,below:0pt,grid(columns:(122pt,1fr),align:left+top,tx(l,z:15pt,f:black,b:true),tx(x,z:15pt,f:fs,b:true)))
          block(above:0pt,below:0pt,grid(columns:(122pt,1fr),align:left+top,tx(h2,z:15pt,f:black,b:true),tx(y,z:15pt,f:fs,b:true)))
        }else{block(above:0pt,below:0pt,grid(columns:(122pt,78pt,40pt,1fr),align:left+top,
          tx(l,z:15pt,f:black,b:true),..(if h2==[] {(grid.cell(colspan:3,tx(x,z:15pt,f:fs,b:true)),)}
            else {(tx(x,z:15pt,f:fs,b:true),tx(h2,z:15pt,f:black,b:true),tx(y,z:15pt,f:fs,b:true))})))}
        v(if compact{5pt}else{13.1pt})
      }
    })
    v(if compact{15pt}else if has(core(school-kind:"second_advisor")){100pt}else{128.1pt})
    mid(tx(if has(month){month}else{[年　月]},z:15pt))
    v(17pt)
  })
  page-next()
  set page(..sheet,header-ascent:.65pt,header:align(bottom,pad(left:4.85pt,right:33.1pt,line(length:100%,stroke:.75pt))))
  [#metadata(none) #main-start]
  for (k,l,kw) in (("abstract",[摘　要],"keywords_list"),("abstract-en",[Abstract],"keywords_en_list")){
    if has(s(k)){
      block(width:100%,sticky:true,mid(tx(l,z:16pt,f:if k=="abstract"{black}else{latin-serif},b:true)))
      s(k)
      let keys=meta.at(kw,default:())
      if keys.len()>0{plain([#tx(if k=="abstract"{[关键词：]}else{[Keywords: ]},b:true)#keys.join(if k=="abstract"{"；"}else{"; "})])}
    }
  }
  set heading(numbering:"1.1")
  show heading:it=>{
    let prefix=if it.numbering==none{[]}else{context numbering(it.numbering,..counter(heading).at(it.location()))+h(.65em)}
    block(width:100%,sticky:true,above:12pt,below:7pt,plain(tx([#prefix#it.body],z:if it.level==1{14pt}else{12pt},f:black,b:true)))
  }
  show raw.where(block:true):oni-raw-block
  show figure:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  s("body")
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading(numbering:none,[参考文献])
    plain(({render-bib(slots.at("bib_manual", default: none), leading:8pt, entry-spacing:8pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:8pt,entry-spacing:8pt)}}))
  }
  if not blind and has(s("acknowledgements")){
    page-next()
    v(7pt)
    mid(tx([致　谢],z:16pt,f:black))
    v(20pt)
    layout(size=>{
      let ack=s("acknowledgements")
      let used=measure(block(width:size.width,ack)).height
      ack
      v(calc.max(22pt,299.5pt-used))
      align(right,pad(right:40.6pt,plain({
        set par(leading:21.1pt,spacing:21.1pt)
        [学生签名：　　　　　　 #linebreak()日　　期：　　　　　　 ]
      })))
    })
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")){pagebreak(weak:true);render-appendix(s("appendix"), bare:{page-next();heading(numbering:none,[附录])})}
  let embed(k,path,section:false)={
    for i in range(1,amount(k)+1){
      let raw=image("/"+path.trim("/",at:start),page:i)
      page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none)[
        #if i==1 and section{[#metadata(none) #label(k)]}
        #place(left+top,raw)
      ]
    }
  }
  [#metadata(none) #finish]
  if has(artwork){embed("works",artwork)}
  for (k,_) in processes{embed(k,attachment(k),section:true)}
}

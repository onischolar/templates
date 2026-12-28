#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("conflicts","anonymous_conflicts"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(u=>u.name).filter(has).dedup()
  let en-unit(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let aname(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and nums.len()>0{super(nums.join(","))}]
  }
  let unitline(en:false)=units.enumerate()
    .filter(((i,u))=>not en or has(en-unit(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#if en{en-unit(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",
    number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7.6pt,spacing:7.6pt)
  let row(c,fs:10.5pt,pitch:16pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  if named and has(g("cover_letter")){
    row([投稿附信],fs:16pt,pitch:24pt,font:zh-strong,weight:"bold",where:center)
    v(12pt)
    set par(leading:5.25pt,spacing:5.25pt)
    for line in g("cover_letter").split("\n"){
      if has(line){par(line)}
    }
    pagebreak()
  }
  if has(g("article_type")){row(g("article_type"),fs:10.5pt,font:zh-strong)}
  row(meta.title,fs:18pt,pitch:24pt,where:center)
  if authors.len()>0{row(authors.map(a=>aname(a)).join("　"),fs:12pt,pitch:18pt,where:center)}
  if units.len()>0{row(unitline(),fs:10.5pt,pitch:18.1pt,where:center)}
  v(8pt)
  let abst(en:false)={
    let keys=("objective","methods","results","conclusion")
    let labels=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let src=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if has(c){[#strong(l) #c]}
    }).filter(v=>v!=none)
    if src.len()>0{src.join([　])}
    else{s(if en{"abstract-en"}else{"abstract"})}
  }
  if has(abst()){
    row([#strong[【摘要】] #abst()],fs:10.5pt,pitch:18.1pt)
  }
  if meta.keywords_list.len()>0{
    row([#strong[【关键词】] #meta.keywords_list.join("　")],fs:10.5pt)
  }
  if has(g("classification")){row([中图分类号：#g("classification")],fs:9pt)}
  if has(g("title_en")){
    v(6pt)
    row(g("title_en"),font:latin-serif,fs:12pt,pitch:18pt,weight:"bold")
  }
  let ea=authors.filter(a=>has(a.at("name_en",default:none)))
  if ea.len()>0{
    row(ea.map(a=>aname(a,en:true)).join(", "),font:latin-serif,fs:10.5pt,style:"italic")
  }
  if units.any(u=>has(en-unit(u))){
    row(unitline(en:true),font:latin-serif,fs:10.5pt,style:"italic")
  }
  if named and has(g("correspondence_en")){
    row([#strong[Corresponding author:] #g("correspondence_en")],font:latin-serif)
  }
  if has(abst(en:true)){
    row([#strong[Abstract] #abst(en:true)],font:latin-serif,fs:10.5pt,pitch:18.1pt)
  }
  if meta.keywords_en_list.len()>0{
    row([#strong[Keywords] #meta.keywords_en_list.join("; ")],font:latin-serif)
  }
  if named and has(g("funding_en")){
    row([#strong[Fund programs:] #g("funding_en")],font:latin-serif)
  }
  let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  let needs-note=named and (emails.len()>0 or
    ("funding","correspondence","author_bio","contact").any(k=>has(g(k))))
  if needs-note{
    place(bottom,float:true,block(width:100%,{
      line(length:28%,stroke:.5pt)
      if has(g("funding")){row([基金项目：#g("funding")],fs:9pt,pitch:14pt)}
      if has(g("correspondence")){row([通信作者：#g("correspondence")],fs:9pt,pitch:14pt)}
      if emails.len()>0{row([E-mail: #emails.join("; ")],fs:9pt,pitch:14pt)}
      if has(g("author_bio")){row([作者简介：#g("author_bio")],fs:9pt,pitch:14pt)}
      if has(g("contact")){row([联系方式：#g("contact")],fs:9pt,pitch:14pt)}
    }))
  }
  v(9pt)
  let first=s("body").at("children",default:(s("body"),)).find(x=>x.func()==heading and x.depth==1)
  let offset=if first!=none and first.body in ([引言],[前言],[绪论]){1}else{0}
  set heading(numbering:(..nums)=>{
    let a=nums.pos();let n=a.first()-offset
    if n>0{[#numbering("1.1.1",n,..a.slice(1))#h(.7em)]}
  },supplement:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if named and has(g("contribution")){row([#strong[作者贡献声明] #g("contribution")],fs:10.5pt)}
  if has(g("ethics")){row([#strong[伦理声明] #g("ethics")],fs:10.5pt)}
  if has(g("trial_registration")){row([#strong[临床试验注册号] #g("trial_registration")],fs:10.5pt)}
  if has(g("conflicts")){row([#strong[利益冲突] #g("conflicts")],fs:10.5pt)}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:12pt,font:zh-strong,weight:"bold"))
    let ov=(:)
    for ln in g("reference_override").split("\n"){
      let parts=ln.split("=")
      if parts.len()>1 and parts.first()!=""{ov.insert(parts.first(),parts.slice(1).join("="))}
    }
    set text(size:10.5pt,font:zh-serif)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:10.5pt,leading:7.6pt)
      let entries=slots.bib_entries.enumerate().map(((i,e))=>{
        if ov.at(e.key,default:none)!=none{
          if e.label==none{e.insert("label",[\[#(i+1)\]])}
          e.insert("body",ov.at(e.key))
        }
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,leading:7.6pt)
    }else{render-bib(slots.bibliography,size:10.5pt,leading:7.6pt)}
  }
}

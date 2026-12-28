#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let initial=g("submission_stage")!="revised"
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(u=>u.name).filter(has).dedup()
  let unit-en(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let aname(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}]
  }
  let unitline(en:false)=units.enumerate()
    .filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#if en{unit-en(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:12pt,spacing:12pt)
  let row(c,fs:12pt,pitch:17pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  let title(en:false)=if not en or has(g("title_en")){
    row(if en{g("title_en")}else{meta.title},font:if en{latin-serif}else{zh-strong},
      fs:16pt,pitch:26pt,weight:"bold",where:if initial{left}else{center})
  }
  let bylines(en:false)={
    let aa=authors.filter(a=>not en or has(a.at("name_en",default:none)))
    if aa.len()>0{
      row(aa.map(a=>aname(a,en:en)).join(if en{", "}else{"，"}),
        font:if en{latin-serif}else{zh-serif},fs:12pt,pitch:20pt)
    }
    for (i,u) in units.enumerate(){
      if not en or has(unit-en(u)){
        row([#if units.len()>1{[#(i+1). ]}#if en{unit-en(u)}else{u}],
          font:if en{latin-serif}else{zh-serif},fs:11pt,pitch:18pt)
      }
    }
  }
  let notes()={
    for (k,l) in (("correspondence","通信作者："),("contact","联系作者："),("funding","基金项目：")){
      if has(g(k)){row([#strong(l)#g(k)],fs:10.5pt,pitch:18pt)}
    }
    if has(g("author_note")){row(g("author_note"),fs:10.5pt,pitch:18pt)}
    if has(g("conflict")){row([#strong[利益冲突：]#g("conflict")],fs:10.5pt,pitch:18pt)}
  }
  if initial and named and (authors.len()>0 or
      ("correspondence","contact","funding","author_note","conflict").any(k=>has(g(k)))){
    title()
    title(en:true)
    bylines()
    bylines(en:true)
    notes()
    if has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],fs:10.5pt,pitch:18pt)}
    pagebreak()
  }
  title()
  if not initial and named{bylines()}
  let abst(en:false)={
    let keys=("objective","methods","results","conclusions")
    let labels=if en{("Objective","Method","Result","Conclusion")}else{("目的","方法","结果","结论")}
    let src=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if has(c){[#strong(l) #c]}
    }).filter(v=>v!=none)
    let whole=s(if en{"abstract-en"}else{"abstract"})
    if src.len()>0 {
      src.join([　])
      if has(whole) {
        linebreak()
        [当前使用分项摘要；清空分项后可改用整段摘要。]
      }
    } else { whole }
  }
  if has(abst()){row([#text(font:zh-strong)[\[摘要\]] #abst()],font:zh-serif,fs:10.5pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-serif,fs:10.5pt)}
  if has(g("classification")){row([#strong[中图分类号：]#g("classification")],fs:9pt)}
  title(en:true)
  if not initial and named{
    bylines(en:true)
    notes()
  }
  if has(abst(en:true)){
    v(6pt)
    row([#strong[Abstract:] #abst(en:true)],font:latin-serif,fs:12pt,pitch:18pt)
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  v(9pt)
  let body=s("body")
  let first=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..nums)=>{
    let d=nums.pos()
    let n=d.first()-if intro{1}else{0}
    if n==0 and d.len()==1{none}
    else{[#numbering("1.1.1",n,..d.slice(1))#h(1em)]}
  },supplement:none)
  show heading:t=>if intro and t.depth==1 and t.body==first.body{[] }else{t}
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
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
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(g("ethics")){row([#strong[伦理说明：]#g("ethics")],fs:10.5pt,pitch:18pt)}
  body
  s("tables")
  s("figures")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if not initial and named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],fs:12pt,font:zh-strong,weight:"bold"))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{a.insert(parts.first(),parts.slice(1).join("="))}
      }
      a
    }
    let ov=lines("reference_override")
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:4pt)
      let entries=slots.bib_entries.map(e=>{
        let c=ov.at(e.key,default:e.body)
        e.insert("body",c)
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:4pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:4pt)}

  }
}

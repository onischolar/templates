#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
    if u==none {n}else{u.name_en}
  }
  let people(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let orgs(en:false)=units.enumerate().map(((i,u))=>[
    #(i+1). #if en {en-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The editor's current Word form specifies 210 × 285 mm and 21.2 pt gutter.
  set page(width:210mm,height:285mm,margin:(x:19.51mm,top:30mm,bottom:19.51mm),columns:2,
    header:context [
      #set text(font:zh-serif,size:9pt)
      #if counter(page).get().first()>1 {
        grid(columns:(1fr,2fr,1fr),align:(left,center,right),str(counter(page).get().first()),[南方电网技术],[])
      }
      #line(length:100%,stroke:.45pt)
    ],header-ascent:30%)
  set columns(gutter:21.2pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.35pt,spacing:5.35pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.4pt),clearance:5pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,size:9pt,font:zh-serif,weight:"regular",where:left,lead:5pt,above:0pt,below:0pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
    align(where,c)
  })
  let front=block(width:100%,{
    let codes=()
    if has(m("article_number")) {codes.push([文章编号：#m("article_number")])}
    if has(m("classification")) {codes.push([中图分类号：#m("classification")])}
    if has(m("document_code")) {codes.push([文献标志码：#m("document_code")])}
    if codes.len()>0 {row(codes.join([　　]),font:zh-strong,below:3pt)}
    if has(m("doi")) {row([DOI：#m("doi")],font:zh-strong,below:5pt)}
    row(meta.title,size:22pt,font:zh-sans,where:center,sticky:true,lead:7pt,above:8pt,below:8pt)
    if authors.len()>0 {row(people(),size:12pt,font:zh-fangsong,where:center,sticky:true,below:5pt)}
    if units.len()>0 {row([（#orgs()）],font:zh-kai,where:center,below:10pt)}
    if has(s("abstract")) {row([#text(font:zh-strong)[摘要：]#s("abstract")])}
    if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],below:8pt)}
    {
      set text(font:latin-serif,lang:"en")
      if has(m("title_en")) {row(m("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,sticky:true,lead:4.5pt,above:8pt,below:5pt)}
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(en:true),size:10.5pt,font:latin-serif,where:center,sticky:true,below:3pt)}
      if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#orgs(en:true))],font:latin-serif,where:center,below:9pt)}
      if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,below:5pt)}
    }
  })
  let fund=if signed {
    (
      if has(m("funding")) {[基金项目：#m("funding")]},
      if has(m("funding_en")) {text(font:latin-serif)[#strong[Foundation item:] #m("funding_en")]},
    ).filter(has)
  }else{()}
  let notes=if fund.len()>0 {
    block(width:100%,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      line(length:30%,stroke:.45pt)
      fund.join(linebreak())
    })
  }else{[]}
  context {
    if oni-exceeds-page(front+notes,share:.86) {
      set page(columns:1)
      front
      if fund.len()>0 {notes}
    }else{
      place(top,scope:"parent",float:true,clearance:7pt,front)
      if fund.len()>0 {place(bottom,scope:"parent",float:true,clearance:7pt,notes)}
    }
  }
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=heads.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {n.at(0)-=1}
    numbering("1.1",..n)
  },supplement:[节])
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5.35pt,below:5.35pt,sticky:true)
  show heading.where(level:1):set text(font:zh-sans,size:12pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-sans,size:10.5pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    let captions={
      p.words
      p.captions
    }
    if p.above {captions}
    p.body
    if p.note!=none {
      if p.kind==table {
        block(width:100%,above:4pt,{
          set text(font:zh-serif,size:7.5pt)
          set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:false)
          align(left,[注：#p.note])
        })
      }else{row(p.note,size:7.5pt,where:center,above:3pt)}
    }
    if not p.above {captions}
    p.footnotes
  })
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.35pt,below:5.35pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  body
  if has(s("appendix")) {{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if signed and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:10.5pt,above:5pt)}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],size:12pt,font:zh-sans,above:8pt,below:6pt,sticky:true)
    set par(justify:false)
    render-bib(refs,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)
  }
  if signed and (has(m("received_date")) or has(m("author_bio"))) {
    block(width:100%,above:6pt,sticky:true,line(length:55%,stroke:.4pt))
    if has(m("received_date")) {row([收稿日期：#m("received_date")],size:7.5pt,below:4pt)}
    if has(m("author_bio")) {
      row([作者简介：],size:7.5pt,sticky:true,below:3pt)
      row(m("author_bio"),size:7.5pt)
    }
  }
}

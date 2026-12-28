#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(ok).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    [#if en and ok(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[，]})
  let address(en:false)=units.enumerate().map(((i,u))=>{
    let alt=records.find(a=>a.name==u and ok(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and alt!=none {alt.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:66pt,right:66pt,top:70pt,bottom:60pt),columns:2,header:context{
    let p=counter(page).get().first()
    set text(font:zh-serif,size:8pt)
    if p==1 {
      grid(columns:(1fr,2.5fr,1fr),align:(left,center,right),gutter:3pt,
        [#if ok(m("volume")) [第 #m("volume") 卷]#if ok(m("issue")) [ 第 #m("issue") 期]],
        [#text(size:10pt)[地 球 科 学 与 环 境 学 报]#linebreak()#text(font:latin-serif,size:8pt)[Journal of Earth Sciences and Environment]],
        [#if ok(m("volume")) [Vol. #m("volume")]#if ok(m("issue")) [ No. #m("issue")]])
    }else{
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),[#p],[地 球 科 学 与 环 境 学 报],[#if ok(m("issue")) [第 #m("issue") 期]])
    }
    line(length:100%,stroke:.4pt)
  })
  set columns(gutter:17pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:pos==left)
    align(pos,c)
  })
  let front={
    if ok(m("doi")) {row([DOI：#m("doi")],size:8pt,below:8pt)}
    row(meta.title,size:18pt,font:zh-strong,pos:center,sticky:true,below:10pt)
    if authors.len()>0 {row(byline(),font:zh-kai,size:12pt,pos:center,sticky:true)}
    if units.len()>0 {row([（#address()）],size:9pt,pos:center,below:7pt)}
    if ok(s("abstract")) {row([#text(font:zh-strong)[摘　要：]#s("abstract")],font:zh-kai,size:10pt)}
    if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9.5pt)}
    let fields=()
    if ok(m("classification")) {fields.push([中图分类号：#m("classification")])}
    if ok(m("document_type")) {fields.push([文献标志码：#m("document_type")])}
    if ok(m("article_id")) {fields.push([文章编号：#m("article_id")])}
    if fields.len()>0 {row(fields.join("　"),size:9pt)}
    if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
      if ok(m("title_en")) {row(m("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,above:8pt,sticky:true)}
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(byline(en:true),font:latin-serif,pos:center,size:10pt,sticky:true)}
      if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(address(en:true),font:latin-serif,pos:center,size:9pt,sticky:true)}
      if ok(s("abstract-en")) {row([*Abstract:* #s("abstract-en")],font:latin-serif,size:10.5pt)}
      if meta.keywords_en_list.len()>0 {row([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
    }
  }
  let notes=()
  if signed {
    for (k,tag) in (("received_date","收稿日期"),("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者"),("postal_contact","联系地址")) {
      if ok(m(k)) {notes.push([#tag：#m(k)])}
    }
    if not ok(m("correspondence")) {
      let cs=authors.filter(a=>a.at("corresponding",default:false) and ok(a.at("email",default:"")))
      if cs.len()>0 {notes.push([通信作者：#cs.map(a=>[#a.name，#a.email]).join("；")])}
    }
  }
  let note={
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    notes.join(linebreak())
  }
  context{
    let tall=measure(front,width:463pt).height + measure(note,width:463pt).height > 620pt
    if tall or not ok(s("body")) {
      set page(columns:1)
      if notes.len()>0 {
        footnote(numbering:n=>[],note)
        counter(footnote).update(0)
      }
      front
    }else{
      place(top,scope:"parent",float:true,front)
      if notes.len()>0 {
        footnote(numbering:n=>[],note)
        counter(footnote).update(0)
      }
    }
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(v=>v.func()==heading and v.depth==1)}
  let intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1",..(if intro {(n.first() - 1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(size:13.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:5pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if ok(s("appendix")) {{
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
  if signed and ok(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:9pt)}
  if ok(s("bibliography")) {
    row([参考文献],size:11pt,font:zh-strong,above:8pt,sticky:true)
    row([References],font:latin-serif,size:9pt,sticky:true)
    render-bib(s("bibliography"),size:8.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
